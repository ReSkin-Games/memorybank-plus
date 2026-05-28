#!/usr/bin/env bash
#
# MemoryBank+ installer
# Installs memory-bank/ skeleton + 8 slash-commands into the current project.
#
# Usage:
#   bash install.sh                       # interactive
#   bash install.sh --lang ru             # force Russian
#   bash install.sh --lang en             # force English
#   bash install.sh --target claude       # force target
#   bash install.sh --target cursor
#   bash install.sh --target codex
#   bash install.sh --target generic
#   bash install.sh --dry-run             # show what would happen
#   bash install.sh --no-skills           # skip claude-mem/supabase/debug-agent setup
#   bash install.sh --statusline          # install Claude Code status line (no prompt)
#   bash install.sh --no-statusline       # skip status line install (no prompt)
#

set -euo pipefail

# ─── Locate installer source ──────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/template"
COMMANDS_DIR="$SCRIPT_DIR/commands"

# ─── Defaults ─────────────────────────────────────────────────────────────
LANG_CHOICE=""
TARGET=""
DRY_RUN=0
NO_SKILLS=0
STATUSLINE=""        # "" = ask interactively, "yes" = install, "no" = skip
PROJECT_DIR="$(pwd)"

# ─── Parse args ───────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --lang) LANG_CHOICE="$2"; shift 2 ;;
    --target) TARGET="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --no-skills) NO_SKILLS=1; shift ;;
    --statusline) STATUSLINE="yes"; shift ;;
    --no-statusline) STATUSLINE="no"; shift ;;
    -h|--help)
      sed -n '4,22p' "$0"; exit 0 ;;
    *) echo "Unknown arg: $1"; exit 1 ;;
  esac
done

# ─── Colors (basic) ───────────────────────────────────────────────────────
if [[ -t 1 ]]; then
  C_BOLD="\033[1m"; C_DIM="\033[2m"; C_GREEN="\033[32m"; C_YELLOW="\033[33m"; C_RESET="\033[0m"
else
  C_BOLD=""; C_DIM=""; C_GREEN=""; C_YELLOW=""; C_RESET=""
fi

say() { echo -e "$@"; }
hr()  { echo "────────────────────────────────────────────────────────────"; }
do_or_dry() {
  if [[ $DRY_RUN -eq 1 ]]; then
    say "${C_DIM}[dry-run] $*${C_RESET}"
  else
    eval "$@"
  fi
}

# ─── Ask for language ─────────────────────────────────────────────────────
if [[ -z "$LANG_CHOICE" ]]; then
  hr
  say "${C_BOLD}MemoryBank+ installer${C_RESET}"
  hr
  say "Выбери язык команд / Choose command language:"
  say "  ${C_BOLD}1${C_RESET}) Русский"
  say "  ${C_BOLD}2${C_RESET}) English"
  read -rp "→ [1/2]: " ans
  case "$ans" in
    1|"") LANG_CHOICE="ru" ;;
    2)    LANG_CHOICE="en" ;;
    *)    echo "Unknown choice"; exit 1 ;;
  esac
fi

if [[ ! -d "$COMMANDS_DIR/$LANG_CHOICE" ]]; then
  echo "Language pack not found: $COMMANDS_DIR/$LANG_CHOICE"
  exit 1
fi

