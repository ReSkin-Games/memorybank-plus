# REFLECT — Review and reflection

You're in the REFLECT phase — structured review of the completed implementation.

Additional context: $ARGUMENTS

## Always start with reminder

```
CURRENT PHASE: REFLECT (Review — after BUILD)
PREVIOUS CONTEXT: [brief from tasks.md]
```

## Prerequisites

- `memory-bank/tasks.md` — BUILD must be complete.
- If BUILD not complete — suggest `/build`.
- Read `memory-bank/progress.md`.
- **Read the lessons registry** `memory-bank/reflection/lessons-registry.md` (if exists). This is to:
  - avoid duplicating already-recorded lessons (referencing a `[✓ ...]` line is enough);
  - check if you caught a known project pitfall;
  - at step 3a you'll append this task's lessons to the registry — keep it handy.

## Steps

### 1. Review implementation
- Compare implementation to the original plan in `memory-bank/tasks.md`.
- For Level 3-4: compare to creative decisions.
- Review changed files (`git diff` if applicable).
- Assess code quality.

### 2. Document reflection

**Level 1 (quick review):** what was fixed, how, any side effects.

**Level 2 (standard review):** what went well, difficulties, lessons.

**Level 3-4 (full review):** plan vs implementation comparison, what went well, difficulties and their resolutions, lessons, process improvements, technical improvements, recommendations.

**Conditional "Why iterations were needed" section (if round > 1):**

If `Iteration: ≥ 2` (or `progress.md` has multiple `BUILD round N` entries) — must add:

```markdown
## Why iterations were needed

- **R1 → R2:** What we tried in R1, what signal showed failure, what changed in R2.
- **R2 → R3 (if any):** Same.
- **What signal could have pointed to the right path immediately?** ← most valuable.
- **What to add to /van or /build checklist to save a round next time?**
```

This is the most valuable part of reflection for round-tasks.

### 3. Create reflection document

Determine number (count files in `memory-bank/reflection/reflection-*.md`).

Create `memory-bank/reflection/reflection-NNNN-[task_name].md`:

```markdown
# Reflection: [Task name]

## Metadata
- Task: #NNNN
- Date: [date]
- Complexity level: [N]

## Summary
[What was done]

## What went well
- [point]

## Difficulties
- [point]

## Lessons
- [point]

## Process improvements
- [point]
```

### 3a. Reconcile lessons with the registry and promote matured ones (lessons-registry)

Detection and promotion of recurring lessons happen here, incrementally — WITHOUT re-reading reflections. You work with a single file: `memory-bank/reflection/lessons-registry.md`.

**For each lesson in this task's `## Lessons` section:**

1. **Form a signature** — one line: the rule + the why (if it fits). Pick a category (see existing registry headers; add a new one if needed).
2. **Find a match** in the relevant category. If phrasing makes it non-obvious — back it up with a semantic search over past observations (if the project has a memory layer like claude-mem). This catches old occurrences across a long gap too.
   - **Match found** → append `#current-task`, bump the counter (`[×1]`→`[×2]`, `[★2]`→`[★3]`). Point Edit, don't rewrite the file.
   - **No match** → add a new `[×1]` line in the right category.
   - **Already `[✓ ...]`** (promoted to always-loaded memory) → append `#task` for history; don't duplicate the rule body.
3. **Strict promotion bar.** A lesson goes into the project's always-loaded memory (auto-memory / rules in `CLAUDE.md`|`AGENTS.md`) ONLY if BOTH:
   - the counter is `×2+` (it recurred — not a fluke), **AND**
   - it's globally applicable as a **behavior rule** (not a single-task fact, not a narrow trick).
   If both — mark the line `[★N]` and **propose to the user** to promote it. Don't promote silently if global applicability is unclear.
   - `×2+` but narrow/contextual → leave it as `[★N]` in the registry, DON'T pull it into always-loaded memory. **The registry is the workhorse; keep always-loaded memory lean.**
4. **Occasionally — cleanup (not every time).** Merge drifted duplicates; collapse a promoted lesson with a full body into a `[✓ ...]` pointer; generalize a sprawl of `×1` on the same theme. This is maintenance, not detection.

