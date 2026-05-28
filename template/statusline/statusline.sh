#!/usr/bin/env bash
# Claude Code status line — borderless layout
# Строка 1: модель · директория · режим
# git — ветка / ahead-behind / dirty (если есть git)
# ctx — окно контекста (используется/максимум)
# tok — суммарные токены за сессию: in / out / cache r / cache w (если есть данные)
# ses — стоимость / длительность / diff (если есть данные)
# lim — лимиты Anthropic 5h / 7d (если есть данные)
#
# Кросс-платформенный: macOS / Linux / Git Bash / WSL (Windows).
# Native cmd/PowerShell на Windows — не поддерживается (нужен bash).

# --- Hard prerequisite: jq ---
if ! command -v jq >/dev/null 2>&1; then
  cat >/dev/null   # drain stdin
  printf 'statusline: jq не установлен — `brew install jq` / `apt install jq` / `winget install jqlang.jq`\n'
  exit 0
fi

input=$(cat)

# --- Cross-platform helpers (BSD на macOS vs GNU coreutils везде остальном) ---
case "$(uname -s 2>/dev/null)" in
  Darwin)                       _IS_BSD=1 ;;
  Linux|MINGW*|MSYS*|CYGWIN*)   _IS_BSD=0 ;;
  *)                            _IS_BSD=0 ;;
esac

# Дата N дней назад в формате YYYY-MM-DD. N=0 → сегодня.
_date_days_ago() {
  local n=$1
  if [ "$_IS_BSD" = "1" ]; then
    date -v-${n}d +%Y-%m-%d 2>/dev/null
  else
    date -d "$n days ago" +%Y-%m-%d 2>/dev/null
  fi
}

# Mtime файла в Unix epoch seconds.
_stat_mtime() {
  local f=$1
  if [ "$_IS_BSD" = "1" ]; then
    stat -f "%m" "$f" 2>/dev/null
  else
    stat -c "%Y" "$f" 2>/dev/null
  fi
}

# --- ANSI цвета (ANSI-C quoting → реальные ESC-байты в переменных) ---
RESET=$'\033[0m'
BOLD=$'\033[1m'
DIM=$'\033[2m'
CYAN=$'\033[36m'
YELLOW=$'\033[33m'
GREEN=$'\033[32m'
RED=$'\033[31m'
MAGENTA=$'\033[35m'
BLUE=$'\033[34m'
SEP="${DIM}|${RESET}"
DOT="${DIM}·${RESET}"

# --- 1. Модель + имя сессии ---
model=$(echo "$input" | jq -r '.model.display_name // "unknown"')
session_name=$(echo "$input" | jq -r '.session_name // empty')