# ─── Detect target environment ────────────────────────────────────────────
detect_target() {
  if [[ -n "$TARGET" ]]; then echo "$TARGET"; return; fi
  # Heuristics: Claude Code is most common when ~/.claude exists.
  # If multiple candidates exist, ask.
  local has_claude=0 has_cursor=0 has_codex=0
  [[ -d "$HOME/.claude" ]] && has_claude=1
  command -v cursor >/dev/null 2>&1 && has_cursor=1
  [[ -d ".cursor" ]] && has_cursor=1
  [[ -d "$HOME/.codex" ]] && has_codex=1

  local count=$((has_claude + has_cursor + has_codex))
  if [[ $count -eq 1 ]]; then
    [[ $has_claude -eq 1 ]] && { echo "claude"; return; }
    [[ $has_cursor -eq 1 ]] && { echo "cursor"; return; }
    [[ $has_codex  -eq 1 ]] && { echo "codex"; return; }
  fi

  hr
  if [[ "$LANG_CHOICE" == "ru" ]]; then
    say "Выбери целевую среду / target environment:"
    say "  ${C_BOLD}1${C_RESET}) Claude Code  (команды → ~/.claude/commands/)"
    say "  ${C_BOLD}2${C_RESET}) Cursor       (команды → .cursor/commands/ в проекте)"
    say "  ${C_BOLD}3${C_RESET}) Codex CLI    (команды → ~/.codex/prompts/)"
    say "  ${C_BOLD}4${C_RESET}) Generic      (правила → AGENTS.md, команды копируются в .memory-bank-commands/)"
  else
    say "Choose target environment:"
    say "  ${C_BOLD}1${C_RESET}) Claude Code  (commands → ~/.claude/commands/)"
    say "  ${C_BOLD}2${C_RESET}) Cursor       (commands → .cursor/commands/ in project)"
    say "  ${C_BOLD}3${C_RESET}) Codex CLI    (commands → ~/.codex/prompts/)"
    say "  ${C_BOLD}4${C_RESET}) Generic      (rules → AGENTS.md, commands → .memory-bank-commands/)"
  fi
  read -rp "→ [1/2/3/4]: " ans
  case "$ans" in
    1|"") echo "claude" ;;
    2)    echo "cursor" ;;
    3)    echo "codex" ;;
    4)    echo "generic" ;;
    *)    echo "claude" ;;
  esac
}

TARGET="$(detect_target)"

# Resolve command install dir
case "$TARGET" in
  claude)  CMD_INSTALL_DIR="$HOME/.claude/commands" ;;
  cursor)  CMD_INSTALL_DIR="$PROJECT_DIR/.cursor/commands" ;;
  codex)   CMD_INSTALL_DIR="$HOME/.codex/prompts" ;;
  generic) CMD_INSTALL_DIR="$PROJECT_DIR/.memory-bank-commands" ;;
  *) echo "Unknown target: $TARGET"; exit 1 ;;
esac

hr
say "${C_BOLD}Plan:${C_RESET}"
say "  Project:     $PROJECT_DIR"
say "  Language:    $LANG_CHOICE"
say "  Target:      $TARGET"
say "  Memory Bank: $PROJECT_DIR/memory-bank/"
say "  Commands:    $CMD_INSTALL_DIR/"
hr

# ─── 1. Copy memory-bank skeleton ────────────────────────────────────────
if [[ -d "$PROJECT_DIR/memory-bank" ]]; then
  say "${C_YELLOW}⚠ memory-bank/ уже существует — пропускаю скелет, не перезаписываю${C_RESET}"
else
  do_or_dry "cp -R '$TEMPLATE_DIR/memory-bank' '$PROJECT_DIR/memory-bank'"
  say "${C_GREEN}✓${C_RESET} Скелет memory-bank/ создан"
fi

# ─── 2. Install commands (assembled from _shared + body) ─────────────────
do_or_dry "mkdir -p '$CMD_INSTALL_DIR'"

SHARED_PARALLEL="$COMMANDS_DIR/_shared/parallel-tasks.$LANG_CHOICE.md"
SHARED_READING="$COMMANDS_DIR/_shared/reading-discipline.$LANG_CHOICE.md"

assemble_command() {
  local src="$1"   # path to body
  local dst="$2"   # final command file
  local needs_shared="$3"   # 1 = include shared blocks, 0 = no

  if [[ $DRY_RUN -eq 1 ]]; then
    say "${C_DIM}[dry-run] assemble $src → $dst${C_RESET}"
    return
  fi

  if [[ "$needs_shared" == "1" ]]; then
    {
      # Body up to first marker, then shared blocks, then rest
      # Simple approach: prepend a "see shared rules" section after the first H1
      head -n 3 "$src"
      echo ""
      cat "$SHARED_PARALLEL"
      echo ""
      cat "$SHARED_READING"
      echo ""
      tail -n +4 "$src"
    } > "$dst"
  else
    cp "$src" "$dst"
  fi
}

