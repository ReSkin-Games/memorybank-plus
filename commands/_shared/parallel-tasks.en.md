## ⚠️ Concurrency: never touch other agents' blocks

**Scope.** HTML markers `<!-- TASK #NNNN BEGIN ... END -->` apply to **shared** files in `memory-bank/`: `tasks.md`, `activeContext.md`, `progress.md`, `projectbrief.md`, `productContext.md`, `techContext.md`. Per-task files (`archive/`, `reflection/`, `creative/`) don't need markers — one file = one task.

**Forbidden.** Deleting, rewording, moving, shortening, "fixing" other agents' blocks. Overwriting the whole file for your edit. Merging others' blocks with yours.

**Allowed.** Adding **new** blocks for your task. Changing status/checkboxes/dates only inside your own block, marked with your Owner.

**Block format:**

```markdown
<!-- TASK #NNNN BEGIN
     Owner: <agent-id, e.g. claude-opus-4-7 / cursor-composer / codex>
     Started: <YYYY-MM-DDTHH:MMZ>
     Status: <in-progress | plan | creative | build | reflect | archive | done>
-->
## Task #NNNN — short title
...your content...
<!-- TASK #NNNN END -->
```

On phase change — update `Status:` **inside your own** BEGIN comment.

**Before writing to memory-bank — mandatory check:**
1. Read the target file in full.
2. Find all existing task blocks (headings `## Task #...`, BEGIN markers).
3. If another agent's block is active — don't touch it. Only write your own.
4. When unsure — **ask the user** before making changes.

**On conflict — stop and ask.** Don't guess, don't "clean up" just in case.