**Don't:** re-read old reflections to reconcile (that's what the registry is for); promote single `×1` lessons; duplicate into always-loaded memory what's already there (`[✓ ...]`).

### 4. Update project documentation (via significance gate)

Documentation splits into **overview level** (`projectbrief.md`, `productContext.md`, `techContext.md`) and **detail level** (`docs/component-map.md`, `system-patterns/`, `style-guide/`, `reflection/`, `archive/`).

**Default rule for overview-level files:** DON'T touch them. They describe the _current steady state of product/stack_, not a change log. The log lives in `archive/` + `reflection/` + `progress.md`. If every task appends a line to `projectbrief.md`, the file becomes useless chronological junk within months.

Overview-level files **must** be updated only if at least one trigger below applies. If none — skip this step entirely.

#### Significance gate

**`projectbrief.md`** — update if the task:
- Added/removed a section/page/route (new top-level domain, new page).
- Changed the technology stack (new key library/framework, removal of one, major version bump).
- Changed the count of enumerable product entities (new view mode, new entity type, new top-level section).

**`productContext.md`** — update if the task:
- Added, removed, or substantially changed a user-visible scenario in the UI (new feature, new flow, new option, new modal/mode, new way to create an entity).
- Changed default behavior (enabled by default → disabled, or vice versa).
- Changed permission/access boundaries visible to the user (new permission key, new feature gating).
- Added a new product principle / UX lesson applicable across the UI.

**`techContext.md`** — update if the task:
- Added/removed a dependency, or bumped a major version.
- Introduced a new architectural pattern in state management / realtime / RLS / Edge Functions / Storage / cron.
- Introduced a new infrastructure unit: storage bucket, edge function, cron job, env var, new data domain in DB.
- Changed deploy/hosting/infra setup.

**DO NOT update overview-level files for:**
- CSS fixes, alignment, padding/margin changes.
- Adding/changing i18n keys.
- Refactor of a single hook/component without introducing new patterns.
- Button rearrangement, regression bug fixes.
- Point DB migrations (new column on existing table, new index, RLS tweak) that don't introduce a new pattern.
- Iteration N+1 of an already-described feature.

For those, the info goes into `reflection-NNNN-*.md` and `archive-NNNN-*.md` — that's enough.

#### Anti-patterns when writing to overview-level files

- ❌ **Decorations like `(Month YYYY)` / `(session #NNNN)` / `(task #NNNN)` in section headings.** These files are current state, not a log. Dates rot within a month; task IDs mean nothing to a reader a year later.
- ❌ **"Recent changes" / "History" / "What this task added" sections** — that's the `progress.md` / `archive/` level.
- ❌ **Chronological section order.** The files are organized by domain. New decisions slot into the appropriate domain, not appended at the end of the file as the next decade.
- ❌ **Rewriting the file whole** via `Write` — point `Edit` only (see memory-bank-never-overwrite rule).
- ❌ **Duplicating `system-patterns/*.md` content** in `techContext.md`. When a pattern is extracted to its own file, that's the source of truth; `techContext.md` just keeps a one-line pointer.

#### Detail-level files (update on the fact, no gate)

- **`docs/component-map.md`** — did new key files appear? Point-update the relevant section (table "File → Purpose, 5-12 words"). New domain — new section. No new files — skip.
- **`system-patterns/`** — if a pattern crystallized in this task (applied ≥2 times or fixed in reflection): create new file + register in `_index.md`.
- **`style-guide/`** — for new UI components / design tokens.

### 5. Update Memory Bank

In `memory-bank/tasks.md` — update `Status:` in BEGIN comment to `reflect`.

Update `memory-bank/activeContext.md` point-wise:
```markdown
## Recent changes
- REFLECT [task NNNN]: review complete, docs updated

## Next steps
- /archive [for task NNNN]
```

### 6. Output summary

```
PHASE: REFLECT — COMPLETE
- Reflection: memory-bank/reflection/reflection-NNNN-[name].md
- Docs updated: [list]
- NEXT STEP: /archive
```