for cmd in mb-init mb-bootstrap van plan creative build reflect archive; do
  src="$COMMANDS_DIR/$LANG_CHOICE/$cmd.md"
  if [[ ! -f "$src" ]]; then
    say "${C_YELLOW}⚠ command not found: $src — skipping${C_RESET}"
    continue
  fi
  dst="$CMD_INSTALL_DIR/$cmd.md"
  needs_shared=1
  # mb-init and mb-bootstrap don't strictly need shared blocks (no parallel tasks yet)
  [[ "$cmd" == "mb-init" || "$cmd" == "mb-bootstrap" ]] && needs_shared=0
  assemble_command "$src" "$dst" "$needs_shared"
done
say "${C_GREEN}✓${C_RESET} 8 команд установлены в $CMD_INSTALL_DIR/"

# ─── 3. Install rules file ───────────────────────────────────────────────
install_rules() {
  case "$TARGET" in
    claude)  TARGET_RULES="$PROJECT_DIR/CLAUDE.md";    SRC_RULES="$TEMPLATE_DIR/rules/CLAUDE.md" ;;
    cursor)  TARGET_RULES="$PROJECT_DIR/.cursorrules"; SRC_RULES="$TEMPLATE_DIR/rules/.cursorrules" ;;
    codex)   TARGET_RULES="$PROJECT_DIR/AGENTS.md";    SRC_RULES="$TEMPLATE_DIR/rules/AGENTS.md" ;;
    generic) TARGET_RULES="$PROJECT_DIR/AGENTS.md";    SRC_RULES="$TEMPLATE_DIR/rules/AGENTS.md" ;;
  esac

  if [[ -f "$TARGET_RULES" ]]; then
    # Already exists — append marked block, don't overwrite
    if grep -q "<!-- MEMORY-BANK RULES BEGIN -->" "$TARGET_RULES" 2>/dev/null; then
      say "${C_YELLOW}⚠ $TARGET_RULES уже содержит memory-bank блок — пропускаю${C_RESET}"
    else
      do_or_dry "{ echo ''; echo '<!-- MEMORY-BANK RULES BEGIN -->'; cat '$SRC_RULES'; echo '<!-- MEMORY-BANK RULES END -->'; } >> '$TARGET_RULES'"
      say "${C_GREEN}✓${C_RESET} MemoryBank+ блок дописан в $TARGET_RULES"
    fi
  else
    do_or_dry "cp '$SRC_RULES' '$TARGET_RULES'"
    say "${C_GREEN}✓${C_RESET} $TARGET_RULES создан"
  fi
}
install_rules

# ─── 4. Basic project autodetect → techContext.md ────────────────────────
fill_tech_context() {
  local tc="$PROJECT_DIR/memory-bank/techContext.md"
  [[ ! -f "$tc" ]] && return
  # Only enrich if it's still a stock template (contains TODO placeholder)
  if ! grep -q "<!-- TODO: " "$tc" 2>/dev/null; then return; fi

  local detected=""
  [[ -f "$PROJECT_DIR/package.json" ]]   && detected+="- package.json found (Node.js / JS / TS project)\n"
  [[ -f "$PROJECT_DIR/Cargo.toml" ]]     && detected+="- Cargo.toml found (Rust project)\n"
  [[ -f "$PROJECT_DIR/pyproject.toml" ]] && detected+="- pyproject.toml found (Python project)\n"
  [[ -f "$PROJECT_DIR/go.mod" ]]         && detected+="- go.mod found (Go project)\n"
  [[ -f "$PROJECT_DIR/Gemfile" ]]        && detected+="- Gemfile found (Ruby project)\n"
  [[ -f "$PROJECT_DIR/composer.json" ]]  && detected+="- composer.json found (PHP project)\n"
  [[ -d "$PROJECT_DIR/supabase" ]]       && detected+="- supabase/ directory (Supabase project)\n"
  [[ -f "$PROJECT_DIR/vite.config.js" || -f "$PROJECT_DIR/vite.config.ts" ]] && detected+="- Vite config found\n"
  [[ -f "$PROJECT_DIR/next.config.js" || -f "$PROJECT_DIR/next.config.ts" ]] && detected+="- Next.js config found\n"

  if [[ -n "$detected" && $DRY_RUN -eq 0 ]]; then
    {
      echo ""
      echo "## Auto-detected by installer"
      echo ""
      echo -e "$detected"
      echo "_Run \`/mb-bootstrap\` to let the agent enrich this section by reading the codebase._"
    } >> "$tc"
    say "${C_GREEN}✓${C_RESET} techContext.md обогащён базовыми фактами"
  fi
}
fill_tech_context

