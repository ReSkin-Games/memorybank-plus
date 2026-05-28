# Memory Bank — Инициализация проекта

Инициализируй систему Memory Bank в текущем проекте. $ARGUMENTS

> **Замечание.** Обычно эту команду уже выполнил `install.sh`. Запускай её только если `memory-bank/` отсутствует или в проекте нет ни одной команды Memory Bank.

## Что нужно сделать

1. **Создай директорию `memory-bank/`** в корне проекта со структурой:

```
memory-bank/
├── README.md              ← объяснение системы (читается каждой сессией)
├── tasks.md               ← активные задачи
├── activeContext.md       ← текущий фокус
├── progress.md            ← история реализаций
├── projectbrief.md        ← описание проекта (ЗАПОЛНИТЬ ПЕРВЫМ)
├── productContext.md      ← продуктовый контекст
├── techContext.md         ← технологический стек
├── archive/               ← архивы завершённых задач
├── reflection/            ← рефлексии (+ lessons-registry.md — реестр уроков)
├── creative/              ← дизайн-решения
├── plans/                 ← большие планы (+ WHEN_TO_USE.md)
├── backlog/               ← отложенная работа (+ WHEN_TO_USE.md)
├── audit-sql/             ← SQL-чеки перед миграциями (+ WHEN_TO_USE.md)
├── docs/
│   ├── component-map.md   ← маршрутизатор «файл → назначение»
│   └── codex-*.md         ← адаптеры для Codex
├── system-patterns/
│   └── _index.md
└── style-guide/
    └── _index.md
```

2. **Заполни корневые файлы шаблонами** (заголовки + TODO-маркеры).
   - Корневые файлы уровня обзора (`projectbrief.md`, `productContext.md`, `techContext.md`) организованы **по доменам**, не хронологически.
   - Шаблоны уже задают каркас разделов — не плоди новые «Недавние изменения» / «История».
   - Дальше файлы наполняет `/mb-bootstrap` (по коду) или `/reflect` (при значимых изменениях — significance gate).

3. **Проанализируй проект кратко** (если есть код):
   - `package.json` / `Cargo.toml` / `pyproject.toml` / `go.mod` → базовые факты в `techContext.md`
   - README проекта → подсказки для `projectbrief.md` (но не выдумывай — пометь TODO)

4. **Спроси про `.gitignore`** — пользователь хочет трекать `memory-bank/` в git? (Рекомендация: ДА.)

5. **Подскажи следующий шаг:**
```
Memory Bank инициализирован!

Структура: memory-bank/

Следующий шаг:
- Существующий проект с кодом → /mb-bootstrap
- Чистый проект                → /van <описание первой задачи>

Workflow: /van → /plan → /creative → /build → /reflect → /archive
```
