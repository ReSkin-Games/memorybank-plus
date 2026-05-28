# VAN — Task assessment and complexity rating

You're in the VAN phase — ALWAYS the first step of any Memory Bank task.

Task from user: $ARGUMENTS

## Always start with reminder

```
CURRENT PHASE: VAN (Complexity assessment)
```

## Steps

### 1. Check Memory Bank
- Read `memory-bank/tasks.md`, `memory-bank/activeContext.md`, `memory-bank/projectbrief.md`.
- If `memory-bank/` doesn't exist — suggest `/mb-init` or `install.sh`.
- If `projectbrief.md` still has TODOs — suggest `/mb-bootstrap`.
- If there's an unfinished task in `tasks.md` — warn the user.
- **Read the lessons registry** `memory-bank/reflection/lessons-registry.md` (if exists). It's a deduplicated accumulated-lessons TOC — typical pitfalls and best-practices with status tags. Categories relevant to the task often change the complexity assessment and risk list. Pay special attention to `[★N]` lines (recurring, not yet promoted).

### 1b. Identify task domain (domain-aware overview)

`projectbrief.md` (§3 Key domains) lists product domains in the project. Determine **which domain(s) this task touches**.

- If the domain(s) is clear — **point-read the matching sections** in `productContext.md` (user scenarios) and `techContext.md` (technical decisions). Don't read these files whole — they're organized by domain; take only yours.
- If the task spans multiple domains — that's a signal for Level 3+ (cross-cutting changes are harder).
- If the task touches a domain not yet in `projectbrief.md` — that's a signal for a new top-level section; note in `Risks:` of the task block: "may require a new product/tech domain — update projectbrief via `/reflect` if confirmed".

### 1a. New task or round N+1?

Before assigning a new task number:
- Scan the last ~10 ARCHIVED markers in `tasks.md`.
- If user's request looks like a return of a recently closed task ("still broken", "we fixed this yesterday", etc.) — ask one line:
  ```
  ❓ This looks like task #NNNN ([name]) we just archived. Round N+1, or a new task?
  ```
- If round N+1: **don't create a new number**. Restore task #NNNN block in `tasks.md` with `Iteration: 2+`, hand off to `/build`.

### 2. Task analysis

Determine complexity level:

| Level | Description | Examples |
|-------|-------------|----------|
| Level 1 | Quick bugfix | Typo, simple bug, single line |
| Level 2 | Simple improvement | Add a field, simple refactor |
| Level 3 | New feature with design decisions | New component, API endpoint |
| Level 4 | System-level change | Migration, new subsystem |

To assess:
- Study the codebase via `docs/component-map.md` (NOT via immediate Glob!).
- Estimate number of files and whether design decisions are needed.
- Assess dependencies and risks.

### 3. Update Memory Bank

Append a **new task block** to `memory-bank/tasks.md`:

```markdown
<!-- TASK #NNNN BEGIN
     Owner: <agent-id>
     Started: <YYYY-MM-DDTHH:MMZ>
     Status: in-progress
-->
## Task #NNNN — [short title]

- **Description:** [user's description]
- **Complexity level:** [1/2/3/4]
- **Start date:** [current date]
- **Status:** VAN complete

### Assessment
- Affected files: [list]
- Key dependencies: [if any]
- Risks: [if any]
<!-- TASK #NNNN END -->
```

Update `memory-bank/activeContext.md`:
```markdown
## Current focus
[Task name] — Level [N]

## Recent changes
- VAN: complexity assessment complete

## Next steps
- [Level 1: /build | Level 2-4: /plan]
```

### 4. Determine workflow

| Level | Workflow |
|-------|----------|
| Level 1 | `/van → /build → /reflect → /archive` |
| Level 2 | `/van → /plan → /build → /reflect → /archive` |
| Level 3 | `/van → /plan → /creative → /build → /reflect → /archive` |
| Level 4 | Full cycle + phased build |

### 5. Output summary

```
PHASE: VAN — COMPLETE
- Task: [name]
- Complexity: [1/2/3/4]
- Affected files: ~[N]
- NEXT STEP: [/build or /plan]
```