# ─── 5. Detect "fresh vs existing" project → suggest next step ───────────
detect_project_state() {
  local has_code=0
  for d in src app lib pages components hooks; do
    if [[ -d "$PROJECT_DIR/$d" ]]; then
      local n
      n=$(find "$PROJECT_DIR/$d" -type f 2>/dev/null | head -50 | wc -l | tr -d ' ')
      if [[ "${n:-0}" -ge 10 ]]; then has_code=1; break; fi
    fi
  done
  echo "$has_code"
}
HAS_CODE="$(detect_project_state)"

# ─── 6. codegraph navigation layer (idempotent) ──────────────────────────
# Drops the snapshot script + MCP config + README + npm script, then builds
# the index ONLY if it doesn't exist yet. An existing index is reused as-is,
# never force-rebuilt here.
CG_PKG="@colbymchenry/codegraph@0.9.1"
setup_codegraph() {
  [[ "$HAS_CODE" != "1" ]] && return   # nothing to index in an empty project

  hr
  say "${C_BOLD}codegraph (навигационный слой):${C_RESET}"

  # 6a. snapshot script
  if [[ ! -f "$PROJECT_DIR/scripts/codegraph-snapshot.mjs" ]]; then
    do_or_dry "mkdir -p '$PROJECT_DIR/scripts'"
    do_or_dry "cp '$TEMPLATE_DIR/codegraph/codegraph-snapshot.mjs' '$PROJECT_DIR/scripts/codegraph-snapshot.mjs'"
    say "${C_GREEN}✓${C_RESET} scripts/codegraph-snapshot.mjs"
  else
    say "${C_YELLOW}⚠ scripts/codegraph-snapshot.mjs уже есть — пропускаю${C_RESET}"
  fi

  # 6b. .mcp.json — create if absent; never clobber existing MCP servers
  if [[ ! -f "$PROJECT_DIR/.mcp.json" ]]; then
    do_or_dry "cp '$TEMPLATE_DIR/codegraph/mcp.json' '$PROJECT_DIR/.mcp.json'"
    say "${C_GREEN}✓${C_RESET} .mcp.json (codegraph MCP)"
  elif ! grep -q '"codegraph"' "$PROJECT_DIR/.mcp.json" 2>/dev/null; then
    say "${C_YELLOW}⚠ .mcp.json есть без codegraph — добавь сервер вручную (memory-bank/codegraph/README.md)${C_RESET}"
  else
    say "${C_YELLOW}⚠ .mcp.json уже содержит codegraph — пропускаю${C_RESET}"
  fi

  # 6c. README (covers the case where memory-bank/ already existed → skeleton skipped)
  if [[ ! -f "$PROJECT_DIR/memory-bank/codegraph/README.md" ]]; then
    do_or_dry "mkdir -p '$PROJECT_DIR/memory-bank/codegraph'"
    do_or_dry "cp '$TEMPLATE_DIR/memory-bank/codegraph/README.md' '$PROJECT_DIR/memory-bank/codegraph/README.md'"
    say "${C_GREEN}✓${C_RESET} memory-bank/codegraph/README.md"
  fi

  # 6d. gitignore .codegraph/
  if [[ -f "$PROJECT_DIR/.gitignore" ]] && ! grep -qE '^\.codegraph/?$' "$PROJECT_DIR/.gitignore" 2>/dev/null; then
    do_or_dry "printf '\n# codegraph local index (rebuilt per machine)\n.codegraph/\n' >> '$PROJECT_DIR/.gitignore'"
    say "${C_GREEN}✓${C_RESET} .gitignore += .codegraph/"
  fi

  # 6e. npm script (idempotent)
  if [[ -f "$PROJECT_DIR/package.json" ]] && command -v npm >/dev/null 2>&1; then
    if ! grep -q '"codegraph:snapshot"' "$PROJECT_DIR/package.json" 2>/dev/null; then
      do_or_dry "(cd '$PROJECT_DIR' && npm pkg set 'scripts.codegraph:snapshot=node --disable-warning=ExperimentalWarning scripts/codegraph-snapshot.mjs') || true"
      say "${C_GREEN}✓${C_RESET} package.json += npm run codegraph:snapshot"
    fi
  fi

  # 6f. THE KEY BIT — index: build if absent, reuse if present
  if [[ -f "$PROJECT_DIR/.codegraph/codegraph.db" ]]; then
    say "${C_GREEN}✓${C_RESET} codegraph индекс уже есть — использую существующий, не пересобираю"
  elif command -v npx >/dev/null 2>&1; then
    say "  индекса нет — строю первый (это займёт несколько секунд)…"
    # The snapshot script init+indexes, then exports. Even if Node < 22 fails the
    # export, the index (.codegraph/) is already built by its init/index step.
    do_or_dry "(cd '$PROJECT_DIR' && node --disable-warning=ExperimentalWarning scripts/codegraph-snapshot.mjs >/dev/null 2>&1) || true"
    if [[ $DRY_RUN -eq 1 ]]; then
      say "${C_GREEN}✓${C_RESET} (dry-run) индекс был бы построен"
    elif [[ -f "$PROJECT_DIR/.codegraph/codegraph.db" ]]; then
      say "${C_GREEN}✓${C_RESET} codegraph индекс построен (+ снимок graph.json при Node ≥ 22)"
    else
      say "${C_YELLOW}⚠ автопостроение не удалось — запусти вручную: npm run codegraph:snapshot${C_RESET}"
    fi
  else
    say "${C_YELLOW}⚠ npx/Node не найден — граф не построен. Поставь Node, затем: npm run codegraph:snapshot${C_RESET}"
  fi
}
setup_codegraph