# Helper: достать первое осмысленное сообщение пользователя из transcript.
# Идём по user-сообщениям по порядку и возвращаем первое, у которого после
# очистки остался непустой текст. Это пропускает служебные первые блоки
# (<local-command-caveat>, /clear, /compact с пустыми args), и доходит до /van
# или обычного промпта пользователя.
#
# Если в сообщении есть <command-args> с непустым содержимым (слэш-команда
# вида `/van <текст>`) — используем именно args как настоящий промпт.
# Иначе — тело сообщения с вычищенными служебными тегами.
_first_user_msg() {
  local path="$1"
  # Каждое user-сообщение → одна строка, внутренние \n → \x01
  jq -sr '
    [.[] | select(.message.role == "user")][]
    | (if (.message.content | type) == "string" then .message.content
       elif (.message.content | type) == "array" then (.message.content | map(select(.type=="text") | .text) | join("\n"))
       else empty end)
    | gsub("\n"; "")
  ' "$path" 2>/dev/null \
  | while IFS= read -r line; do
    msg=$(printf '%s' "$line" | tr '\001' '\n')
    extracted=$(printf '%s' "$msg" | perl -0777 -pe '
      # Если есть непустой <command-args> — используем его как реальный промпт.
      # NB: сохраняем $1 в temp до второго regex, иначе $1 обнуляется.
      my $args;
      if (m{<command-args>(.*?)</command-args>}s) {
        my $cap = $1;
        $args = $cap if $cap =~ /\S/;
      }
      if (defined $args) {
        $_ = $args;
      } else {
        # Иначе чистим всё служебное и оставляем тело
        s{<command-name>.*?</command-name>}{}gs;
        s{<command-message>.*?</command-message>}{}gs;
        s{<command-args>.*?</command-args>}{}gs;
        s{<local-command-stdout>.*?</local-command-stdout>}{}gs;
        s{<local-command-stderr>.*?</local-command-stderr>}{}gs;
        s{<local-command-caveat>.*?</local-command-caveat>}{}gs;
        s{<system-reminder>.*?</system-reminder>}{}gs;
        s{<bash-input>.*?</bash-input>}{}gs;
        s{<bash-stdout>.*?</bash-stdout>}{}gs;
        s{<bash-stderr>.*?</bash-stderr>}{}gs;
      }
      s{^[#*\-\s]+}{}mg;
    ' | tr '\n' ' ' | sed 's/  */ /g; s/^[[:space:]]*//;s/[[:space:]]*$//')
    if [ -n "$extracted" ]; then
      printf '%s' "$extracted"
      return 0
    fi
  done
}

tp_for_name=$(echo "$input" | jq -r '.transcript_path // empty')
session_id=$(echo "$input" | jq -r '.session_id // empty')

# Приоритет:
#  1) manual session_name (через /rename или --name)
#  2) кэш summary от Haiku (~/.claude/.session-names/<sid>.txt)
#  3) обрезанный сырой первый промпт (fallback пока считается summary)
if [ -z "$session_name" ] && [ -n "$session_id" ]; then
  cache_dir="$HOME/.claude/.session-names"
  cache_file="$cache_dir/${session_id}.txt"
  lock_file="$cache_dir/${session_id}.lock"
  mkdir -p "$cache_dir" 2>/dev/null

  # Очистка зависшего lock (старше 5 минут)
  if [ -f "$lock_file" ] && [ -n "$(find "$lock_file" -mmin +5 2>/dev/null)" ]; then
    rm -f "$lock_file"
  fi

  if [ -f "$cache_file" ]; then
    # Кэш есть — используем
    session_name=$(head -1 "$cache_file" 2>/dev/null | tr -d '\r' | sed 's/^ *//;s/ *$//')
  else
    # Кэша нет — берём сырой fallback и фоном просим Haiku сгенерировать summary
    if [ -n "$tp_for_name" ] && [ -f "$tp_for_name" ]; then
      raw_first=$(_first_user_msg "$tp_for_name")
      if [ -n "$raw_first" ]; then
        # Сырой fallback (обрезанный)
        max_len=50
        if [ "${#raw_first}" -gt "$max_len" ]; then
          session_name="${raw_first:0:$((max_len-1))}…"
        else
          session_name="$raw_first"
        fi

        # Спавним фоновую генерацию summary, если ещё не запущена и claude CLI есть
        if [ ! -f "$lock_file" ] && command -v claude >/dev/null 2>&1; then
          touch "$lock_file"
          (
            prompt_for_haiku=$(printf 'Generate a 3-4 word title (MAX 4 words) summarizing this user message. Use the SAME language as the message. Reply with ONLY the title text — no quotes, no punctuation, no markdown, no emojis, no explanations, no numbering. Just 3-4 plain words on one line.\n\nMessage: %s' "$(printf '%s' "$raw_first" | head -c 800)")
            summary=$(claude -p "$prompt_for_haiku" --model claude-haiku-4-5-20251001 2>/dev/null \
              | head -1 \
              | tr -d '\r' \
              | sed 's/^ *//;s/ *$//;s/[.,!?;:]\+$//' \
              | cut -d' ' -f1-5)
            if [ -n "$summary" ]; then
              printf '%s\n' "$summary" > "$cache_file"
            fi
            rm -f "$lock_file"
          ) </dev/null >/dev/null 2>&1 &
          disown 2>/dev/null || true
        fi
      fi
    fi
  fi
fi

# --- 2. Текущая директория (сокращаем $HOME до ~) ---
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // ""')
home_dir="$HOME"
if [ -n "$home_dir" ]; then
  cwd="${cwd/#$home_dir/~}"
fi

# --- 4. Git: ветка + ahead/behind + dirty ---
git_line=""
if [ -n "$cwd" ]; then
  actual_dir="${cwd/#\~/$HOME}"
  if [ -d "$actual_dir" ]; then
    branch=$(git -C "$actual_dir" --no-optional-locks rev-parse --abbrev-ref HEAD 2>/dev/null)
    if [ -n "$branch" ]; then
      if git -C "$actual_dir" --no-optional-locks status --porcelain 2>/dev/null | grep -q .; then
        git_indicator="${YELLOW}●${RESET}"
      else
        git_indicator="${GREEN}✓${RESET}"
      fi
      ab_block=""
      ab=$(git -C "$actual_dir" --no-optional-locks rev-list --left-right --count '@{upstream}...HEAD' 2>/dev/null)
      if [ -n "$ab" ]; then
        behind=$(echo "$ab" | awk '{print $1}')
        ahead=$(echo "$ab" | awk '{print $2}')
        [ "$ahead"  != "0" ] && ab_block="${ab_block} ${GREEN}↑${ahead}${RESET}"
        [ "$behind" != "0" ] && ab_block="${ab_block} ${RED}↓${behind}${RESET}"
      fi
      # owner/repo из remote origin (SSH или HTTPS)
      remote_url=$(git -C "$actual_dir" --no-optional-locks remote get-url origin 2>/dev/null)
      repo_name=""
      if [ -n "$remote_url" ]; then
        repo_name=$(printf '%s' "$remote_url" \
          | sed -E 's|\.git$||; s|^git@[^:]+:||; s|^ssh://[^/]+/||; s|^https?://[^/]+/||')
      fi
      if [ -n "$repo_name" ]; then
        git_line="${DIM}${repo_name}${RESET} ${DOT} ${CYAN}${branch}${RESET}${ab_block} ${git_indicator}"
      else
        git_line="${CYAN}${branch}${RESET}${ab_block} ${git_indicator}"
      fi
    fi
  fi
fi

# --- 4b. Memory Bank: последний архив задачи (если папка есть в проекте) ---
arch_line=""
if [ -n "$cwd" ]; then
  arch_actual_dir="${cwd/#\~/$HOME}"
  arch_dir="$arch_actual_dir/memory-bank/archive"
  if [ -d "$arch_dir" ]; then
    # Самый «свежий» архив по сортировке имени (archive-NNNN-... → большее N = новее)
    arch_file=$(ls "$arch_dir"/archive-[0-9]*.md 2>/dev/null | LC_ALL=C sort | tail -1)
    if [ -n "$arch_file" ]; then
      arch_id=$(basename "$arch_file" | sed -E 's/^archive-([0-9]+)-.*/\1/')
      # Первая строка: "# Архив задачи: <title>"
      arch_title=$(head -1 "$arch_file" 2>/dev/null \
        | sed -E 's/^#+[[:space:]]*Архив задачи:[[:space:]]*//' \
        | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
      if [ -n "$arch_id" ] && [ -n "$arch_title" ]; then
        arch_line="${DIM}#${RESET}${YELLOW}${arch_id}${RESET} ${arch_title}"
      fi
    fi
  fi
fi

# --- 5. Контекст / токены ---
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
ctx_size=$(echo "$input" | jq -r '.context_window.context_window_size // 200000')

# Парсим transcript:
#   - last_inp = input_tokens последнего запроса = текущий размер контекста
#   - sum_*    = суммы за сессию по всем сообщениям (input / output / cache read / cache write)
last_inp=""
sum_in=0
sum_out=0
sum_cr=0
sum_cw=0
transcript=$(echo "$input" | jq -r '.transcript_path // empty')
if [ -n "$transcript" ] && [ -f "$transcript" ]; then
  read -r sum_in sum_out sum_cr sum_cw last_inp < <(
    grep -o '"usage":{[^}]*}' "$transcript" 2>/dev/null | awk '
    {
      i=0; o=0; cr=0; cw=0
      if (match($0, /"input_tokens":[0-9]+/))                 { i  = substr($0, RSTART+15, RLENGTH-15) }
      if (match($0, /"output_tokens":[0-9]+/))                { o  = substr($0, RSTART+16, RLENGTH-16) }
      if (match($0, /"cache_read_input_tokens":[0-9]+/))      { cr = substr($0, RSTART+26, RLENGTH-26) }
      if (match($0, /"cache_creation_input_tokens":[0-9]+/))  { cw = substr($0, RSTART+30, RLENGTH-30) }
      si+=i; so+=o; scr+=cr; scw+=cw
      last_i = i
    }
    END { printf "%d %d %d %d %d", si, so, scr, scw, last_i }'
  )
fi

# Если процент не пришёл — считаем из last_inp
if [ -z "$used_pct" ] && [ -n "$last_inp" ] && [ "$last_inp" -gt 0 ] && [ -n "$ctx_size" ] && [ "$ctx_size" -gt 0 ]; then
  used_pct=$(awk "BEGIN{printf \"%.1f\", ($last_inp/$ctx_size)*100}")
fi

# Форматтер: 0..999 -> "N", 1k..999k -> "Nk", >=1M -> "N.NM"
fmt_tok() {
  local n=$1
  if [ "$n" -lt 1000 ]; then
    printf '%d' "$n"
  elif [ "$n" -lt 1000000 ]; then
    awk "BEGIN{printf \"%dk\", $n/1000}"
  else
    awk "BEGIN{printf \"%.1fM\", $n/1000000}"
  fi
}

if [ -n "$used_pct" ]; then
  used_int=$(printf '%.0f' "$used_pct")
  if [ "$used_int" -ge 80 ]; then
    ctx_color="$RED"
  elif [ "$used_int" -ge 50 ]; then
    ctx_color="$YELLOW"
  else
    ctx_color="$GREEN"
  fi

  # Прогресс-бар (8 ячеек — компактно)
  bar_total=8
  bar_filled=$(( used_int * bar_total / 100 ))
  [ "$bar_filled" -gt "$bar_total" ] && bar_filled=$bar_total
  [ "$bar_filled" -lt 0 ] && bar_filled=0
  bar_empty=$(( bar_total - bar_filled ))
  bar=""
  for ((i=0; i<bar_filled; i++)); do bar+="▰"; done
  for ((i=0; i<bar_empty;  i++)); do bar+="▱"; done

  ctx_line="${ctx_color}${bar} ${used_int}%${RESET}"

  # Текущее использование окна (used / max).
  # Считаем used_tok из процента, чтобы число всегда совпадало с баром.
  # last_inp ненадёжен: последний usage в transcript может быть от sub-agent
  # с крошечным input_tokens, тогда получится "5/1.0M" при 10% бара.
  used_tok=$(awk "BEGIN{printf \"%.0f\", $ctx_size*$used_pct/100}")
  used_fmt=$(fmt_tok "$used_tok")
  ctx_max_fmt=$(fmt_tok "$ctx_size")
  ctx_line="${ctx_line} ${DIM}(${used_fmt}/${ctx_max_fmt})${RESET}"
else
  ctx_line="${DIM}—${RESET}"
fi

# --- 5a. Токены за сессию (отдельная строка tok) ---
tok_line=""
if [ "$sum_in" -gt 0 ] || [ "$sum_out" -gt 0 ] || [ "$sum_cr" -gt 0 ] || [ "$sum_cw" -gt 0 ]; then
  in_fmt=$(fmt_tok "$sum_in")
  out_fmt=$(fmt_tok "$sum_out")
  cr_fmt=$(fmt_tok "$sum_cr")
  cw_fmt=$(fmt_tok "$sum_cw")
  # cache hit rate = cache_read / (in + cache_read + cache_write)
  total_input=$(( sum_in + sum_cr + sum_cw ))
  if [ "$total_input" -gt 0 ] && [ "$sum_cr" -gt 0 ]; then
    hit_pct=$(awk "BEGIN{printf \"%.0f\", ($sum_cr/$total_input)*100}")
    if   [ "$hit_pct" -ge 70 ]; then hit_color="$GREEN"
    elif [ "$hit_pct" -ge 40 ]; then hit_color="$YELLOW"
    else hit_color="$RED"; fi
    cache_block="${DIM}cache${RESET} ${hit_color}${hit_pct}%${RESET} ${DIM}(r${RESET} ${cr_fmt} ${DIM}w${RESET} ${cw_fmt}${DIM})${RESET}"
  else
    cache_block="${DIM}cache r${RESET} ${cr_fmt} ${DIM}w${RESET} ${cw_fmt}"
  fi
  tok_line="${DIM}in${RESET} ${in_fmt} ${DOT} ${DIM}out${RESET} ${out_fmt} ${DOT} ${cache_block}"
fi

# --- 5b. Сессия: стоимость, длительность, diff-статистика ---
# Claude Code присылает накопленные значения за весь процесс claude.
# Чтобы /clear "обнулял" задачу — храним baseline на session_id и вычитаем.
cost_usd=$(echo "$input" | jq -r '.cost.total_cost_usd // empty')
dur_ms=$(echo "$input" | jq -r '.cost.total_duration_ms // empty')
lines_add=$(echo "$input" | jq -r '.cost.total_lines_added // empty')
lines_del=$(echo "$input" | jq -r '.cost.total_lines_removed // empty')

metrics_dir="$HOME/.claude/cache/metrics"
mkdir -p "$metrics_dir" 2>/dev/null
global_last="$metrics_dir/global_last.txt"

apply_baseline() {
  # $1=имя метрики, $2=текущее значение; возвращает delta (>=0)
  local name=$1 cur=$2
  [ -z "$cur" ] && { echo ""; return; }
  local baseline_file="$metrics_dir/${session_id}_${name}.txt"
  if [ ! -f "$baseline_file" ]; then
    # Первый запуск в этой сессии: берём последнее значение из предыдущей сессии
    local prev=0
    if [ -f "$global_last" ]; then
      prev=$(grep "^${name}=" "$global_last" 2>/dev/null | tail -1 | cut -d= -f2)
      [ -z "$prev" ] && prev=0
    fi
    echo "$prev" > "$baseline_file"
  fi
  local b
  b=$(cat "$baseline_file" 2>/dev/null || echo 0)
  # Если текущее значение меньше baseline — значит, был сброс (новый процесс / /clear),
  # и Claude Code начал считать заново. Обновляем baseline на 0 и принимаем cur за delta.
  if awk "BEGIN{exit !($cur < $b)}"; then
    echo 0 > "$baseline_file"
    b=0
  fi
  awk "BEGIN{d=$cur-$b; if(d<0)d=0; print d}"
}

cost_usd=$(apply_baseline cost "$cost_usd")
dur_ms=$(apply_baseline dur "$dur_ms")
lines_add=$(apply_baseline ladd "$lines_add")
lines_del=$(apply_baseline ldel "$lines_del")

# Снапшот предыдущего global_last.cost ДО перезаписи — нужен ниже для
# bootstrap prev_abs в spend_index, когда у новой сессии ещё нет _lastabs.txt.
prev_global_cost=0
if [ -f "$global_last" ]; then
  prev_global_cost=$(grep "^cost=" "$global_last" 2>/dev/null | tail -1 | cut -d= -f2)
  [ -z "$prev_global_cost" ] && prev_global_cost=0
fi

# Обновляем глобальный last (абсолютные значения для следующей сессии)
{
  abs_cost=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')
  abs_dur=$(echo "$input"  | jq -r '.cost.total_duration_ms // 0')
  abs_la=$(echo "$input"   | jq -r '.cost.total_lines_added // 0')
  abs_ld=$(echo "$input"   | jq -r '.cost.total_lines_removed // 0')
  printf 'cost=%s\ndur=%s\nladd=%s\nldel=%s\n' "$abs_cost" "$abs_dur" "$abs_la" "$abs_ld" > "$global_last"
} 2>/dev/null

# dur/lines должны быть целыми
[ -n "$dur_ms" ]    && dur_ms=$(printf '%.0f' "$dur_ms")
[ -n "$lines_add" ] && lines_add=$(printf '%.0f' "$lines_add")
[ -n "$lines_del" ] && lines_del=$(printf '%.0f' "$lines_del")

ses_parts=()

if [ -n "$cost_usd" ]; then
  cost_fmt=$(awk "BEGIN{printf \"%.2f\", $cost_usd}")
  ses_parts+=("${YELLOW}\$${cost_fmt}${RESET}")
fi

if [ -n "$dur_ms" ]; then
  dur_s=$(( dur_ms / 1000 ))
  if   [ "$dur_s" -lt 60 ];   then dur_fmt="${dur_s}s"
  elif [ "$dur_s" -lt 3600 ]; then dur_fmt="$(( dur_s / 60 ))m"
  elif [ "$dur_s" -lt 86400 ]; then dur_fmt="$(( dur_s / 3600 ))h $(( (dur_s % 3600) / 60 ))m"
  else dur_fmt="$(( dur_s / 86400 ))d $(( (dur_s % 86400) / 3600 ))h"
  fi
  ses_parts+=("${dur_fmt}")
fi

if [ -n "$lines_add" ] || [ -n "$lines_del" ]; then
  [ -z "$lines_add" ] && lines_add=0
  [ -z "$lines_del" ] && lines_del=0
  ses_parts+=("${GREEN}+${lines_add}${RESET} ${RED}-${lines_del}${RESET}")
fi

ses_line=""
if [ "${#ses_parts[@]}" -gt 0 ]; then
  ses_line="${ses_parts[0]}"
  for ((i=1; i<${#ses_parts[@]}; i++)); do
    ses_line="${ses_line} ${DOT} ${ses_parts[$i]}"
  done
fi

# --- 5c. Spend: накопленные траты за 7d / 30d / 90d / 180d / 365d ---
# Два индекса:
#   spend_index_api.txt — реальные списания (когда подключён ANTHROPIC_API_KEY)
#   spend_index_sub.txt — API-эквивалент при работе на подписке (Pro/Max)
# Активный индекс выбирается по auth_mode на каждый рендер. Дельта abs_cost пишется
# только в активный — так смена тарифа не смешивает счётчики.
api_line=""
sub_line=""

# Auth mode: API-ключ (env) → реальные деньги, иначе подписка → API-эквивалент
if [ -n "${ANTHROPIC_API_KEY:-}" ]; then
  auth_mode="api"
else
  auth_mode="sub"
fi

spend_index_api="$metrics_dir/spend_index_api.txt"
spend_index_sub="$metrics_dir/spend_index_sub.txt"

# Миграция: старый общий spend_index.txt → sub (раньше счётчик считался для подписки)
if [ -f "$metrics_dir/spend_index.txt" ] && [ ! -f "$spend_index_sub" ]; then
  mv "$metrics_dir/spend_index.txt" "$spend_index_sub" 2>/dev/null
fi

if [ "$auth_mode" = "api" ]; then
  active_spend_index="$spend_index_api"
else
  active_spend_index="$spend_index_sub"
fi

abs_cost_now=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')

if [ -n "$session_id" ] && awk "BEGIN{exit !($abs_cost_now > 0)}"; then
  session_lastabs="$metrics_dir/${session_id}_lastabs.txt"
  prev_abs=0
  if [ -f "$session_lastabs" ]; then
    prev_abs=$(cat "$session_lastabs" 2>/dev/null || echo 0)
  else
    # Первый рендер новой сессии: бутстрапим из снапшота прошлого global_last
    # (взят ДО перезаписи выше). Без этого саб-агенты / новый session_id внутри
    # живого процесса видят кумулятив родителя и отдают весь абсолют как
    # дельту → задвоение в spend_index.
    prev_abs=$prev_global_cost
  fi
  # Внутри одного процесса cost растёт монотонно. Если cur<prev — был ресет.
  if awk "BEGIN{exit !($abs_cost_now < $prev_abs)}"; then
    delta=$abs_cost_now
  else
    delta=$(awk "BEGIN{printf \"%.6f\", $abs_cost_now - $prev_abs}")
  fi
  echo "$abs_cost_now" > "$session_lastabs"

  today=$(date +%Y-%m-%d)
  cutoff365=$(_date_days_ago 364)

  if awk "BEGIN{exit !($delta > 0)}" && [ -n "$cutoff365" ]; then
    [ -f "$active_spend_index" ] || : > "$active_spend_index"
    # mkdir-based lock — на macOS flock по умолчанию отсутствует.
    # Без блокировки параллельные claude-процессы (sub-agents и т.п.)
    # теряют друг другу обновления через last-write-wins на mv,
    # что особенно болезненно при day-rollover: вчерашняя строка пропадает.
    spend_lock="${active_spend_index}.lockdir"
    # Stale-lock cleanup: если lockdir старше 30s, прошлый рендер упал.
    # Важно: НЕ используем `|| echo 0` fallback — при race на stat это даёт
    # age=epoch_now → ложное срабатывание cleanup и снос валидного lock.
    if [ -d "$spend_lock" ]; then
      lock_mtime=$(_stat_mtime "$spend_lock")
      if [ -n "$lock_mtime" ]; then
        lock_age=$(( $(date +%s) - lock_mtime ))
        [ "$lock_age" -gt 30 ] && rmdir "$spend_lock" 2>/dev/null
      fi
    fi
    lock_acquired=0
    for ((attempt=0; attempt<100; attempt++)); do
      if mkdir "$spend_lock" 2>/dev/null; then
        lock_acquired=1
        break
      fi
      sleep 0.02
    done
    if [ "$lock_acquired" = "1" ]; then
      awk -F= -v today="$today" -v delta="$delta" -v cutoff="$cutoff365" '
        BEGIN { found=0 }
        NF==2 && $1 >= cutoff {
          if ($1 == today) { printf "%s=%.6f\n", $1, $2 + delta; found=1 }
          else print
        }
        END { if (!found) printf "%s=%.6f\n", today, delta }
      ' "$active_spend_index" > "${active_spend_index}.tmp.$$" 2>/dev/null \
        && mv "${active_spend_index}.tmp.$$" "$active_spend_index"
      rmdir "$spend_lock" 2>/dev/null
    fi
  fi
fi

# Хелпер: читает индекс и возвращает строку для отображения с указанной меткой и активностью.
# $1=path, $2=label (api|equiv), $3=is_active (1|0)
build_spend_line() {
  local path="$1" label="$2" active="$3"
  [ -f "$path" ] || return
  [ -s "$path" ] || return
  local c1 c7 c30 c90 c180 c365
  c1=$(date +%Y-%m-%d 2>/dev/null)   # только сегодня
  c7=$(_date_days_ago 6)
  c30=$(_date_days_ago 29)
  c90=$(_date_days_ago 89)
  c180=$(_date_days_ago 179)
  c365=$(_date_days_ago 364)
  [ -z "$c1" ] || [ -z "$c365" ] && return
  local s1 s7 s30 s90 s180 s365
  read -r s1 s7 s30 s90 s180 s365 < <(awk -F= \
    -v c1="$c1" -v c7="$c7" -v c30="$c30" -v c90="$c90" -v c180="$c180" -v c365="$c365" '
    NF==2 {
      if ($1 >= c1)   s1   += $2
      if ($1 >= c7)   s7   += $2
      if ($1 >= c30)  s30  += $2
      if ($1 >= c90)  s90  += $2
      if ($1 >= c180) s180 += $2
      if ($1 >= c365) s365 += $2
    }
    END { printf "%.2f %.2f %.2f %.2f %.2f %.2f", s1+0, s7+0, s30+0, s90+0, s180+0, s365+0 }
  ' "$path")
  awk "BEGIN{exit !($s365 > 0)}" || return

  # Активная строка — yellow, неактивная (history) — DIM
  local money_color="$YELLOW"
  [ "$active" = "1" ] || money_color="$DIM"

  printf '%s1d%s %s$%s%s %s %s7d%s %s$%s%s %s %s30d%s %s$%s%s %s %s90d%s %s$%s%s %s %s180d%s %s$%s%s %s %s365d%s %s$%s%s' \
    "$DIM" "$RESET" "$money_color" "$s1"   "$RESET" "$DOT" \
    "$DIM" "$RESET" "$money_color" "$s7"   "$RESET" "$DOT" \
    "$DIM" "$RESET" "$money_color" "$s30"  "$RESET" "$DOT" \
    "$DIM" "$RESET" "$money_color" "$s90"  "$RESET" "$DOT" \
    "$DIM" "$RESET" "$money_color" "$s180" "$RESET" "$DOT" \
    "$DIM" "$RESET" "$money_color" "$s365" "$RESET"
}

if [ "$auth_mode" = "api" ]; then
  api_line=$(build_spend_line "$spend_index_api" "api"   1)
  sub_line=$(build_spend_line "$spend_index_sub" "equiv" 0)
else
  sub_line=$(build_spend_line "$spend_index_sub" "equiv" 1)
  api_line=$(build_spend_line "$spend_index_api" "api"   0)
fi

# --- 6. Лимиты Anthropic (5h / 7d) ---
fmt_remaining() {
  local resets_at="$1"
  [ -z "$resets_at" ] && { echo ""; return; }
  local now diff h m d
  now=$(date +%s)
  diff=$(( resets_at - now ))
  [ "$diff" -le 0 ] && { echo "now"; return; }
  if [ "$diff" -ge 86400 ]; then
    d=$(( diff / 86400 ))
    h=$(( (diff % 86400) / 3600 ))
    echo "${d}d ${h}h"
  elif [ "$diff" -ge 3600 ]; then
    h=$(( diff / 3600 ))
    m=$(( (diff % 3600) / 60 ))
    echo "${h}h ${m}m"
  else
    m=$(( diff / 60 ))
    echo "${m}m"
  fi
}

build_limit_line() {
  local label="$1" pct="$2" resets="$3"
  [ -z "$pct" ] && return
  local pct_int color bar bar_filled bar_empty i
  pct_int=$(printf '%.0f' "$pct")
  if   [ "$pct_int" -ge 80 ]; then color="$RED"
  elif [ "$pct_int" -ge 50 ]; then color="$YELLOW"
  else color="$GREEN"; fi
  bar_filled=$(( pct_int * 8 / 100 ))
  [ "$bar_filled" -gt 8 ] && bar_filled=8
  [ "$bar_filled" -lt 0 ] && bar_filled=0
  bar_empty=$(( 8 - bar_filled ))
  bar=""
  for ((i=0; i<bar_filled; i++)); do bar+="▰"; done
  for ((i=0; i<bar_empty;  i++)); do bar+="▱"; done
  local out_line="${DIM}${label}${RESET} ${color}${bar} ${pct_int}%${RESET}"
  local rem
  rem=$(fmt_remaining "$resets")
  [ -n "$rem" ] && out_line="${out_line} ${DIM}(${rem})${RESET}"
  printf '%s' "$out_line"
}

five_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
five_reset=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
seven_pct=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
seven_reset=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')

five_line=$(build_limit_line "5h" "$five_pct" "$five_reset")
seven_line=$(build_limit_line "7d" "$seven_pct" "$seven_reset")

# --- Хелперы для табличной отрисовки ---
# Удаляет ANSI escape-последовательности
strip_ansi() {
  printf '%s' "$1" | LC_ALL=C sed $'s/\033\\[[0-9;]*m//g'
}
# Видимая длина строки (без ANSI). Для одно-колонных уникод-символов даёт правильный результат.
vlen() {
  local s
  s=$(strip_ansi "$1")
  echo "${#s}"
}
# Повторитель символа: rep <n> <char>
rep() {
  local n=$1 ch=$2 s=""
  for ((i=0; i<n; i++)); do s+="$ch"; done
  printf '%s' "$s"
}

# --- Подготовка строк таблицы ---
# Объединяем lim в одну ячейку
lim_line=""
if [ -n "$five_line" ] && [ -n "$seven_line" ]; then
  lim_line="${five_line} ${SEP} ${seven_line}"
elif [ -n "$five_line" ]; then
  lim_line="$five_line"
elif [ -n "$seven_line" ]; then
  lim_line="$seven_line"
fi

# Массив пар "label|content" — пустые секции пропускаются
rows=()
[ -n "$git_line" ] && rows+=("git|${git_line}")
[ -n "$arch_line" ] && rows+=("arch|${arch_line}")
rows+=("ctx|${ctx_line}")
[ -n "$tok_line" ] && rows+=("tok|${tok_line}")
[ -n "$ses_line" ] && rows+=("ses|${ses_line}")
[ -n "$api_line" ] && rows+=("api|${api_line}")
[ -n "$sub_line" ] && rows+=("equiv|${sub_line}")
[ -n "$lim_line" ] && rows+=("lim|${lim_line}")

# --- Borderless render ---
# Шапка — модель · путь · auth (режим не дублируем — он уже в нижней панели Claude Code)
if [ "$auth_mode" = "api" ]; then
  auth_badge="${RED}api${RESET}"
else
  auth_badge="${GREEN}sub${RESET}"
fi
title_content="${BOLD}${MAGENTA}${model}${RESET} ${DOT} ${CYAN}${cwd}${RESET} ${DOT} ${auth_badge}"
printf '%s\n' "$title_content"

# Все метки паддятся до 5 символов (длина самой длинной — `equiv`),
# чтобы значения всех строк начинались с одной колонки.
LABEL_W=5

# Имя сессии (auto или /rename) — отдельной строкой
if [ -n "$session_name" ]; then
  printf '%s%-*s%s  %s%s%s\n' "${DIM}" "$LABEL_W" "name" "${RESET}" "${BOLD}${YELLOW}" "$session_name" "${RESET}"
fi
# ID сессии — для copy/paste в `claude --resume <id>`
if [ -n "$session_id" ]; then
  printf '%s%-*s%s  %s%s%s\n' "${DIM}" "$LABEL_W" "id" "${RESET}" "${DIM}" "$session_id" "${RESET}"
fi

# Строки с DIM-меткой слева и контентом справа
for r in "${rows[@]}"; do
  label="${r%%|*}"
  content="${r#*|}"
  printf '%s%-*s%s  %s\n' "${DIM}" "$LABEL_W" "$label" "${RESET}" "$content"
done
