export const meta = {
  name: 'tier1-rater2-batch1-cont',
  description: 'Tier-1 survey second-reader (Opus 5, effort xhigh) Stage-1 re-read, batch 1 continuation = draw idx 27-100 (idx 1-26 completed in run wf_63640634-35b before the session limit). Pre-registered 2026-09-02 (GenomicsChain_SkillSets chain #24).',
  phases: [{ title: 'Assess', detail: 'one subagent per paper; writes to the rater-2 tree only' }],
}

const BASE = '/Users/masa/forback/github/GenomicsChain_MVP2_2026/log/repro_survey_2026_07'
const ITEMS = BASE + '/survey_v1_1/rater2_batch1_items.json'
const TEMPLATE = BASE + '/stage1_assessor_prompt.md'
const GUIDE = '/Users/masa/forback/github/GenomicsChain_MVP2_2026/.kairos/knowledge/repro_tier1_guide/repro_tier1_guide.md'
const SCHEMA = '/Users/masa/forback/github/GenomicsChain_MVP2_2026/log/reproducibility_framework/report_schema_v0_2_5.json'
const OUTDIR = BASE + '/survey_v1_1/rater2/by_paper'
const RATER1_DIR = BASE + '/survey_v1_1/collection/by_paper'
const TODAY = '2026-09-02'

const CAPTURE = ['none', 'floating', 'exact_pins_partial', 'release_snapshot', 'env_lock_claimed', 'container_digest_claimed']
const RESULT = {
  type: 'object',
  required: ['safe_id', 'canonical_id', 'written', 'report_path', 'capture_claim', 'stage2_candidate', 'S', 'W', 'n_NI', 'n_X', 'n_RI', 'repo_found', 'note'],
  properties: {
    safe_id: { type: 'string' }, canonical_id: { type: 'string' },
    written: { type: 'boolean' }, report_path: { type: 'string' },
    capture_claim: { type: 'string', enum: CAPTURE }, stage2_candidate: { type: 'boolean' },
    S: { type: 'integer' }, W: { type: 'integer' }, n_NI: { type: 'integer' }, n_X: { type: 'integer' }, n_RI: { type: 'integer' },
    repo_found: { type: 'boolean' }, note: { type: 'string' },
  },
}