# ─── 7. Companion skills & plugins (Claude Code only) ─────────────────────
# Installs the skills/plugins this workflow leans on:
#   - claude-mem   (cross-session memory; backstop for /reflect lesson matching)
#   - debug-agent  (bundled skill; evidence-based runtime debugging)
#   - supabase     (official plugin; only when a supabase/ dir is detected)
# Claude-Code-specific (uses the `claude` CLI). Skipped for other targets.
# Skip entirely with --no-skills.
setup_skills() {
  [[ "$NO_SKILLS" -eq 1 ]] && return
  [[ "$TARGET" != "claude" ]] && return

  hr
  say "${C_BOLD}Companion-скиллы и плагины (Claude Code):${C_RESET}"

  if ! command -v claude >/dev/null 2>&1; then
    say "${C_YELLOW}⚠ CLI 'claude' не найден — пропускаю плагины. Установи вручную (см. README → Prerequisites).${C_RESET}"
  else
    # claude-mem (add marketplace if missing, then install)
    if claude plugin list 2>/dev/null | grep -qi "claude-mem"; then
      say "${C_GREEN}✓${C_RESET} claude-mem уже установлен"
    else
      do_or_dry "claude plugin marketplace add thedotmack/claude-mem >/dev/null 2>&1 || true"
      do_or_dry "claude plugin install claude-mem@thedotmack >/dev/null 2>&1 || true"
      say "${C_GREEN}✓${C_RESET} claude-mem (память между сессиями)"
    fi

    # supabase — only if this project actually uses Supabase
    if [[ -d "$PROJECT_DIR/supabase" ]]; then
      if claude plugin list 2>/dev/null | grep -qi "supabase"; then
        say "${C_GREEN}✓${C_RESET} supabase уже установлен"
      else
        do_or_dry "claude plugin install supabase@claude-plugins-official >/dev/null 2>&1 || true"
        say "${C_GREEN}✓${C_RESET} supabase (обнаружена папка supabase/)"
      fi
    fi
  fi

  # debug-agent skill (bundled — copied regardless of `claude` CLI)
  if [[ -f "$TEMPLATE_DIR/skills/debug-agent/SKILL.md" ]]; then
    if [[ -e "$HOME/.claude/skills/debug-agent" ]]; then
      say "${C_GREEN}✓${C_RESET} debug-agent скилл уже есть — пропускаю"
    else
      do_or_dry "mkdir -p '$HOME/.claude/skills/debug-agent'"
      do_or_dry "cp '$TEMPLATE_DIR/skills/debug-agent/SKILL.md' '$HOME/.claude/skills/debug-agent/SKILL.md'"
      say "${C_GREEN}✓${C_RESET} debug-agent скилл → ~/.claude/skills/"
    fi
  fi
}
setup_skills

