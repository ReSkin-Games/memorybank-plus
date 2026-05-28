# Memory Bank — Bootstrap existing project

Run **once** on a project that already has code, to fill Memory Bank with code-derived context. $ARGUMENTS

## When to run

- After `install.sh` in an existing project.
- When `memory-bank/projectbrief.md`, `productContext.md`, `techContext.md` still contain TODO placeholders.

## ⚠️ Don't

- Don't make things up. If unsure — mark `TODO: clarify with user` and ask at the end.
- Don't fill `archive/`, `reflection/`, `plans/`, `backlog/` — they grow with work.
- Don't write giant walls of text. Goal — **baseline filling**, not exhaustive docs.

## Steps

### 1. Announce phase

```
CURRENT PHASE: BOOTSTRAP (initial project scan)
```

### 2. Collect baseline facts (fast, ~2-5 min reading)

**Root configs (read all that exist):**
- `package.json` / `Cargo.toml` / `pyproject.toml` / `go.mod` / `Gemfile` / `composer.json`
- Project `README.md`
- `tsconfig.json` / `vite.config.*` / `next.config.*` / `webpack.config.*`
- `Dockerfile` / `docker-compose.yml`
- `supabase/config.toml` / `prisma/schema.prisma` / other DB schemas

**Folder structure (one Glob or `ls`):**
- what's in root (`src/`, `app/`, `lib/`, `pages/`, `components/`, `api/`, `tests/`, etc.)
- 1-2 levels deep max

**If README exists** — read it; `projectbrief.md` and `productContext.md` often come straight from there.

### 3. Fill root files (domain structure)

> **Principles for all three overview-level files (`projectbrief.md`, `productContext.md`, `techContext.md`):**
> - Organize **by domain**, not chronologically. The template already provides the skeleton — fill existing sections by fact, don't add new "Recent changes" / "History" sections.
> - No decorations like `(Month YYYY)` / `(#NNNN)` in section headings.
> - If a fact isn't backed by code/README — mark `TODO: ask user`, don't invent.
> - Goal: **basic population**, not exhaustive documentation. The file grows further via `/reflect` (with a significance gate — only meaningful changes go in).

#### `projectbrief.md` (zero document — what / stack / domains / structure)

The template already contains a 9-section skeleton. Fill existing sections, don't add new ones.

