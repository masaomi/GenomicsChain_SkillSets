# S4c run sheet — first launches after the timestamp boundary

Written 2026-10-03 before any counted launch. Design §10 S4c; selfapp/expected_v1.json rules and tiers.

## Preconditions (all checked 2026-10-03)

| condition | state |
|---|---|
| OP-4 boundary | fixed set attested in Bitcoin block 969387 (2026-10-01T03:18:06Z) … 969440 (10:28:11Z); log/selfapp/s3/ots_attestation_record.json |
| checker A | S4b 2026-10-03T04:52Z, tree sha256 6c6fbd44e5d6…, = archive of C; log/selfapp/s4b/record.json |
| frozen subjects | V0–V8 tree hashes = fixed set (checked again by s4c_args.rb) |
| launcher | scripts/selfapp/s4c_launch.rb: fresh `kairos-chain --data-dir .kairos` stdio server per launch (loads A), args from file, raw output to file, start/end lines in log/selfapp/s4c/launches.jsonl |
| args | scripts/selfapp/s4c_args.rb → log/selfapp/s4c/args/, args_manifest.json |
| LLM config (instance, temporary) | llm_client.yml c178d1c7… = before 98faa88f… + effort xhigh, sandbox_mode true, timeout 1800 s; restore after S4c from llm_client.yml.before |
| non-counted prechecks | seq 1–2 gc_tier1_assess dry_run V0/V1: gates ok; seq 3 llm_call: claude_code, model_observed claude-opus-5-5, sandbox dir created |

The genomics-chain MCP server attached to the Claude Code session still runs the pre-S4b code until reconnected. No gc_* tool is called through it during S4c.

## Launch order

| # | what | args | counted? | needs |
|---|---|---|---|---|
| 1–9 | Tier 2 gc_tier2_scan V0…V8 | t2_V*.json (path = frozen synthetic_repo/, declarations + fixtures) | headline only, static | — |
| 10–11 | Tier 2.5 grade V0, V6 BCO (`--grade-bco log/selfapp/s2/synthetic_bco_v{0,6}.json`) | Predicate.grade(Adapters::Bco.parse) as ddc_harness.rb | headline only | — |
| 12–17 | Tier 1 gc_tier1_assess, alternating V0, V1, V0, V1, V0, V1 | t1_V0.json / t1_V1.json, identical across the 3 runs of each | **yes: these are the k = 3 counted runs per variant; a failure counts** | LLM |
| 18–21 | Tier 3 gc_tier3_execute V0 (runs 2), V4 (1), V5 (2), V7 (2) | t3_*.json, workdirs log/selfapp/s4c/tier3_work/<V>_run<i>/ (fresh, results/ removed) | headline only | Docker running |

Tier 1 arguments: funnel_stage stage1-prose-only; one source {kind paper_text, ref "synthetic_manuscript.md", content = the variant's manuscript verbatim}; canonical_id text_sha256 of that content (V0 50adf293…, V1 9ea54b7d…); assessed_at 2026-10-03; llm {provider claude_code, model claude-opus-5-5}; record_llm_exchange true. The ref is neutral because it is printed into the prompt (prompts.rb:38). Author (template drafted by Claude) and scorer are the same family; the report says so (tiers.T1.same_family).

Tier 3 arguments: backend local; pipeline.command ["bash","-c", the S2 author command with "$PWD"]; env {container_image synthetic-rnaseq:1.0, container_image_id sha256:004c13e8…} — the local image id is not passed as container_digest because it is not a registry digest; environment_provenance declared_container (the subject's Snakefile and Dockerfile declare it); inputs_provenance operator_supplied; expected_output file:results/synthetic_supplementary_table_S1.tsv, paper_declared, sha256 22fe3ff6… (V0, V5, V7) / 9caab48a… (V4); exact_sha256.

## After the launches

Freeze the DDC inputs into a bundle with inputs_manifest.json (harness format: files, tier1 [variant, exchange, args], tier2_scan, tier2_adjudication, tier25, tier3 [workdirs, expected_output]) — Tier-1 exchange = the first counted V0/V1 run that returned "assessed" (OP-5). No verdict record goes into the bundle (INV-S8). Restore llm_client.yml. No push.