# ─── 8. Status line (Claude Code only, opt-in) ───────────────────────────
# Installs ~/.claude/statusline.sh + patches ~/.claude/settings.json to enable it.
# Opt-in: prompts user (default N) unless --statusline or --no-statusline given.
# Idempotent:
#   - if ~/.claude/statusline.sh already exists → skip with warning
#   - if settings.json already has statusLine key → skip with warning
setup_statusline() {
  [[ "$TARGET" != "claude" ]] && return
  [[ "$STATUSLINE" == "no" ]] && return

  # Interactive prompt if neither flag was given
  if [[ -z "$STATUSLINE" ]]; then
    hr
    if [[ "$LANG_CHOICE" == "ru" ]]; then
      say "${C_BOLD}Статус-панель Claude Code${C_RESET}"
      say "Кастомная многострочная панель: модель, директория, git-статус, контекст,"
      say "токены, стоимость сессии, накопленные траты, лимиты Anthropic."
      say "Подробнее: см. README → раздел «Статус-панель»."
      read -rp "→ Поставить? [y/N]: " ans
    else
      say "${C_BOLD}Claude Code status line${C_RESET}"
      say "Custom multi-row panel: model, cwd, git status, context, tokens,"
      say "session cost, cumulative spend, Anthropic rate limits."
      say "Details: README → Status line section."
      read -rp "→ Install? [y/N]: " ans
    fi
    case "$ans" in
      y|Y|yes|YES) STATUSLINE="yes" ;;
      *)           STATUSLINE="no";  return ;;
    esac
  fi

  hr
  say "${C_BOLD}Статус-панель Claude Code:${C_RESET}"

  # Hard prereq: jq (script needs it at runtime; we also need it here for settings patch)
  if ! command -v jq >/dev/null 2>&1; then
    say "${C_YELLOW}⚠ jq не найден — статус-панель требует jq в runtime.${C_RESET}"
    say "  Поставь: ${C_BOLD}brew install jq${C_RESET} / ${C_BOLD}apt install jq${C_RESET} / ${C_BOLD}winget install jqlang.jq${C_RESET}"
    say "  И запусти установщик ещё раз с ${C_BOLD}--statusline${C_RESET}."
    return
  fi

  # Source script
  local src="$TEMPLATE_DIR/statusline/statusline.sh"
  local dst="$HOME/.claude/statusline.sh"
  if [[ ! -f "$src" ]]; then
    say "${C_YELLOW}⚠ template/statusline/statusline.sh не найден — пропускаю${C_RESET}"
    return
  fi

  if [[ -f "$dst" ]]; then
    say "${C_YELLOW}⚠ $dst уже существует — не перезаписываю${C_RESET}"
    say "  Удали вручную и перезапусти, если нужно обновить."
  else
    do_or_dry "mkdir -p '$HOME/.claude'"
    do_or_dry "cp '$src' '$dst'"
    do_or_dry "chmod +x '$dst'"
    say "${C_GREEN}✓${C_RESET} $dst"
  fi

  # Patch ~/.claude/settings.json
  local settings="$HOME/.claude/settings.json"
  if [[ ! -f "$settings" ]]; then
    # Create from scratch
    if [[ $DRY_RUN -eq 1 ]]; then
      say "${C_DIM}[dry-run] создать $settings со statusLine блоком${C_RESET}"
    else
      mkdir -p "$HOME/.claude"
      cat > "$settings" <<'EOF'
{
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/statusline.sh"
  }
}
EOF
      say "${C_GREEN}✓${C_RESET} $settings создан со statusLine блоком"
    fi
  elif jq -e '.statusLine' "$settings" >/dev/null 2>&1; then
    say "${C_YELLOW}⚠ $settings уже содержит statusLine блок — пропускаю${C_RESET}"
    say "  Если хочешь нашу панель — удали блок и перезапусти с --statusline."
  else
    # Merge in statusLine (atomic via tmp file)
    if [[ $DRY_RUN -eq 1 ]]; then
      say "${C_DIM}[dry-run] вписать statusLine в $settings через jq${C_RESET}"
    else
      local tmp="${settings}.tmp.$$"
      if jq '. + {statusLine: {type: "command", command: "bash ~/.claude/statusline.sh"}}' \
           "$settings" > "$tmp" 2>/dev/null && [[ -s "$tmp" ]]; then
        mv "$tmp" "$settings"
        say "${C_GREEN}✓${C_RESET} $settings += statusLine блок"
      else
        rm -f "$tmp"
        say "${C_YELLOW}⚠ не удалось обновить $settings (битый JSON?) — впиши блок вручную${C_RESET}"
      fi
    fi
  fi

  say "${C_DIM}  Перезапусти Claude Code, чтобы панель появилась.${C_RESET}"
}
setup_statusline

