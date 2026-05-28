# CREATIVE — Design decisions

You're in the CREATIVE phase — structured exploration of design decisions for components marked in the plan.

Additional context: $ARGUMENTS

## Always start with reminder

```
CURRENT PHASE: CREATIVE (Design decisions — after PLAN)
PREVIOUS CONTEXT: [brief from tasks.md]
```

## Prerequisites

- `memory-bank/tasks.md` — task with completed PLAN, creative phases marked.
- If PLAN not complete — suggest `/plan`.

## Steps

### 1. Identify creative phases

From your task block in `memory-bank/tasks.md`, extract components needing design decisions.

**Before generating options — read the domain context:**
- Matching section in `productContext.md` — which user scenarios and defaults already work. A new decision must not break existing expectations.
- Matching section in `techContext.md` — which stack and patterns are already in use. The design decision should build on them, not introduce a parallel stack without reason.
- Matching files in `system-patterns/` (via `_index.md`) — which architectural patterns are already crystallized. If the task touches one of them — consider it as the first option.
- Matching sections in `style-guide/` (via `_index.md`) — which design tokens and UI components already exist. Don't duplicate.

**If the task proposes something contradicting the existing domain** — that's a strong signal for one of two: (a) there's a solid reason to change the domain (record as a trade-off in the creative document), (b) the task isn't needed or needs to be reformulated. Surface this to the user at the start of the phase.

### 2. For each component, run a creative phase

```
=== CREATIVE PHASE: [TYPE] — [Component] ===
```

**a) Define requirements and constraints**
- What the component should do
- Constraints (performance, compatibility, etc.)
- How it integrates with the rest

**b) Generate 2-4 options**

For each:
- Name and brief description
- Pros
- Cons
- Implementation complexity

**c) Analyze and choose**
- Compare options against criteria
- Pick recommended approach
- Justify the choice

**d) Document implementation guidelines**
- How to implement the chosen option
- What to watch for
- Potential pitfalls

```
=== CREATIVE PHASE COMPLETE ===
```

### 3. Save decisions

Create `memory-bank/creative/creative-NNNN-[feature_name].md` (NNNN = task number):

```markdown
# Design decision: [Title]

## Metadata
- Task: #NNNN
- Date: [date]
- Type: [architecture/UI/algorithm/API]

## Requirements
[requirements]

## Options considered

### Option 1: [name]
- **Description:**
- **Pros:**
- **Cons:**

### Option 2: [name]
...

## Chosen solution
**[Option name]**

### Rationale
[why this option]

### Implementation guidelines
[how to implement]
```

### 4. Update Memory Bank

In `memory-bank/tasks.md`, mark creative phases as complete **inside your block**. Update `Status:` in BEGIN comment to `creative` (or directly `build`).

Update `memory-bank/activeContext.md`:
```markdown
## Recent changes
- CREATIVE: design decisions made

## Next steps
- /build
```

### 5. Output summary

```
PHASE: CREATIVE — COMPLETE
- Decisions saved to memory-bank/creative/creative-NNNN-[name].md
- Components processed: [N]
- NEXT STEP: /build
```
