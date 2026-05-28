## 📚 Reading discipline (token economy)

**Component Map (`memory-bank/docs/component-map.md`).**
- Before any `Glob`/`Grep`/`Read` over `src/` — read the map FIRST. It's a "file → purpose" router. Often the needed file is found immediately.
- Skip the map if the task is not code-related (e.g., only `memory-bank/` edits).

**System Patterns (`memory-bank/system-patterns/`).**
- ALWAYS start with `_index.md` — "pattern → file" table. Then read only the specific file.
- Don't read the folder in bulk.

**Style Guide (`memory-bank/style-guide/`).**
- Same rule: `_index.md` first, then point reads.

**Plans / Archive / Reflection / Creative.**
- Don't bulk-read. Only specific files by reference from the active task or by user request.
- Exceptions: `/van` and `/reflect` read the single `memory-bank/reflection/lessons-registry.md` (one pointer file, not a bulk of reflections); `/van` step 1a scans the last ARCHIVED markers in `tasks.md` (markers only, not the archive files themselves).

**codegraph (code graph, if installed).**
- Structural questions "where is symbol X defined / who calls it / signature" — ask codegraph (MCP tools `codegraph_*` or the `memory-bank/codegraph/graph.json` snapshot) BEFORE `grep` over `src/`. Accurate, scope-aware.
- BUT it's a **lead, not a completeness proof**: import-transitive resolution is partial, local functions inside components are not indexed. Verify refactor blast-radius in the code. Boundaries: `memory-bank/codegraph/README.md`.
