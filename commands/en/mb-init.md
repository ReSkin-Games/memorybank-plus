# Memory Bank — Initialize project

Initialize the Memory Bank system in the current project. $ARGUMENTS

> **Note.** Usually `install.sh` already did this. Run this command only if `memory-bank/` is missing.

## What to do

1. **Create `memory-bank/` in the project root** with this structure:

```
memory-bank/
├── README.md              ← system explanation (read each session)
├── tasks.md               ← active tasks
├── activeContext.md       ← current focus
├── progress.md            ← implementation history
├── projectbrief.md        ← project description (FILL FIRST)
├── productContext.md      ← product context
├── techContext.md         ← tech stack
├── archive/               ← completed task archives
├── reflection/            ← reflections (+ lessons-registry.md — lessons registry)
├── creative/              ← design decisions
├── plans/                 ← big plans (+ WHEN_TO_USE.md)
├── backlog/               ← deferred work (+ WHEN_TO_USE.md)
├── audit-sql/             ← SQL checks before migrations (+ WHEN_TO_USE.md)
├── docs/
│   ├── component-map.md   ← "file → purpose" router
│   └── codex-*.md         ← Codex adapters
├── system-patterns/
│   └── _index.md
└── style-guide/
    └── _index.md
```

2. **Fill root files with templates** (headings + TODO markers).
   - Overview-level root files (`projectbrief.md`, `productContext.md`, `techContext.md`) are organized **by domain**, not chronologically.
   - The templates already provide a section skeleton — don't add new "Recent changes" / "History" sections.
   - These files grow further via `/mb-bootstrap` (from code) or `/reflect` (on significant changes — significance gate).

3. **Briefly analyze the project** (if code exists):
   - `package.json` / `Cargo.toml` / `pyproject.toml` / `go.mod` → basic facts to `techContext.md`
   - Project README → hints for `projectbrief.md` (don't invent — mark TODO)

4. **Ask about `.gitignore`** — does the user want to track `memory-bank/` in git? (Recommendation: YES.)

5. **Suggest next step:**

```
Memory Bank initialized!

Structure: memory-bank/

Next step:
- Existing project with code → /mb-bootstrap
- Empty project              → /van <first task description>

Workflow: /van → /plan → /creative → /build → /reflect → /archive
```