hr
say "${C_GREEN}${C_BOLD}✓ MemoryBank+ установлен${C_RESET}"
hr

if [[ "$LANG_CHOICE" == "ru" ]]; then
  say "Следующий шаг:"
  if [[ "$HAS_CODE" == "1" ]]; then
    say ""
    say "  В этом проекте уже есть код."
    say "  Открой Claude Code / Cursor / Codex и запусти:"
    say ""
    say "    ${C_BOLD}/mb-bootstrap${C_RESET}"
    say ""
    say "  Агент прочитает проект и заполнит memory-bank/ контекстом."
  else
    say ""
    say "  Проект пустой или почти пустой."
    say "  Открой Claude Code / Cursor / Codex и запусти:"
    say ""
    say "    ${C_BOLD}/van <описание твоей первой задачи>${C_RESET}"
  fi
  say ""
  say "  Документация: $PROJECT_DIR/memory-bank/README.md"
else
  say "Next step:"
  if [[ "$HAS_CODE" == "1" ]]; then
    say ""
    say "  This project already has code."
    say "  Open Claude Code / Cursor / Codex and run:"
    say ""
    say "    ${C_BOLD}/mb-bootstrap${C_RESET}"
    say ""
    say "  The agent will read the project and fill memory-bank/ with context."
  else
    say ""
    say "  Project looks empty."
    say "  Open Claude Code / Cursor / Codex and run:"
    say ""
    say "    ${C_BOLD}/van <description of your first task>${C_RESET}"
  fi
  say ""
  say "  Docs: $PROJECT_DIR/memory-bank/README.md"
fi
hr
