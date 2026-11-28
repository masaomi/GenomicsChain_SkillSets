# scripts/survey — the Tier-1 survey procedure

These are the scripts and prompts that drew, read and analysed the Tier-1 readiness survey of bioRxiv
genomics preprints (rubric v0.2.5). They are **byte-identical copies** of the files as run in the
author's `corpus/repro_survey_2026_07/`; they were not edited for publication, so their SHA-256 can be
checked against the author's instance ledger. The read, draw and check scripts were recorded there before
their runs; every file in this directory is listed in a script manifest recorded on 2026-10-15 (files changed since are in the record that freezes the tiers preprint v0.6), which for
the analysis scripts is the first record and was made after the computation. That is also why absolute
paths of the author's machine remain in some of them.

What is **not** here, and why: the per-paper reports, the item and order lists (they name every paper),
the fetch manifests and the excluded reads. A named per-paper score is published only with the authors'
sign-off and right of reply, and none has had either (decision of 2026-09-25, commit `ece3856`). Without
those files the analysis scripts cannot be run; they are published so that the procedure behind every
aggregate figure can be read and contested, and checked against a later deposit.

The sample can be re-derived from public data while the bioRxiv API still returns the registered frame:
`sampler.rb` (Q4) and `frame_fetch.rb` (Q3) fetch the frame's pages from the API; `extension_items.rb` (Q4)
and `q3_draw.rb` (Q3) rebuild the frame from those pages and refuse to draw unless its hashes equal the
registered ones. They expect the pages at the author's paths. Which papers were drawn is therefore
checkable; how each one scored is not published.

