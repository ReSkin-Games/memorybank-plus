#!/usr/bin/env node
// codegraph-snapshot — deterministic export of the local codegraph index into
// memory-bank/codegraph/{graph.json,meta.json}.
//
// graph.json is byte-stable across runs (sorted canonically, volatile
// timestamps stripped) so a re-run on unchanged code produces an identical
// file — that is the reproducible artifact committed to git. Volatile
// provenance (commit SHA, generation time, runtime) lives in meta.json, which
// is allowed to differ run-to-run. The SQLite .db stays under .codegraph/
// (gitignored, rebuilt per machine).
//
// See memory-bank/codegraph/README.md for the trust boundaries and how-to.
//
// Usage:  npm run codegraph:snapshot
//         (or: node --disable-warning=ExperimentalWarning scripts/codegraph-snapshot.mjs)
// Exit:   1 = codegraph/npx unavailable · 2 = index DB missing/empty
//         3 = node:sqlite unavailable (needs Node >= 22)

import { DatabaseSync } from 'node:sqlite'
import { execFileSync } from 'node:child_process'
import { mkdirSync, writeFileSync, existsSync, statSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const CODEGRAPH_PKG = '@colbymchenry/codegraph@0.9.1' // pinned (pre-1.0, API may shift)
const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..')
const DB_PATH = join(ROOT, '.codegraph', 'codegraph.db')
const OUT_DIR = join(ROOT, 'memory-bank', 'codegraph')

function fail(code, msg) {
  console.error(`[codegraph-snapshot] ERROR: ${msg}`)
  process.exit(code)
}

// 1. Ensure the project is initialized, then (re)build the index. A fresh
// checkout has no .codegraph/ (it's gitignored), and `index` alone fails there
// with "not initialized" — so use `init --index` when absent, `index --force`
// otherwise. Fails loudly if npx/codegraph is missing.
let indexRuntimeMs = 0
const needsInit = !existsSync(join(ROOT, '.codegraph'))
const buildArgs = needsInit
  ? ['-y', CODEGRAPH_PKG, 'init', '--index']
  : ['-y', CODEGRAPH_PKG, 'index', '--force', '--quiet']
try {
  console.error(`[codegraph-snapshot] ${needsInit ? 'initializing + indexing' : 'reindexing'} repository…`)
  const t0 = Date.now()
  execFileSync('npx', buildArgs, {
    cwd: ROOT,
    stdio: ['ignore', 'inherit', 'inherit'],
  })
  indexRuntimeMs = Date.now() - t0
} catch (e) {
  fail(1, `codegraph index failed — is npx/Node available? ${e.message}`)
}

// 2. The index DB must exist and be non-empty.
if (!existsSync(DB_PATH) || statSync(DB_PATH).size === 0) {
  fail(2, `index DB missing or empty at ${DB_PATH}`)
}

// 3. Open the DB through node:sqlite (read-only — we never mutate it).
let db
try {
  db = new DatabaseSync(DB_PATH, { readOnly: true })
} catch (e) {
  fail(3, `node:sqlite unavailable (needs Node >= 22): ${e.message}`)
}

// nodes — drop the volatile `updated_at` epoch; order by `id` (a stable
// content hash) so the row order is reproducible.
const nodes = db
  .prepare(
    `SELECT id, kind, name, qualified_name, file_path, language,
            start_line, end_line, start_column, end_column,
            docstring, signature, visibility,
            is_exported, is_async, is_static, is_abstract,
            decorators, type_parameters
       FROM nodes
      ORDER BY id`,
  )
  .all()

// edges — drop the AUTOINCREMENT `id`; order by EVERY exported column so groups
// that share (source,target,kind,line,col) still serialize in a fixed order →
// byte-stable output.
const edges = db
  .prepare(
    `SELECT source, target, kind, line, col, metadata, provenance
       FROM edges
      ORDER BY source, target, kind,
               COALESCE(line, -1), COALESCE(col, -1),
               COALESCE(metadata, ''), COALESCE(provenance, '')`,
  )
  .all()

const counts = db
  .prepare(
    `SELECT (SELECT count(*) FROM nodes) AS nodeCount,
            (SELECT count(*) FROM edges) AS edgeCount,
            (SELECT count(*) FROM files) AS fileCount`,
  )
  .get()

db.close()

// Best-effort provenance.
let commitSha = 'unknown'
try {
  commitSha = execFileSync('git', ['rev-parse', 'HEAD'], { cwd: ROOT }).toString().trim()
} catch {
  /* not a git checkout — leave 'unknown' */
}
const codegraphVersion = CODEGRAPH_PKG.split('@').pop()

mkdirSync(OUT_DIR, { recursive: true })

// BigInt guard: node:sqlite returns INTEGER as number today, but fall back
// gracefully if a future build hands back BigInt.
const replacer = (_k, v) => (typeof v === 'bigint' ? Number(v) : v)

// graph.json — the reproducible, byte-stable artifact (sorted, no timestamps).
writeFileSync(join(OUT_DIR, 'graph.json'), JSON.stringify({ nodes, edges }, replacer, 2) + '\n')

// meta.json — volatile provenance; expected to differ in `generatedAt`.
const meta = {
  commitSha,
  generatedAt: new Date().toISOString(),
  codegraphVersion,
  nodeCount: counts.nodeCount,
  edgeCount: counts.edgeCount,
  fileCount: counts.fileCount,
  indexRuntimeMs,
}
writeFileSync(join(OUT_DIR, 'meta.json'), JSON.stringify(meta, null, 2) + '\n')

console.error(
  `[codegraph-snapshot] wrote graph.json (${nodes.length} nodes, ${edges.length} edges) + meta.json → memory-bank/codegraph/`,
)