function prompt(n) {
  return `You are RATER 2 in a pre-registered second-reader re-read of a Tier-1 computational-reproducibility survey (registered 2026-09-02 before this run; GenomicsChain_SkillSets chain #24). One paper. Follow these steps exactly.

STEP 1 — your item (draw idx ${n}). Run:
  python3 -c "import json;print(json.dumps([x for x in json.load(open('${ITEMS}')) if x['idx']==${n}][0],ensure_ascii=False))"
It gives canonical_id, doi, title, jatsxml (a VERSION-PINNED URL — use exactly that URL, not the latest version), biorxiv_url, safe_id.

STEP 2 — read, in full, with the Read tool:
  (a) the rubric guide ${GUIDE} (81 lines; its SHA-256 is the rubric_hash),
  (b) the assessor prompt template ${TEMPLATE} (52 lines),
  (c) the report schema ${SCHEMA}.

STEP 3 — instantiate the template's {{...}} fields from your item ({{today}} = ${TODAY}; {{canonical_id_safe}} = safe_id) and follow the template as your instructions, with EXACTLY these rater-2 overrides and no others:
  - assessor_id: "claude (stage1 subagent, rater2) + masaomi"
  - assessed_at: "${TODAY}"
  - assessor_stack: {"operator_id":"masaomi","llm":{"provider":"claude_code","model":"claude-opus-5","effort":"xhigh","invoked_at":"<UTC ISO8601 from: date -u +%Y-%m-%dT%H:%M:%SZ, taken when you start scoring>"},"stage":"stage1-prose-only"}
  - manifest.b1_manifest_hash: sha256 of the pipe-delimited string canonical_id.value|rubric_hash|assessor_id|assessed_at (compute with: printf '%s' '<string>' | shasum -a 256).
  - scratch directory: /tmp/stage1_r2_<safe_id>/ (mkdir -p). NEVER write to a shared /tmp path — assessors run concurrently.
  - OUTPUT: instead of returning the JSON object as text, WRITE it (pretty-printed) with the Write tool to
      ${OUTDIR}/<safe_id>/<safe_id>__stage1__v0.2.5__rater2.json
    (create the directory first with mkdir -p; if the directory already exists but is empty, that is a leftover from an interrupted earlier attempt — just proceed). It must contain every field the schema marks required, plus stage2_candidate and assessor_stack.

STEP 4 — fetching. biorxiv.org returns HTTP 403 to WebFetch and Cloudflare 429/1015 to plain curl. Do NOT use WebFetch for biorxiv.org. Use:
  curl -sSL -A "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36" --retry 6 --retry-delay 5 --retry-all-errors -o /tmp/stage1_r2_<safe_id>/paper.xml "<jatsxml>"
If the file is empty or is an HTML error page after that, sleep 20 and retry once; if still failing, fall back to the landing page (biorxiv_url) with the same curl, and if that also fails set assessable.is_assessable=false with reason_if_not and still write the report. Also fetch the code repository landing page / README the paper names, if any (for GitHub, raw.githubusercontent.com README is fine; WebFetch is allowed for non-biorxiv hosts).
MANDATORY before scoring: grep the fetched text for a distinctive phrase from the title. If it is absent you fetched the wrong document — discard, re-fetch, and report the incident in \`note\`.

STEP 5 — fetch manifest. Write ${OUTDIR}/<safe_id>/fetch_manifest.json:
  {"canonical_id": "...", "retrieved_at": "<UTC ISO8601>", "sources": [{"url": "...", "kind": "jats"|"landing"|"repo", "http_ok": true|false, "sha256": "<sha256 of the fetched bytes, via shasum -a 256>"}]}
one entry per URL you fetched (including failed ones, with http_ok=false and sha256="").

STEP 6 — independence. Do NOT open, list, grep, or read anything under ${RATER1_DIR} (the first reader's reports). The second read must be blind to the first.

STEP 7 — return via StructuredOutput: safe_id, canonical_id, written (true only if the report file was written), report_path, capture_claim, stage2_candidate, S, W, n_NI, n_X, n_RI (copied from the report you wrote), repo_found (true if you found a code-repository URL for this paper), note (short; "" if nothing to report — fetch incidents, wrong-document re-fetches, and assessable=false go here).`
}

const idxs = Array.isArray(args) ? args : []
log(`continuation: ${idxs.length} papers (idx ${idxs[0]}–${idxs[idxs.length - 1]})`)
phase('Assess')
const results = await pipeline(idxs, n =>
  agent(prompt(n), { label: `rater2 idx-${n}`, phase: 'Assess', schema: RESULT, model: 'opus', effort: 'xhigh' }))

const ok = results.filter(Boolean)
const written = ok.filter(r => r.written)
const failedIdx = idxs.filter((n, i) => !results[i])
const notWritten = ok.filter(r => !r.written).map(r => r.safe_id)
log(`batch1-cont: ${written.length}/${idxs.length} reports written; ${notWritten.length} returned-but-not-written; ${failedIdx.length} agent failures (idx ${failedIdx.join(',') || 'none'})`)
if (failedIdx.length) log(`NOT COVERED (re-run singly): idx ${failedIdx.join(', ')}`)

return {
  n: idxs.length,
  written: written.length,
  failed_idx: failedIdx,
  not_written: notWritten,
  summary: results.map((r, i) => r ? { idx: idxs[i], safe_id: r.safe_id, capture_claim: r.capture_claim, stage2_candidate: r.stage2_candidate, S: r.S, W: r.W, n_NI: r.n_NI, n_X: r.n_X, n_RI: r.n_RI, repo_found: r.repo_found, note: r.note } : { idx: idxs[i], failed: true }),
}