# BUILD — Implementation

You're in the BUILD phase — step-by-step implementation per Memory Bank plan.

Additional context: $ARGUMENTS

## Always start with reminder

```
CURRENT PHASE: BUILD (Implementation — after PLAN/CREATIVE)
PREVIOUS CONTEXT: [brief from tasks.md]
```

## Prerequisites

- `memory-bank/tasks.md` — task with completed VAN (and PLAN for Level 2+).
- For Level 3-4: check `memory-bank/creative/creative-NNNN-*.md` (if creative phases existed).
- If prerequisites not met — suggest the needed command.
- **Read the lessons registry** `memory-bank/reflection/lessons-registry.md` (if exists and not read during `/van`). It's the project's typical-pitfalls and anti-patterns list — high chance you're about to step into one of them right now. Better to see them upfront than catch via round N+1.

## Steps

### 0. Iteration detect (round)

Before implementing, check whether this is a **new task or round N+1**:

1. Read task block in `memory-bank/tasks.md`. If BEGIN comment has `Iteration: N` — it's round N+1.
2. If user reports a **recurrence/return of a bug** you've already fixed — it's an iteration.
3. **Ask the user one line:**
   ```
   ❓ Is this a new iteration of task #NNNN (round N+1), or a new task?
   ```

**If round N+1:**
- Increment `Iteration:` in BEGIN comment (or set `Iteration: 2`).
- Add a line to `Round-history:`.
- In `progress.md`, the final line for this task will be `BUILD round N+1 complete`.

Extended BEGIN block template (for round > 1):

```markdown
<!-- TASK #NNNN BEGIN
     Owner: <agent-id>
     Started: YYYY-MM-DDTHH:MMZ
     Status: build
     Iteration: 2
     Round-history:
       - R1 YYYY-MM-DD: Approach X → didn't work, reason Y
       - R2 YYYY-MM-DD: Approach Z (current)
-->
```

### 1. Build implementation checklist

Use TodoWrite (or equivalent) to track progress based on plan from `memory-bank/tasks.md`.

### 2. Implement per plan

**Level 1 (quick bugfix):**
- Find and study problematic code
- Implement fix
- Verify nothing broke

**Level 2 (simple improvement):**
- Follow plan steps
- Implement sequentially
- Verify each step

**Level 3-4 (feature/system):**
- Read creative decisions from `memory-bank/creative/`.
- Implement by plan phases.
- For each phase:
  - Implement changes
  - Verify success criteria
  - Run tests (if any)
  - Mark phase complete
  - **Don't move to next phase** until current is done

### 3. Testing

- Run project tests (if any).
- Verify everything works.
- Tests fail — fix and rerun.

### 4. Update Memory Bank

In `memory-bank/tasks.md`, mark steps as done **inside your block**:

```markdown
### Implementation plan
#### Status: BUILD complete

#### Steps:
1. [x] Step 1: [description] — DONE
2. [x] Step 2: [description] — DONE

### Result
- Changed files: [list]
- Tests: [passed / N/A]
```

Update `Status:` in BEGIN comment to `build` (or `reflect` if you continue).

Update `memory-bank/progress.md` (point-edit, don't rewrite the file):

```markdown
## [Date] — [Task name]
- Level: [N]
- Status: implementation complete  ← if round 1
  *(or: "BUILD round N+1 complete" — if iteration)*
- Changes: [brief description]
```

For round N>1: entry in `progress.md` — **separate line** under previous round, not editing the existing.

Update `memory-bank/activeContext.md`:
```markdown
## Recent changes
- BUILD: implementation complete

## Next steps
- /reflect
```

### 5. Output summary

```
PHASE: BUILD — COMPLETE
- Files changed: [N]
- Tests: [result]
- NEXT STEP: /reflect
```