- **§1 What is this** — 2-3 lines from README/`package.json` (what product, for whom, what's different). README empty → TODO.
- **§2 Tech stack** — `Frontend` (framework, build tool, CSS, router, state); `Backend` (runtime/DB/queues/API); `Tests` (testing framework, CI). Only what's **actually** used (by `package.json` dependencies + configs, no devDependencies noise).
- **§3 Key domains** — look at `src/pages/*` / `src/features/*` / `src/app/*` / `routes/*`. Each significant domain-folder → one subsection `### 3.N. <domain>` with 2-5 bullets. If no domains are visible (mono-app without subfolders) → TODO + ask.
- **§4 Frontend architecture** — ASCII tree of top-level folders in `src/` (or `app/`).
- **§5 Backend / DB architecture** — if there's `supabase/`, `prisma/`, `api/`, `server/` — short layout. If none — skip the section.
- **§6 Memory-bank structure** — already filled by the template, don't touch.
- **§7 Task workflow** — already filled.
- **§8 Rules and conventions** — mark TODO (rules are project-specific, you'll ask at the end).
- **§9 Where to look next** — already filled.

#### `productContext.md` (user scenarios by domain)

- **In short** — 1-2 sentences from README about the product's purpose.
- **§1, §2, … <domains>** — for each product domain (from `projectbrief.md` §3) — one section with bullets "what the user can do, what they see, what defaults are". If README/`docs/` doesn't describe scenarios — mark TODO inside each section, don't invent.
- **Product principles** — mark TODO if README/`docs/` doesn't state UX principles explicitly. This field usually grows via `/reflect`.

#### `techContext.md` (technical decisions by domain)

- **§1 Frontend stack** — `Base`/`Editors and text`/`Media and files`/`UI utilities`/`Tests` — by fact, from `package.json` dependencies. Top-10-15 significant libs, **not** all. No minor versions needed.
- **§2 Backend stack** — project instance (for SaaS-backends like Supabase/Firebase — record project ref/ID), API/Edge Functions/RPC, Storage buckets (if any), migrations (where they live, how applied), RLS patterns.
- **§3 State management** — what's in Context/Store/Query-cache. From code: which `Context` providers, which stores (zustand/redux/jotai), is there react-query/swr.
- **§4 Realtime / sync** — if present (websocket stack, supabase-realtime, pusher, ably) — fill in; otherwise remove the section.
- **§5 Auth / Permissions** — role model (if visible from migrations/code). Otherwise TODO.
- **§6 AI infrastructure** — if the project has OpenAI/Anthropic/Gemini calls → fill in (models, operations, usage logging). Otherwise remove the section.
- **§7 <Domain-specific stack>** — if there's a dedicated stack for a major domain (editor, canvas, etc.) — separate section; otherwise remove.
- **§8 Mobile-specific** — if there's `useIsMobile`/`matchMedia` logic → fill in; otherwise remove.
- **§9 Deploy and hosting** — `vercel.json` / `netlify.toml` / `Dockerfile` / `.github/workflows/` → 2-3 lines about deployment.
- **§10 Performance principles** — mark TODO (usually grows via `/reflect`).

> **If a template section isn't relevant to the project (e.g., Realtime / AI / Mobile in a project without them)** — remove it entirely, don't leave it empty with TODO.

### 4. Create initial `docs/component-map.md`

Glob the main folders in `src/` (or equivalent). For each big folder (≥5 files) — create a section with a table. **Don't read every file** — file name + first line is enough.

Example:

```markdown
## UI Components (`src/components/`)

| File | Purpose |
|------|---------|
| `Button.jsx` | Base button with primary/secondary/ghost variants |
| `Modal.jsx` | Modal with backdrop, ESC-close, focus trap |
```

**Goal — seed the structure**, not describe every file. Map grows via `/reflect`.

### 5. Seed `system-patterns/_index.md`

Find 2-3 obvious patterns in code:
- Routing (react-router / next router / etc.) — `system-patterns/routing.md`
- State management (redux / zustand / react-query / context) — `system-patterns/state-management.md`
- Auth (if there's `auth.ts`, `useAuth.ts`, middleware) — `system-patterns/auth-flow.md`
- Any other clearly repeating pattern visible in first 5 files.

Each file — short (15-30 lines), per template in `system-patterns/_index.md`.

Register them in `_index.md`.

### 6. Seed `style-guide/_index.md` (optional)

If you find:
- `tailwind.config.*` with custom theme → create `style-guide/foundations.md` with design tokens
- `theme.ts` / `theme/index.ts` / `styles/tokens.css` → same
- CSS-in-JS theme file → same

If nothing — skip, don't create empty files.

### 7. Final dialog with user

After filling — output **brief summary** and **list of TODO questions** (what you couldn't auto-fill):

```
BOOTSTRAP complete. Filled:
- projectbrief.md (partial)
- productContext.md (partial)
- techContext.md (stack, deps, architecture)
- docs/component-map.md (N sections, M files)
- system-patterns/ (K patterns: routing, auth, ...)
- style-guide/foundations.md (if design tokens found)

❓ Need clarifications:
1. Project goals — not found in README, describe in 1-3 bullets.
2. Who are the users (roles)? — e.g., admin/user/guest.
3. <other specific questions>
```

Then update files based on answers.

### 8. Update `activeContext.md`

```markdown
## Recent changes
- BOOTSTRAP: initial project scan complete

## Next steps
- /van <description of first task>
```

### 9. Report to user

```
✓ BOOTSTRAP complete
- Root files filled: 3
- Domains in component-map: N
- System patterns: K
- Next step: /van <your first task>
```

## Principles

- **Speed > completeness.** Better baseline in 10 min than exhaustive in an hour.
- **TODO over fabrication.** When unsure — mark and ask.
- **No empty future-proofing.** Don't create files "for later" — only when there's content.
