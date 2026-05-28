# PLAN — Detailed implementation planning

You're in the PLAN phase — creating a detailed implementation plan.

Additional context: $ARGUMENTS

## Always start with reminder

Read `memory-bank/tasks.md`:
```
CURRENT PHASE: PLAN (Planning — after VAN)
PREVIOUS CONTEXT: [brief from tasks.md]
```

## Prerequisites

- A task with completed VAN must exist in `memory-bank/tasks.md`.
- If VAN not complete — suggest `/van`.
- Read `memory-bank/projectbrief.md`, `memory-bank/activeContext.md`.

## Steps

### 1. Study context

- From the task block in `tasks.md`, take the domain(s) identified in `/van` step 1b. Point-read:
  - the matching sections in `productContext.md` — user scenarios and product boundary in this domain (what already exists, what user expects);
  - the matching sections in `techContext.md` — technical decisions in this domain (stack, patterns, anti-patterns).
  - Don't read these files whole — they're organized by domain.
- Read project files relevant to the task (via `docs/component-map.md` first).
- Find relevant code via `Grep` — only after the map.
- Understand current architecture via `system-patterns/_index.md`.
- **If the task spans multiple domains** — flag cross-domain dependencies explicitly in the plan (typical source of hidden risks and regressions).

### 2. Create implementation plan

**Level 2 (simple improvement):**
- List of files to change
- Step sequence
- Success criteria

**Level 3 (new feature):**
- Components to create/change
- Dependencies between components
- Potential complications
- Success criteria for each component
- Mark components needing design decisions (creative phase)

**Level 4 (system change):**
- Implementation phases
- Architectural decisions
- Migration plan (if needed)
- Dependencies and order
- Success criteria per phase
- Mark all components for creative phase

### 3. Identify creative phases

Mark components needing design decisions:
- Architecture choice
- UI/UX design
- Algorithms
- API design

### 4. Update Memory Bank

Write the plan **inside your task block** in `memory-bank/tasks.md`:

```markdown
### Implementation plan
#### Status: PLAN complete

#### Steps:
1. [ ] Step 1: [description]
   - Files: [list]
   - Success criterion: [what to verify]
2. [ ] Step 2: ...

#### Creative phases (if any):
- [ ] [Component] — [type: architecture/UI/algorithm]

#### Risks and dependencies:
- [description]
```

Update `Status:` in your BEGIN comment to `plan` or `creative` (if creative phases) / `build` (if not).

Update `memory-bank/activeContext.md`:
```markdown
## Recent changes
- PLAN: implementation plan created

## Next steps
- [If creative phases: /creative | else: /build]
```

### 5. Output summary

```
PHASE: PLAN — COMPLETE
- Plan saved to memory-bank/tasks.md
- Steps: [N]
- Creative phases: [yes/no]
- NEXT STEP: [/creative or /build]
```
