# ARCHIVE — Archiving a task

You're in the ARCHIVE phase — finalize and archive a completed task.

Additional context: $ARGUMENTS

## Always start with reminder

```
CURRENT PHASE: ARCHIVE (Archiving — after REFLECT)
PREVIOUS CONTEXT: [brief from tasks.md]
```

## Prerequisites

- `memory-bank/tasks.md` — REFLECT must be complete.
- Check `memory-bank/reflection/reflection-NNNN-*.md` exists.
- If REFLECT not complete — suggest `/reflect`.

## ⚠️ ARCHIVED markers exception (TTL)

One-line markers `<!-- TASK #NNNN ARCHIVED YYYY-MM-DD: ... -->` are **pointers**, not tasks. They may be **deleted** in step 3a (below) when older than 7 days. Markers **without** date (legacy format) and markers younger than 7 days — **DO NOT delete**.

## Steps

### 1. Gather info

Read:
- `memory-bank/tasks.md` — full task details
- Latest reflection file — `memory-bank/reflection/reflection-NNNN-*.md`
- `memory-bank/progress.md` — implementation status
- `memory-bank/creative/creative-NNNN-*.md` — creative decisions (if any)

### 2. Create archive document

Create `memory-bank/archive/archive-NNNN-[task_name].md`:

```markdown
# Task archive: [Name]

## Metadata
- ID: NNNN
- Start date: [date]
- End date: [date]
- Complexity: [N]
- Iterations (rounds): [number; if 1 — collapse "Iterations" to one line]

## Summary
[Brief description and result]

## Requirements
[What needed to be done]

## Iterations
> If one iteration — one line: "1 round, no returns".
> More — details: approach, why it didn't work, what signal would have pointed earlier.

- **R1 (YYYY-MM-DD):** Approach A → result / reason for return
- **R2 (YYYY-MM-DD):** Approach B → result
- **R3 (YYYY-MM-DD):** Final solution

## Implementation
[How it was done — key decisions of the final iteration]

## Changed files
- [list]

## Testing
[How verified]

## Lessons
[Key takeaways from reflection]

## Links
- Reflection: memory-bank/reflection/reflection-NNNN-[name].md
- Creative: memory-bank/creative/creative-NNNN-[name].md (if any)
```

### 3. Clean up tasks.md entry

**First check how many active tasks are in the file:**

- **Only your task** — replace its block with:
  ```markdown
  # Active tasks

  <!-- TASK #NNNN ARCHIVED YYYY-MM-DD: archive/archive-NNNN-[name].md -->

  ---

  *Ready for a new task.*
  ```

- **Multiple tasks** — delete **only your** block and leave a dated archive marker:
  ```markdown
  <!-- TASK #NNNN ARCHIVED YYYY-MM-DD: archive/archive-NNNN-[name].md -->
  ```
  Don't rewrite file header, don't touch other blocks, don't reorder. **Date `YYYY-MM-DD` is mandatory** — TTL cleanup depends on it.

### 3a. TTL cleanup of stale ARCHIVED markers (TTL = 7 days)

After writing your fresh marker — run auto-cleanup in `tasks.md`:

1. Find all `<!-- TASK #... ARCHIVED YYYY-MM-DD: ... -->` lines.
2. For each, compare date with today. Older than 7 days — delete that line (only it).
3. **Don't touch:**
   - Your just-written marker (today's).
   - Markers younger than 7 days.
   - Markers **without** date (legacy format).
   - Active `<!-- TASK #... BEGIN ... END -->` blocks.
4. If you deleted at least one — mention in the final summary.

### 4. Update Memory Bank

Update `memory-bank/progress.md` — add entry (point-edit, don't rewrite):

```markdown
## [Date] — [Task name] [ARCHIVED]
- Level: [N]
- Archive: archive/archive-NNNN-[name].md
- Reflection: reflection/reflection-NNNN-[name].md
```

Update `memory-bank/activeContext.md`:

- **If your task is the only active one**:
  ```markdown
  # Active context

  ## Current focus
  *No active task. Ready to work.*

  ## Recent changes
  - Task "[name]" archived (archive-NNNN)

  ## Next steps
  - Start new task with `/van`
  ```

- **If other active tasks exist** — point-edit, don't rewrite the file.

### 4a. Refresh the codegraph snapshot (if installed and code changed)

If the project has `scripts/codegraph-snapshot.mjs` AND this task touched code files (`src/` etc — added/removed/renamed symbols or imports) — **before committing** run `npm run codegraph:snapshot` and stage `memory-bank/codegraph/`. That way the fresh graph ships in the same commit as the code. Docs-only tasks (changes only in `memory-bank/`) — skip. Details: `memory-bank/codegraph/README.md`.

### 5. Git commit (ask user)

```
Want to create a git commit with this task's changes?
```

If yes — create a commit with descriptive message.

### 6. Output summary

```
PHASE: ARCHIVE — COMPLETE
- Archive: memory-bank/archive/archive-NNNN-[name].md
- tasks.md cleaned
- TTL cleanup: removed [M] stale ARCHIVED markers (if M=0 — skip)
- Tasks completed in total: [N]
- NEXT STEP: /van (for new task)
```

> Extracting recurring lessons is no longer a separate command and needs no reminder here. It happens incrementally in `/reflect` (step 3a "Reconcile lessons with the registry"): each task lesson is reconciled against `memory-bank/reflection/lessons-registry.md`, and at `×2+` + global applicability it's proposed for promotion to always-loaded memory.