| File | Role | Ledger record of its hash |
|---|---|---|
| `sampler.rb` | the July 2026 draw: builds the 2025-Q4 frame from the bioRxiv API and takes the seeded shuffle | on no ledger of the earlier instance; first recorded in the script manifest of 2026-10-15 (chain #68), after the figures were computed. The July draw is pinned instead by the sampling pre-registration v1.1 (2026-07-27), the frame hash and the seed on the earlier instance's ledger (its blocks 140–141); corrected on chain #123 |
| `stage1_assessor_prompt.md` | stage-1 assessor prompt (rubric v0.2.5) | held constant since July; `ca714cda…` in the re-read registrations |
| `stage2_assessor_prompt.md` | stage-2 assessor prompt | script manifest, 2026-10-15 |
| `rater2_batch1_workflow_2026_09_02.js`, `rater2_batch1_cont_workflow_2026_09_02.js` | rater 2 (claude-opus-5, xhigh), original draw idx 1–100, and its continuation; copied byte-identical on 2026-11-09 from the earlier instance's `log/repro_survey_2026_07/` (sha256 `f0114e18…`, `a7ab320b…`). Their item list names papers and is not here | pre-registered 2026-09-02 (this instance's chain #24) |
| (none) | the July reading (claude-opus-4-6): no launch script for it survives in the earlier instance's `log/repro_survey_2026_07/`; its reads used `stage1_assessor_prompt.md` (byte-identical to the earlier instance's copy) | sampling pre-registration v1.1, 2026-07-27 |
| `report_schema_v0_2_5.json` | the report schema the after-run checks and `aggregate.rb` validate against (sha256 `17fd3a88…`); the scripts still read it from an absolute path, and are not edited, so their hashes stay as recorded | added 2026-11-09 |
| `rater3_batch1_workflow_2026_09_30.js` | rater 3 (claude-opus-5-5, xhigh), original draw idx 1–100 | launch record, 2026-09-30 |
| `rater3_batch2_retest_workflow_2026_10_01.js` | rater 3, idx 101–201 and the 20-paper retest | launch record, 2026-10-01 |
| `extension_items.rb` | rebuilds the 2025-Q4 frame from the July API cache; next positions of the July shuffle | extension record, 2026-10-12 |
| `extension_trial100_workflow_2026_10_12.js` | Q4 extension, positions 202–302 | launch record, 2026-10-12 |
| `extension_workflow.js` | Q4 extension, positions 303–637 (items via args) | launch records, 2026-10-12/13 |
| `frame_fetch.rb` | builds and hashes the 2025-Q3 frame, no draw | Q3 sampling pre-registration, 2026-10-13 |
| `q3_draw.rb` | the registered Q3 draw (seed 202610131, n = 372) | Q3 sampling pre-registration, 2026-10-13 |
| `q3_workflow.js` | Q3 reads (items via args) | launch records, 2026-10-13 (q3a), 2026-10-14 (q3b), 2026-10-15 (q3c) |
| `check_run.rb` | the after-run check: schema, assessor fields, b1 hash, fetch manifest, transcript model count, isolation scan; moves excluded reads aside and prints the replacements due | q3b launch record, 2026-10-14. Known limit: it reads one transcript per position, so a position the Workflow tool re-ran (q3b, cut by a usage limit) must be checked by hand |
| `combine_strata.rb` | the combined column of the tiers preprint v0.6 §3.4: Q4 and Q3 weighted by frame size per paper, by estimated steps per step | script manifest, 2026-10-15, recorded after the computation (output `combined_strata.json` `1145724c…`) |
| `make_figures_3_4.rb` | Figures 3 and 4 of the tiers preprint v0.6 (Figures 5 and 6 of version 1.1) from `stats_rater3.json` and `combined_strata.json` | script manifest, 2026-10-15, recorded after the computation; edited on 2026-11-19 to correct the figures' labels, and that version (sha256 `02322353…`) is on no ledger record |
| `final_distinctness.rb` | checks that all valid reads are distinct papers (ids, titles, fetched-JATS hashes) and writes the DOI list | final record, 2026-10-15 (DOI list `6dd31af1…`) |
| `stats_stage1.rb` | statistics of the July reading (claude-opus-4-6) | script manifest, 2026-10-15, after the computation |
| `stats_rater3.rb` | statistics of the rater-3 reading, per stratum | script manifest, 2026-10-15, after the computation |
| `agreement.rb` | agreement between readers (κ, AC1, ICC, Bland–Altman) | analysis rules fixed 2026-10-13 before the first run; script hash in the script manifest, 2026-10-15 |
| `aggregate.rb`, `build_submit_set.rb`, `add_report_content_hash.rb`, `b1_manifest_hash.rb` | July pipeline: aggregate page, submit set, report content hashes | script manifest, 2026-10-15 |
| `medrxiv_frame_fetch.rb` | builds and hashes the medRxiv 2025 frame (genetic and genomic medicine), no draw; byte-identical copy (sha256 `992a1b9e…`) | medRxiv sampling pre-registration, 2026-11-03 (chain #98) |
| `medrxiv_draw.rb` | the registered medRxiv draw (seed 202611031); byte-identical copy (sha256 `6ea02fb5…`) | medRxiv sampling pre-registration, 2026-11-03 (chain #98) |
| `medrxiv_workflow.js` | medRxiv reads by rater 3 (items via args); byte-identical copy (sha256 `b1666a07…`) | medRxiv sampling pre-registration, 2026-11-03 (chain #98, first eight hex digits only) |
| `medrxiv_check_run.rb` | the after-run check of the medRxiv reads, derived from `check_run.rb`, reading every transcript of a position; byte-identical copy (sha256 `0e9eb3d9…`) | medRxiv sampling pre-registration, 2026-11-03 (chain #98, first eight hex digits only) |
| `stats_medrxiv.rb`, `oneoff_counts_medrxiv_v6.rb` | statistics and one-off counts of the medRxiv reading. Public copies, NOT byte-identical: the originals name four excluded draw positions, which with the published seed would name four papers, and their hashes are kept by the author and not published, because they would let the four positions be found by trial; these copies read them from `survey_medrxiv_2025/d1_positions.json`, which is not here. Run on 2026-11-20, they gave the recorded output | no ledger record of their hashes on this instance's chain; added 2026-11-20 |

The workflow scripts run under Claude Code's Workflow tool: one subagent per paper, ten in parallel. After
every run the reads are checked from outside — schema, assessor fields, the pre-committed manifest hash,
the model identifiers in the subagent transcripts (a read in which any response came from a model other
than the registered one is excluded), and a scan of the subagents' tool calls for access to other readers'
reports.
