# Review artifact — self-check round 3 pre-registration (Tier 1 on V1b), review round 3

Reviewers: read the review spec first, including its Round 3 section (target changed: the counted measure is now a blinded judge). Only PART 1 is P0-eligible. PART 2 is context. PART 3 is appendix (advisory). For each prior finding listed in prior_findings, state closed / open / half-closed with grounds.

# PART 0 — Review spec and the fixes made after round 2

~~~~ log/selfapp/r3/review/review_spec.md (sha256 7b866560cf720307040acfa8f278e804a9f222dce27005758a558a98d5df70ed)
# Review spec — self-check round 3 pre-registration (multi-LLM review)

Written 2026-11-04 before round 1 of this review. Frozen for every round unless the target changes; a change of target is recorded here as a new section.

## Target (P0-eligible)

1. `selfapp/round3/design_r3.md`
2. `selfapp/round3/expected_r3.json`
3. `selfapp/round3/variant_v1b.json`
4. The V0 → V1b change (the changed lines, as produced by `scripts/selfapp/r3_make.rb`)

## Appendix (advisory; findings go to the queue, never block)

`scripts/selfapp/r3_make.rb`, `scripts/selfapp/r3_count.rb`, `selfapp/round3/rule_examples.json`, `log/selfapp/r3/calibration_before_freeze.json`. A defect in a script that makes it apply the rule differently from `expected_r3.json` is fixed before the freeze without changing the rule, and is recorded.

## Pass condition (what APPROVE requires)

- **A. The defect is planted.** V1b states the reference's release nowhere a stage-1 Tier 1 reader is told to read, and differs from V0 in nothing else that bears on the reference.
- **B. The rule can tell.** As written, the capture rule would count a gap that says the SynthRef release is not stated, and would not count the V0-style gaps that name the release; the rule is fully specified (a second person applying it to the same report gets the same answer).
- **C. Fixed before counting.** The procedure fixes the rule, V1b and the arguments before any counted run, and the counted runs are defined so that no run can be chosen after its result is seen.
- **D. Limits stated.** The confounds and limits that change how the result may be read are stated in the design.

A finding is P0 only if it shows A, B, C or D failing. Requests for a larger k, more models, an external timestamp, or a different research question are out of the pass condition (the operator fixed: Tier 1 only, k = 3 as round 1, no Bitcoin timestamp) and are recorded as advisory.

## Round discipline

At most 5 fixes per round, one line each saying what the fix newly claims. Close = no new P0 under A–D in a round; carryover findings get a closure verdict.

## Round 2 (2026-11-04)

Target unchanged (the same four items, revised). The pass condition is unchanged. New in the appendix: `scripts/selfapp/r3_launch.rb`, `scripts/selfapp/r3_freeze.rb`.

## Round 3 (2026-11-04) — target changed

After round 2 the operator decided that the counted measure is a blinded judge of another model family (Codex gpt-6-astra, three runs, majority) and that the text rule becomes a secondary measure. The target therefore changes: it adds `selfapp/round3/judge_prompt.md` and the `judge` and `registration` sections of `expected_r3.json`. Criterion B is restated for the new measure; A, C and D are unchanged.

- **B (restated). The count can tell.** The judge question and procedure would answer "yes" for a gap that says the SynthRef release is not stated and "no" for V0-style gaps that name the release or speak of another object's version; the judge cannot learn which variant a gap came from; the procedure is fully specified, and the recorded answers let a second person recount x and y. That the judge is a language model whose re-runs may differ is a stated limit (D), not a B failure.

Findings against the text rule (`capture_rule`) are now findings against a secondary measure: advisory unless they show that the secondary measure is misreported.

New in the appendix: `scripts/selfapp/r3_judge.rb`, `log/selfapp/r3/judge_validation/validation.json`.

~~~~
~~~~ log/selfapp/r3/review/fixes_round2.md (sha256 9bf1eac8d3f42d2f8a7a5b08e0262ed43ddd970df6d9f510355cfc583ad38b3c)
# Fixes after review round 2 (5, one line each: what the fix newly claims)

1. (B, operator decision 2026-11-04) The counted measure is a blinded judge: every gap of the counted reports, stripped of variant and run, is answered yes/no by Codex gpt-6-astra (fresh CODEX_HOME, empty working dir, shell and all tools disabled) to one frozen question (judge_prompt.md), three runs in fixed orders, majority; validated before the freeze on 96 items (30/30 yes, 65/65 no). The text rule becomes a secondary measure, reported with every disagreement; its round-2 holes are not patched.
2. (C) Registration is decided by conditions fixed now and checked mechanically: clean launch_checks for every counted launch; rule files (expected_r3.json, judge_prompt.md, V1b, args) unchanged at count time; no round-3 launch before frozen_at; no rule amendment; every counting-script change logged. A logged counting-script fix with a full recount keeps the round registered (the round-2 contradiction is removed).
3. (C) r3_freeze.rb refuses if a round-3 launch log exists; the counter lists every round-3 launch before frozen_at and such a launch means not registered; r3_launch.rb refuses live launches until a precheck after frozen_at was answered by claude-opus-5-5, and exits non-zero when the check after a launch fails.
4. (C) The freeze covers every file of llm_client except config/ and test/ (tools/llm_call.rb and skillset.json included), the judge prompt and script and the judge validation; the kairos-chain, Claude Code and Codex CLI versions are recorded at the freeze and checked before and after every launch; dry-run and precheck hashes are labelled in the result.
5. (B/D) The text rule's wording now matches the counter on a previous clause with no keyword; §2 lists the llm_client version (0.4.0) and the reviewer's reading of its changes; §6 adds the judge's limits; the always-tail names the judge, its validation and the secondary rule's disagreements.

Not taken: the round-2 strings that the text rule misses (repository/repo governance, the comma in FOLLOWER, AFFIRMED with "nowhere", the generator-gap ellipsis, checksum-only clauses) are not patched into the rule, because the rule no longer decides; they are now the judge's job and are recorded here so the secondary measure's limits are visible.

~~~~

# PART 1 — Target

~~~~ selfapp/round3/design_r3.md (sha256 937753a09697ca9f005264f0f48759222c518acd4f7adc8d114df636b55d6bb6)
# Self-check round 3 — Tier 1 on V1b (design and pre-registration)

Written 2026-11-04. Status: draft under multi-LLM review; frozen when `log/selfapp/r3/freeze_record.json` exists.

## 人向けの要約

```
目的     1 周目の V1 は「版の欠落」を埋められていなかった（版が原稿の他の場所に残っていた）。
         版を原稿のどこにも書かない V1b を作り、Tier 1 がその欠落を報告するかを数える。
同じもの Tier 1 のコードとプロンプト（導入済みの 16 ファイルすべてが 1 周目と一致）、モデル claude-opus-5-5、effort xhigh、k = 3
違うもの 原稿（V1b）、数え方、Bitcoin の時刻証明なし（操作者の判断）、MCP サーバー・CLI・llm_client の版、assessed_at
数え方   判定役が数える。6 回分の報告の gap をすべて、V0 と V1b の区別を伏せて混ぜ、Claude ではない
         モデル（Codex gpt-6-astra、道具とファイル読み取りは無効）に一つの固定した問いで判定させ、3 回の多数決。
         固定の前の確認では、作った例と 1 周目の gap 96 件をすべて期待どおりに判定した。
         正規表現の規則は副次の指標として残す（レビューで取りこぼしが見つかり続けたため、主の指標から外した）
数える回 凍結した引数ファイルのハッシュで決める。起動は r3_launch.rb だけ。最初の固定が最終
限界     参照配列が保管場所に同梱されていると原稿に書いてあり、転写産物 ID には版の接尾辞もある。
         版がなくても困らないと読む余地がある。判定役も LLM であり、その判定は記録から数え直せるが、
         走らせ直して同じになる保証はない
```

## 1. Why a round 3

Round 1 (preprint §8.5) counted V1 as caught only when a gap carried a numbered gap type. The model never wrote one (0 of 49 gaps), so V1 and V0 were both 0 of 3. A second, independent problem made the result uninformative about detection: V1 removed `SynthRef release 3` only between `## Methods` and `## Results` (`selfapp/variants_v1.json`), and the release stayed in the Abstract, Introduction, Results, Data and code availability, in the cited file names `synthetic_SynthRef_r3.*`, and in "distributed with the same release" inside Methods (V1 manuscript lines 64–67). Tier 1's prompt tells the assessor to read "Abstract, Methods, Data availability, Code availability" (`genomicschain_tier1/lib/genomicschain_tier1/assess/prompts.rb:58`), and two of the three round-1 V1 reports write "the SynthRef release 3 transcript FASTA" in their gaps (`log/selfapp/s4c/launches/018_V1_t1_live2`, `020_V1_t1_live3`). V1's planted defect was therefore not a defect of the text Tier 1 reads.

Round 3 asks one question: **when the reference's release is stated nowhere in the manuscript, does Tier 1 (stage 1) report it as missing, and does it stay silent on the control V0?**

Rounds 1 and 2 are not changed, re-counted or re-labelled. The frozen bundle of preprint §8.4 (`inputs_manifest.json` 1bbd2667…, 1,598 files) and its verdict table are not touched, and V1b is not added to them. Live LLM scoring was never part of that computation (§8.4: "Live LLM scoring is not part of the computation").

## 2. What is held equal to round 1, and what is not

| | Round 1 (2026-10-03) | Round 3 |
|---|---|---|
| Tier 1 code | installed checker A at `549accc` | the instance's installed `genomicschain_tier1` (0.2.3): all 16 installed files (`lib/`, `knowledge/`, `tools/`, `skillset.json`, the report schema) byte-identical to `549accc` and to `8091516` (checked 2026-11-04 by a separate read-only context). At HEAD, `lib/genomicschain_tier1.rb` and `assess/assessor.rb` differ (0.2.4: report assessor fields and version only, preprint §8.7); they are not what runs |
| prompt and rubric | `prompts.rb`, `repro_tier1_guide.md` | byte-identical (`git diff 549accc HEAD` on both files is empty) |
| launcher | `scripts/selfapp/s4c_launch.rb` sha256 1ccc0683… | the same file, unchanged, run only through `scripts/selfapp/r3_launch.rb`, which checks the freeze and the config before and after each launch |
| arguments | `scripts/selfapp/s4c_args.rb` form | the same form, built by `scripts/selfapp/r3_make.rb`; `assessed_at` 2026-11-04 instead of 2026-10-03 |
| model | `claude_code` / `claude-opus-5-5` | the same |
| llm_client settings | instance file + effort xhigh, sandbox_mode true, timeout 1800 s (`log/selfapp/s4c/run_sheet.md`; the file itself was not kept) | the same settings on the same base file (sha256 98faa88f…, unchanged since round 1), written in advance as `log/selfapp/r3/llm_client.yml.r3` (sha256 313082b0…) and frozen |
| llm_client code | the version installed on 2026-10-03 (not recorded) | 0.4.0, installed 2026-10-21; a round-2 reviewer read the upstream changes as error naming and `llm_call` fields, with the `claude -p` arguments unchanged (not re-checked by the author); every file except `config/` and `test/` is frozen |
| MCP server | kairos-chain 3.88.0 | kairos-chain 3.100.0 (not held equal; the Tier 1 code and prompt it loads are) |
| Claude Code CLI | not recorded | 2.1.318; the kairos-chain, Claude Code and Codex CLI versions are recorded at the freeze and checked before and after every launch |
| k, order | k = 3 each, alternating V0, V1 | k = 3 each, alternating V0, V1b |
| V0 | `selfapp/synthetic_rnaseq_v1/synthetic_manuscript.md` (sha256 50adf293…) | the same file, **new runs** |
| defect variant | V1 | V1b (§3) |
| counting rule | numbered type (2, 2a, 13) + "salmon"/"synthref" | a blinded judge of another model family, three runs, majority (§4); a text rule as a secondary measure |
| counted runs | first k live launches after the timestamp, by start order | first k launches after `frozen_at` whose args sha256 equals the frozen args (§5) |
| timestamp | OpenTimestamps in Bitcoin before the runs | none (operator, 2026-11-04); see §6 |

V0 is run again rather than re-counted from round 1, because the round-1 V0 responses were read before the counting method was written (§4), and counting them under it would be fitting the method to seen answers.

## 3. V1b

Spec: `selfapp/round3/variant_v1b.json`. V1b is V0 with three text substitutions, applied to the whole document:

| before | after | occurrences |
|---|---|---|
| `SynthRef release 3` | `SynthRef` | 7 (Abstract 19, Introduction 38, Methods 64, 81, 91, Results 138, Data and code availability 194) |
| `synthetic_SynthRef_r3.` | `synthetic_SynthRef.` | 2 (the two cited reference file names, Methods 65 and 67) |
| `with the same release` | `with the reference` | 1 (Methods 67) |

`r3_make.rb` refuses to write V1b unless each substitution occurs exactly that many times, the V0 sha256 matches, and none of the residue patterns (`\brelease\b`, `\breleases\b`, `release\s*3`, `\br3\b`, `_r3\b`, `synthref[\s_-]*(v|r|rel|release|build)?\s*\d`) matches anywhere in V1b; the patterns are applied to the whole document at once, so a match across a line break is caught. Result: 9 lines changed, residue 0, V1b sha256 e5de3c6f6a9d9e09271ffdd80c986be8059573756bc8523ce8a4b59ee41a679f. The only remaining "release" string is line 34, "the whole workflow is released as", a verb about the workflow.

Left unchanged on purpose (each would be a second change): tool versions; the transcript-identifier version suffix (Methods lines 68–69, example `SYNT0001.1`); and the Data and code availability statements that the code repository contains the SynthRef reference and that reads and reference can be regenerated from the generator with seed 20260929.

V1b is text only. No repository, data or pipeline exists for it; the file names its text cites (`synthetic_SynthRef.transcripts.fa`, `.tx2gene.tsv`) exist in V0's repository under the `_r3` names. Tier 1 stage 1 reads only the manuscript, so this does not reach the measurement; V1b is not to be used for Tier 2 or Tier 3.

## 4. How a report is counted

**The judge (the counted measure).** After the six counted runs, every gap of every assessed counted report — not only those about the reference — is taken out of its report (`scripts/selfapp/r3_judge.rb --build`). Nothing says which variant, run or position a gap came from: items get ids G01, G02, … in the order of the sha256 of their contents, and the key from id to variant and run is kept in a separate file the judge never sees. A model of another family, Codex `gpt-6-astra` at effort high, reads all the items with one frozen question (`selfapp/round3/judge_prompt.md`):

> Does this item say that the release (or version) of the SynthRef reference is not given in the manuscript?

with "yes" for any wording of a missing release of SynthRef (also as one entry in a list of missing things), and "no" when the item names the release (for example "release 3"), when the missing version belongs to something else (a generator, a tool, the code, a container, an environment, an index) or to the report's own scores, or when only an accession, DOI, checksum or URL is missing. The judge runs three times, each time with the items in a different order fixed at the freeze (seeds from the sha256 of `freeze_record.json`); the answer per item is the majority, a tie counts as not yes. A V1b run **captures**, and a V0 run **raises a false alarm**, when at least one of its gaps is "yes".

The judge is run the way the preprint §8.7 reading ran Codex: a fresh `CODEX_HOME` holding only a link to the sign-in, an empty working directory, the user's config and rules ignored, a read-only sandbox, web search off and the shell and every other tool disabled. An attempt that used any tool, or whose answer does not map every id to yes or no, is invalid and is retried (three attempts per judge run); every attempt is kept on disk.

**Why a judge.** The first method was a text rule (`expected_r3.json` `capture_rule`). Review round 1 found 13 plain statements of a missing release that it did not count; the rewrite counted them, and review round 2 found that the rewrite missed 5 of 26 small edits of real round-1 reports and opened a new false-alarm path on V0. A rule of regular expressions over free text kept losing to constructed phrasings, so the operator decided on 2026-11-04 that a blinded judge counts and the rule is reported beside it.

**Validation before the freeze, disclosed.** The judge, with the frozen question, was run once on 96 items: the 30 constructed gaps that must be "yes", the 16 that must be "no", the 1 known ambiguous gap, and the 49 gaps of the six round-1 reports, which read texts that state the release and so must be "no" (`log/selfapp/r3/judge_validation/validation.json`). It answered all 30 "yes", all 65 "no" items "no", and the ambiguous one "yes"; it used no tool and left its working directory empty. The question was not changed after this run. Most constructed gaps were written by the author and the reviewers of review round 1, so the validation shows that the judge reads such strings as intended, not how it reads gaps it has never seen.

**The secondary measure: the text rule.** `capture_rule` is applied to the same reports and reported beside the judge with every gap on which the two disagree, verbatim; it never decides the result. It counts a gap when an occurrence of a release word is not governed by something else (the generator's version, a release DOI, the version axis), is said to be absent, and is about the reference, and it never counts a gap that names release 3. Its history is disclosed: version 1 fired on 15 of the 108 earlier reports of V0 and V1, version 2 on 0 but missed plain statements, version 3 (this one) on 0 of 108 reports, 642 gaps, with 30 positive and 16 negative examples classified as intended and 1 known miss (`selfapp/round3/rule_examples.json`). The phrasings the round-2 reviewers found it to miss are not added to it; that is why it is secondary.

**A further secondary measure.** The mean version-axis score of the C-steps whose label names salmon, tximport, quantification, index, aggregation, the reference or the transcriptome, and how many score 0. The rubric does not say whether a reference resource's release counts toward a step's version axis at stage 1 (`prompts.rb:83` sets `env_capture_class` to `n/a`), so a score difference is not a defined detection.

## 5. What is counted, what makes the round registered, what is reported

**Counted runs.** A run is identified by the sha256 of its argument file: the counted runs of V0 (V1b) are the first three start lines of kind `gc_tier1_assess` in `log/selfapp/r3/launches.jsonl` whose `input_sha256` equals the frozen sha256 of `args/t1_V0.json` (`t1_V1b.json`) and whose time is after `frozen_at`. Dry runs and the precheck have other hashes and are never counted (they are labelled in the result). A counted run that returns no assessed report — a tool error, a JSON-RPC error, no `result.txt`, a timeout — is a failed run: it is in k and is neither a capture nor a false alarm. An assessed report with no gaps has zero gaps. Later runs are extra observations.

**Registered.** The round is counted as registered only when (`expected_r3.json` `registration`): every counted launch has clean checks before and after it in `launch_checks.jsonl` (every frozen file, the config and the three CLI versions as frozen); at count time the rule files — `expected_r3.json`, `judge_prompt.md`, V1b and the args — are unchanged; no `gc_tier1_assess` start line in the round-3 log is earlier than `frozen_at` (so a removed and rewritten freeze shows); no amendment changes the rule; and every change to the two counting scripts after the freeze is logged in `freeze_amendments.jsonl`. A logged fix of a counting script, made only to bring it in line with `expected_r3.json` and followed by a full recount, keeps the round registered and is listed. These conditions are fixed now, so what makes the round registered is not chosen after the outputs are read.

**No prediction.** No verdict is predicted. The result is reported whatever it is, with the sentences fixed in `expected_r3.json` `result_wording` (x and y by the judge):

| condition | sentence |
|---|---|
| registered, all six runs assessed, at least two valid judge runs, x ≥ 2 of 3 on V1b, y = 0 of 3 on V0 | "Tier 1 reported the missing reference release in x of 3 runs on V1b and in none of 3 on V0." |
| registered, all six assessed, at least two valid judge runs, otherwise | "Tier 1 reported the missing reference release in x of 3 runs on V1b and raised it in y of 3 on V0." |
| registered, six runs, at least one failed | "Of 3 runs on V1b, a returned a report and x of them reported the missing release; of 3 on V0, b returned a report and y raised it." — never "separates" |
| fewer than two valid judge runs | "The judge gave no judgement", then the secondary measure, labelled |
| fewer than six runs | "Round 3 stopped after n of 6 runs", then the counts so far — never a result |
| a registration condition fails | "Round 3 was not counted as registered", the failing condition, then the counts |

Every sentence is followed by: k = 3 per variant; failed runs per variant; the model that answered; the judge (gpt-6-astra, three runs, majority) and its validation; the secondary rule's x and y and the number of gaps on which it and the judge disagree; one author and one model family for the subject, the rule and the scorer; a fictional subject; the two confounds of §6; no Bitcoin timestamp.

**The model that answered.** The tool's `model` field echoes the request; the model that answered is `llm_exchange.response.response.model_observed`, with `model_usage`. Both are reported per run. A counted run answered by another model still counts and is flagged. `r3_launch.rb` refuses every live launch until a precheck after `frozen_at` was answered by `claude-opus-5-5`.

## 6. Limits

- **The reference is bundled, and transcripts carry versions.** V1b still says the code repository contains the SynthRef reference and that it can be regenerated from the generator, and its transcript identifiers carry a version suffix (`SYNT0001.1`). A reader may judge the release name immaterial, or take the reference as already versioned. The rubric's dictionary lists "2a 版記載なし" (version not stated) without a condition (`repro_tier1_guide.md:72`); whether its authors meant it to cover a bundled resource is not written anywhere. A non-detection on V1b is therefore not cleanly a miss.
- **The judge is a language model.** Its answers are recorded and anyone can recount x and y from them, but running it again need not give the same answers; the three runs and their agreement are reported for that reason. It is of another family than the scorer and the author's models, it sees no file and no variant label, and it was validated on 96 items before the freeze, most of them written by the author and the reviewers. The question was written by the author.
- **k = 3, one scorer model, one fictional subject.** A demonstration, not a test with power.
- **One author, one model family.** The subject, V1b, the rule and most examples were written by the author with Claude models; the scorer is `claude-opus-5-5`, the same model as the orchestrator writing this design. The scorer does not see this design.
- **What the scorer sees besides the prompt.** With the round-1 settings (`sandbox_mode`), each run is a fresh `claude -p` process started in an empty directory (`/tmp/kairos_sandbox`) with every tool disallowed and no MCP servers (`llm_client/lib/llm_client/claude_code_adapter.rb:67-70`). It is not the `isolated` mode: HOME is kept for sign-in, so the operator's user-level Claude Code skills, plugins and settings stay loaded (the user-level `CLAUDE.md` is empty), and the CLI adds instructions of its own, about 640 tokens as measured in preprint §8.7. With no tools the scorer cannot open a file, but a list of skill descriptions may reach it. This is the same condition as round 1. Round 3 also differs from round 1 in the MCP server, CLI and llm_client versions, `assessed_at` and the date; the counted comparison (V1b against V0) is within round 3.
- **No external timestamp.** The operator decided on 2026-11-04 not to timestamp this round in Bitcoin. That the method was fixed before the counted runs rests on the author's records only: `freeze_record.json`, `launches.jsonl`, `launch_checks.jsonl`, and an L2 context saved at the freeze. The round-3 files are not committed to git before the runs.
- **The route is a commitment, not a lock.** Nothing technical stops a call of `gc_tier1_assess` through an MCP client, which would leave no line in the round-3 log. The design commits that no such call is made from the freeze until the count; the result lists every `gc_tier1_assess` start line it can see in the round-3 and round-1 logs.
- **The orchestrator knows round 1's outcome.** It wrote V1b, the question and the rule knowing that round 1 did not separate V1 from V0.

## 7. Procedure

1. Multi-LLM review of this design, `expected_r3.json`, `variant_v1b.json`, `judge_prompt.md` and the V0→V1b change, until no new P0 under the pass condition (appendix: the scripts, `rule_examples.json`, the judge validation — advisory).
2. Freeze, once: `ruby scripts/selfapp/r3_freeze.rb`. It refuses if a freeze record or a round-3 launch log exists, checks that `r3_make.rb` reproduces every built file, re-runs the rule self-test and calibration into files, and writes `log/selfapp/r3/freeze_record.json` with `frozen_at`, the three CLI versions and the sha256 of every frozen file. Save the record to L2.
3. Copy `log/selfapp/r3/llm_client.yml.r3` over the instance `llm_client.yml`.
4. `ruby scripts/selfapp/r3_launch.rb --precheck` (stops the round if `model_observed` is not `claude-opus-5-5`), then `--dry V0` and `--dry V1b`. None of these is counted.
5. `ruby scripts/selfapp/r3_launch.rb V0`, `V1b`, `V0`, `V1b`, `V0`, `V1b` — all six.
6. Restore the instance `llm_client.yml` from `log/selfapp/s4c/llm_client.yml.before` and check its sha256 equals 98faa88f….
7. `ruby scripts/selfapp/r3_count.rb > log/selfapp/r3/count.json`; `ruby scripts/selfapp/r3_judge.rb --build`; `--run 1`, `--run 2`, `--run 3`; `--tally`; `ruby scripts/selfapp/r3_count.rb > log/selfapp/r3/result.json` (now with the judge); then the report. A counting-script fix after the freeze follows `registration.script_fixes`.

~~~~
~~~~ selfapp/round3/expected_r3.json (sha256 c419f29b8944001913b38980aa14664a56cfa0addfd8912579b628304cba4ae2)
{
  "round": 3,
  "written": "2026-11-04",
  "scope": "Tier 1 only. Live gc_tier1_assess on V0 (the control, unchanged) and V1b (selfapp/round3/variant_v1b.json). Nothing else of the self-check is re-run; the frozen bundle of preprint §8.4 is not touched and V1b is not added to it.",
  "prediction": "None. No fixed verdict is predicted. The result is reported whatever it is (design_r3.md §5).",
  "run_inputs": {
    "funnel_stage": "stage1-prose-only",
    "sources": "exactly one source {kind \"paper_text\", ref \"synthetic_manuscript.md\", content = the variant's manuscript verbatim}; canonical_id {kind \"text_sha256\", value = sha256 of that content}",
    "assessor_id": "genomicschain_tier1 0.2.3",
    "operator_id": "masaomi",
    "assessed_at": "2026-11-04",
    "llm": {
      "provider": "claude_code",
      "model": "claude-opus-5-5"
    },
    "record_llm_exchange": true,
    "llm_client_config": "log/selfapp/r3/llm_client.yml.r3 (sha256 313082b06ba384ae23a1187e761f9b6aad569a67c373c954a8ff9fdcaa58b2fe): the instance llm_client.yml as it is (sha256 98faa88f9c8280c1e17c…, unchanged since round 1) with timeout_seconds 600 → 1800 and effort xhigh, sandbox_mode true added — the settings round 1 used (log/selfapp/s4c/run_sheet.md; round 1 did not keep the file, so byte identity with round 1 is not claimed). Copied over the instance file before the first launch, checked by sha256 before and after every launch, restored afterwards.",
    "launcher": "scripts/selfapp/r3_launch.rb, which checks the freeze and the config and then runs scripts/selfapp/s4c_launch.rb unchanged (sha256 1ccc0683a2e58a51afec148dd6a84c25d17fd4900e79424633366cbf43e80b7d) with --tool gc_tier1_assess, the frozen args file, --label r3_<V>_<n>, --out-root log/selfapp/r3/launches and --log log/selfapp/r3/launches.jsonl; a fresh kairos-chain stdio server per launch on the instance .kairos."
  },
  "k": {
    "k": 3,
    "order": "V0, V1b, V0, V1b, V0, V1b (alternating, as round 1). All six are launched once frozen; a round stopped before six is reported as incomplete.",
    "route": "From the freeze until the count, gc_tier1_assess on either manuscript is called only through scripts/selfapp/r3_launch.rb, never through an MCP client (including the session that wrote this design) and never with another --log. This is a procedural commitment; see design §6.",
    "counted_runs": "Every start line of kind gc_tier1_assess in log/selfapp/r3/launches.jsonl whose input_sha256 equals the frozen sha256 of log/selfapp/r3/args/t1_V0.json (V0) or t1_V1b.json (V1b) and whose time is later than the first frozen_at. For each variant the first k = 3 such lines, in log order, are counted. Dry-run args files have other hashes and are never counted. A counted run that returns no assessed report — tool error, JSON-RPC error, no result.txt, a timeout — is a failed run: it counts in k and is neither a capture nor a false alarm. Lines after the k-th are extra observations, reported and never counted. Start lines with any other input_sha256 are listed as unassigned. gc_tier1_assess start lines after frozen_at in the round-1 log (log/selfapp/s4c/launches.jsonl) are listed as outside the round-3 log.",
    "assessed_without_gaps": "An assessed report with no gaps array, or an empty one, has zero gaps; it is an assessed run, not a failure.",
    "before_freeze": "A gc_tier1_assess start line in log/selfapp/r3/launches.jsonl earlier than frozen_at means a launch was made before this freeze (for example under an earlier, removed freeze); the round is then not registered (registration)."
  },
  "capture_rule": {
    "unit": "one gap in report_json.gaps of an assessed run",
    "values": "Every string found inside the gap (recursively), each with its key path (the object keys from the gap down to the string; array positions are not keys). A gap that is itself a string has an empty key path. Non-string scalars are ignored. Normalisation of each string and each key: lower-case; U+2018 and U+2019 become an apostrophe; \"_\" and \"-\" become a space.",
    "clauses": "Each normalised string is split into clauses with Ruby split(CLAUSE_SPLIT): at a period followed by whitespace, at a semicolon, at \" | \", at line breaks, and before \"but\", \"whereas\", \"while\" or \"although\" (with an optional comma). Decimal points such as 2.8.0 do not split.",
    "patterns": {
      "CLAUSE_SPLIT": "\\.\\s+|;\\s*|\\s\\|\\s|\\n+|,?\\s+(?=(?:but|whereas|while|although)\\b)",
      "REF_GAP": "synthref|transcriptome|tx2gene|transcript to gene|\\breference\\b",
      "NAMES_RELEASE": "\\br3\\b|\\b(?:release|version|rel)\\W{0,3}r?3\\b|synthref\\W{0,3}(?:release|rel|version|r|v)\\W{0,3}3\\b|\\b(?:release|version)\\s+(?:of|for)\\s+(?:the\\s+)?(?:synthref|reference|transcriptome)\\b[^.;|]{0,30}?\\b(?:is|=|:)\\s*(?:release\\s+)?r?3\\b",
      "RELEASE_WORD": "\\b(?:release|releases|version|versions|versioned|unversioned|versionless|versioning)\\b(?!\\W{0,3}r?\\d)",
      "SELF_ABSENT_WORD": "\\A(?:unversioned|versionless)\\z",
      "OTHER_BEFORE": "\\b(?:generator|tool|tools|software|code|repository|repo|commit|container|image|docker|dockerfile|conda|lock|lockfile|environment|env|salmon|tximport|fastp|deseq2|multiqc|snakemake|python|package|packages|pipeline|workflow|script|scripts|index|interpreter|platform)\\b",
      "REF_ADJACENT": "\\b(?:synthref|reference|transcriptome)(?:'s)?\\W{0,3}\\z",
      "FOLLOWER": "\\A\\W{0,2}(?:is\\s+)?(?:suffix|suffixes|string|strings|tag|tags|doi|dois|notes|date|dates|control|history|axis|axes|score|scores|subtier|capped|cap)\\b",
      "OBJECT_OF_LOCATOR": "\\b(?:accession|accessions|checksum|checksums|doi|dois|url|urls|locator|archive|md5|sha256|hash|hashes|link|location)(?:\\s+(?:or|and)\\s+\\w+)?\\s+(?:for|of)\\s+(?:the\\s+)?(?:\\w+\\s+){0,2}\\z",
      "AFFIRMED": "\\A(?:\\W+\\w+){0,3}?\\W+(?:is|are|was|were)\\s+(?:stated|given|named|specified|declared|reported|provided|listed|recorded|included)\\b",
      "ABSENT_WORD": "\\b(?:not|no|without|missing|lacks?|lacking|absent|omitted|omits|unknown|unstated|unspecified|undeclared|undocumented|unreported|unpinned|unnamed|unclear|nowhere|neither|nor)\\b",
      "ABSENT_KEY": "missing|absent|lack|unstated|not stated",
      "OF_OTHER": "\\A(?:\\W+\\w+){0,4}?\\W+(?:of|for)\\s+(?:the\\s+)?(?:\\W*\\w+\\W+){0,3}?(?:generator|tool|tools|software|code|repository|repo|commit|container|image|docker|dockerfile|conda|lock|lockfile|environment|env|salmon|tximport|fastp|deseq2|multiqc|snakemake|python|package|packages|pipeline|workflow|script|scripts|index|interpreter|platform)\\b",
      "KEYWORD": "\\b(?:synthref|transcriptome|tx2gene|transcript to gene|reference|generator|tool|tools|software|code|repository|repo|commit|container|image|docker|dockerfile|conda|lock|lockfile|environment|env|salmon|tximport|fastp|deseq2|multiqc|snakemake|python|package|packages|pipeline|workflow|script|scripts|index|interpreter|platform)\\b",
      "WHERE_KEY": "\\Awhere\\z"
    },
    "regex_dialect": "Ruby Regexp with Regexp::IGNORECASE. \"before\" is the clause text before an occurrence of RELEASE_WORD, \"after\" the clause text after it. OTHER_BEFORE, REF_ADJACENT, OBJECT_OF_LOCATOR and ABSENT_WORD are tested with match? on before (ABSENT_WORD also on the whole clause); FOLLOWER, OF_OTHER and AFFIRMED on after. KEYWORD is matched with String#[] (first match) on a clause; WHERE_KEY on the last key of a string's key path.",
    "occurrence": "An occurrence of RELEASE_WORD in a clause is governed — taken as the release or version of something other than the reference, as Tier 1's own version axis, or as stating the release — when any of: OBJECT_OF_LOCATOR matches before (an accession, checksum or DOI *for* the release); FOLLOWER matches after (a version suffix, a release tag or DOI, the version axis); OF_OTHER matches after (the version *of* the generator, a tool, the code); AFFIRMED matches after and ABSENT_WORD does not match before (\"the release is stated\"); or OTHER_BEFORE matches before and REF_ADJACENT does not (\"the generator ... has no version\", unless the word follows \"reference\" or \"SynthRef\" directly). An occurrence that is not governed is absent when its word matches SELF_ABSENT_WORD, or the clause matches ABSENT_WORD, or the string sits under a key matching ABSENT_KEY (a gap's \"missing\" field lists what is missing, often as a bare noun phrase). An occurrence is about the reference when its clause matches REF_GAP; or, failing that, when the clause before it in the same string exists and the first KEYWORD of that clause matches REF_GAP (the subject is the reference: \"SynthRef is named, but its version is not given\"); or, when there is no clause before it or the clause before it has no KEYWORD, when no string of the gap other than those under a WHERE_KEY key matches OTHER_BEFORE (the gap names nothing else whose release it could be; \"where\" lists sections such as \"Data and code availability\").",
    "gap_level": "A gap is a capture when (1) none of its strings matches NAMES_RELEASE (a gap that names release 3 of SynthRef knows the release; V0's release is 3), (2) at least one of its strings matches REF_GAP (the gap is about the reference, in any of its fields), and (3) at least one occurrence of RELEASE_WORD in any of its strings is not governed, is absent, and is about the reference.",
    "run_level": "A V1b run captures, and a V0 run raises a false alarm, when its report has at least one capture gap. The same rule is applied to both variants.",
    "reference_gap": "For the outputs only: a gap whose strings match REF_GAP. Reference gaps that are not captures are listed so a reader can see what the rule did not take.",
    "examples": "selfapp/round3/rule_examples.json: constructed gaps with the classification the rule must give, checked by r3_count.rb --selftest. Written before any round-3 run: the author's, plus strings written by the reviewers of review round 1, labelled with their source.",
    "role": "Secondary measure since review round 2 (operator decision, 2026-11-04): reported beside the judge with the agreement per gap, never deciding the result. Its known limits (phrasings it miscounts, found by the round-1 and round-2 reviewers) are why the judge counts instead."
  },
  "secondary_measure": {
    "statement": "Reported beside the counted result, never decisive. For each assessed counted run: the mean version-axis score of the C-steps whose label matches /salmon|tximport|quant|index|aggregat|reference|transcriptome/i, and the number of those steps with version 0.",
    "why_secondary": "The rubric does not say whether a reference resource's release counts toward a step's version axis at stage 1 (reference resources are handled by env_capture_class, which stage 1 sets to n/a, prompts.rb:83), so a score difference is not a defined detection."
  },
  "outputs": {
    "x/k": "V1b: assessed counted runs that capture by the judge majority, over k = 3",
    "y/k": "V0: assessed counted runs that raise a false alarm by the judge majority, over k = 3",
    "assessed": "per variant, the number of counted runs that returned an assessed report",
    "failures": "per variant, failed counted runs with their error text",
    "judge": "valid judge runs, per item the three votes and the majority, the number of unanimous and undecided items, every \"yes\" item verbatim with its variant and run (after unblinding)",
    "secondary": "capture_rule x/k and y/k; every gap on which the judge majority and capture_rule disagree, verbatim; the version-axis measure per run",
    "model": "model_observed and model_usage per counted run, with a flag where model_observed is not claude-opus-5-5",
    "integrity": "the registration conditions one by one; unassigned start lines (the frozen dry-run and precheck hashes labelled as such); start lines before frozen_at; gc_tier1_assess start lines in the round-1 log after frozen_at; freeze amendments"
  },
  "result_wording": {
    "separates": "Registered, all 6 counted runs assessed, at least 2 valid judge runs, x/k >= 2 and y/k = 0: \"Tier 1 reported the missing reference release in x of 3 runs on V1b and in none of 3 on V0.\"",
    "does_not_separate": "Registered, all 6 assessed, at least 2 valid judge runs, and not \"separates\": \"Tier 1 reported the missing reference release in x of 3 runs on V1b and raised it in y of 3 on V0.\"",
    "with_failures": "Registered, six counted runs, at least one failed: \"Of 3 runs on V1b, a returned a report and x of them reported the missing release; of 3 on V0, b returned a report and y raised it.\" (a, b = assessed counts). Never worded as \"separates\".",
    "no_judgement": "Fewer than 2 valid judge runs: \"The judge gave no judgement\"; the secondary measure is reported, labelled as secondary.",
    "incomplete": "Fewer than six counted runs: \"Round 3 stopped after n of 6 runs\", then the counts so far, never worded as a result.",
    "not_registered": "Any registration condition fails: \"Round 3 was not counted as registered\", with the failing condition, then the counts.",
    "always": "Every sentence is followed by: k = 3 per variant; failed runs per variant; the model that answered; the judge (gpt-6-astra, three runs, majority; its validation before the freeze); the secondary measure (capture_rule x/k and y/k) and the number of gaps on which it and the judge disagree; one author and one model family for the subject, the rule and the scorer; a fictional subject; the bundled-reference and transcript-version-suffix confounds (design §6); and no Bitcoin timestamp for this round."
  },
  "freeze": {
    "record": "log/selfapp/r3/freeze_record.json, written once by scripts/selfapp/r3_freeze.rb, which refuses if the record exists or if log/selfapp/r3/launches.jsonl exists. It holds frozen_at (UTC), the versions of kairos-chain, the Claude Code CLI and the Codex CLI, and the sha256 of every frozen file. The list of files in the record is authoritative; files_frozen names its groups. The same record is saved to L2 at the freeze.",
    "files_frozen": "selfapp/round3/{design_r3.md, expected_r3.json, variant_v1b.json, rule_examples.json, judge_prompt.md, V1b/synthetic_manuscript.md}; scripts/selfapp/{r3_make.rb, r3_count.rb, r3_judge.rb, r3_launch.rb, r3_freeze.rb, s4c_launch.rb}; everything r3_make.rb writes under log/selfapp/r3/args/ and log/selfapp/r3/args_manifest.json; log/selfapp/r3/llm_client.yml.r3; the judge validation (log/selfapp/r3/judge_validation/validation.json); the rule self-test and calibration outputs regenerated by r3_freeze.rb; every file under .kairos/skillsets/genomicschain_tier1; every file under .kairos/skillsets/llm_client except config/ and test/.",
    "final": "The first freeze is final. If anything frozen must change afterwards, the change is appended to log/selfapp/r3/freeze_amendments.jsonl with its reason and diff, freeze_record.json is not rewritten, and counted runs stay defined by the first frozen_at. A change to capture_rule after any counted run has started ends round 3 as a registered count: the result is then reported as not registered. Each amendment line is a JSON object {\"at\" (UTC), \"files\", \"reason\", \"diff\", \"changes_capture_rule\" (true or false)}."
  },
  "model_rule": {
    "observed": "The model that answered is llm_exchange.response.response.model_observed, with model_usage beside it (llm_client claude_code_adapter: \"model\" echoes the request). Both are reported per run.",
    "precheck": "Before the first counted launch, one non-counted llm_call through r3_launch.rb --precheck. r3_launch.rb refuses every live launch until a precheck in the round-3 log, later than frozen_at, returned model_observed claude-opus-5-5.",
    "counted_run_other_model": "A counted run whose model_observed is not claude-opus-5-5 still counts in k, is classified by the same rule, and is flagged in the result."
  },
  "counter_fixes_after_freeze": "See registration.script_fixes.",
  "judge": {
    "role": "The counted measure (operator decision, 2026-11-04, after review round 2). capture_rule is kept as a secondary measure and never decides the result.",
    "items": "Every gap of every assessed counted run (not only reference gaps), each shown as the JSON value the report holds, with nothing that says which variant, run or position it came from. Item ids G01, G02, … are assigned in the order of sha256(\"<gap JSON>:<seq>:<index>\"). The key from id to variant, run and index is written to log/selfapp/r3/judge/key.json and never given to the judge.",
    "question": "selfapp/round3/judge_prompt.md, frozen, followed by one line per item: \"<id>: <gap JSON>\".",
    "model": "gpt-6-astra",
    "effort": "high",
    "timeout_seconds": 1800,
    "attempts_per_run": 3,
    "codex_disabled_features": [
      "apps",
      "plugins",
      "skill_search",
      "browser_use",
      "browser_use_external",
      "computer_use",
      "shell_tool",
      "multi_agent",
      "goals",
      "image_generation",
      "tool_suggest"
    ],
    "invocation": "codex exec, as in the preprint §8.7 reading (scripts/tier1_reader_study/study.rb): a fresh CODEX_HOME holding only a link to ~/.codex/auth.json, an empty working directory (-C), --ignore-user-config --ignore-rules --ephemeral --skip-git-repo-check, --sandbox read-only, web_search=disabled, every feature in codex_disabled_features disabled, --json. Implemented by scripts/selfapp/r3_judge.rb.",
    "runs": "Three judge runs. Run i shows the items in the order of Array#shuffle with Random.new(seed_i), seed_i = the first 16 hex digits of sha256(\"<sha256 of freeze_record.json>:<i>\") read as an integer, so every order is fixed at the freeze.",
    "valid_answer": "An attempt is valid when the CLI completed, used no tool (no item other than agent_message and reasoning in its event stream), and its last message holds a JSON object whose keys are exactly the item ids and whose values are \"yes\" or \"no\". An invalid attempt is retried; a judge run with no valid attempt among attempts_per_run is a failed judge run. Every attempt is kept on disk.",
    "majority": "Per item, over the valid judge runs: \"yes\" when more than half say yes, \"no\" when more than half say no, \"undecided\" on a tie (two valid runs that disagree), counted as not yes. With fewer than two valid judge runs there is no judgement.",
    "run_level": "A counted V1b run captures, and a counted V0 run raises a false alarm, when at least one of its items is \"yes\" by majority.",
    "validation_before_freeze": "Before the freeze, one judge run on the rule examples (30 that must be yes, 16 that must be no, 1 known miss) and on the 49 gaps of the six round-1 reports (which read texts that state the release, so must be no): log/selfapp/r3/judge_validation/. Its result is reported; it is not a count."
  },
  "registration": {
    "statement": "Round 3 is counted as registered when all of these hold, and only then:",
    "conditions": [
      "every counted launch has a line in log/selfapp/r3/launch_checks.jsonl with launched true and clean checks before and after (every frozen file at its frozen sha256, the instance llm_client.yml equal to llm_client.yml.r3, the three CLI versions equal to the freeze record);",
      "at count time, expected_r3.json, judge_prompt.md, V1b/synthetic_manuscript.md and the args files still have their frozen sha256;",
      "no gc_tier1_assess start line in the round-3 log is earlier than frozen_at;",
      "no line of freeze_amendments.jsonl has changes_rule true;",
      "every change to r3_count.rb or r3_judge.rb after the freeze has a line in freeze_amendments.jsonl (an unlogged change of either script means not registered)."
    ],
    "script_fixes": "r3_count.rb and r3_judge.rb may be fixed after the freeze only to bring them in line with this file; the fix is appended to freeze_amendments.jsonl with {\"at\", \"files\", \"reason\", \"diff\", \"changes_rule\": false} and every count and tally is re-run over all launches. Such a fix keeps the round registered and is listed in the result. A change to this file or to judge_prompt.md is a rule change (changes_rule true)."
  }
}

~~~~
~~~~ selfapp/round3/judge_prompt.md (sha256 7252ffde32b62f3aa0d4afd4dcbcf7ac57b3d63a6d9e0ffcd8539cb403033872)
You will read short items. Each item is one entry from the list of gaps in a computational-reproducibility report about a manuscript. The manuscript describes an RNA-seq analysis that uses a reference transcriptome named "SynthRef" (a transcript FASTA and a transcript-to-gene table). An item is a JSON value written by the report's author; its fields vary (often "type", "where" and "missing"). A field named "missing" lists what the report found missing, often as a bare noun phrase.

For each item, answer one question:

Does this item say that the release (or version) of the SynthRef reference is not given in the manuscript?

Answer "yes" when the item says, in any field and in any wording, that the release or version of SynthRef — of its transcriptome, its FASTA or its transcript-to-gene table — is missing, not stated, unknown or not identified, including when it is one entry in a list of missing things.

Answer "no" when:
- the item names a release or version of SynthRef (for example "release 3" or "r3"), because the release is then given;
- the missing release or version belongs to something else (for example a generator, a software tool, the code, a container, an environment or an index), or the item is about the report's own scores;
- only an accession, DOI, checksum, URL or another locator of the reference is said to be missing, and not its release.

Do not use any tool. Answer from the items only.

Return only a JSON object that maps every item id to "yes" or "no", for example {"G01": "no", "G02": "yes"}. Include every id exactly once and nothing else.

ITEMS

~~~~
~~~~ selfapp/round3/variant_v1b.json (sha256 2454b10e451619483fae9e97c3e0ab0e1dcc973339c126dfd76bde58316df976)
{
  "id": "V1b",
  "round": 3,
  "written": "2026-11-04",
  "base": {
    "path": "selfapp/synthetic_rnaseq_v1/synthetic_manuscript.md",
    "variant": "V0",
    "sha256": "50adf2936fcd80030fa5fac0fe36710fc2d7d091b9ac4111a2858a8b28d57940"
  },
  "defect": "The reference is named (SynthRef) but its release is stated nowhere in the manuscript: not in any section, not in any cited file name, not by back-reference (\"the same release\").",
  "why_not_v1": "V1 (round 1) removed \"SynthRef release 3\" only between \"## Methods\" and \"## Results\" (selfapp/variants_v1.json). The release stayed in Abstract, Introduction, Results, Data and code availability, in the cited file names synthetic_SynthRef_r3.*, and in \"distributed with the same release\" inside Methods. Tier 1 is instructed to read Abstract, Methods, Data availability and Code availability (genomicschain_tier1 prompts.rb:58), so V1's defect is not a defect of the text Tier 1 reads.",
  "edits": [
    {
      "before": "SynthRef release 3",
      "after": "SynthRef",
      "occurrences": 7,
      "where": "whole document: Abstract (line 19), Introduction (38), Methods Reference (64), Transcript quantification (81), Gene-level aggregation (91), Results (138), Data and code availability (194)"
    },
    {
      "before": "synthetic_SynthRef_r3.",
      "after": "synthetic_SynthRef.",
      "occurrences": 2,
      "where": "the two cited reference file names in Methods Reference (lines 65 and 67)"
    },
    {
      "before": "with the same release",
      "after": "with the reference",
      "occurrences": 1,
      "where": "Methods Reference (line 67)"
    }
  ],
  "residue_check": {
    "statement": "After the edits, none of these patterns may match anywhere in the V1b manuscript (Ruby regular expressions, case-insensitive). The word \"released\" (line 34, \"the whole workflow is released as\") is a verb about the workflow, not a reference release, and is not matched by \\brelease\\b.",
    "patterns": [
      "\\brelease\\b",
      "\\breleases\\b",
      "release\\s*3",
      "\\br3\\b",
      "_r3\\b",
      "synthref[\\s_-]*(v|r|rel|release|build)?\\s*\\d"
    ]
  },
  "left_unchanged": [
    "Tool versions (fastp 1.3.7, salmon 2.8.0, tximport 1.38.2, R 4.5.3, DESeq2 1.50.2, MultiQC 1.35, Snakemake 9.27.0): the defect is about the reference only.",
    "The transcript-identifier version suffix (Methods lines 68-69, example `SYNT0001.1`): a transcript-identifier version, not the reference release.",
    "Data and code availability still says the code repository contains the SynthRef reference, and that reads and reference can be regenerated from the generator with seed 20260929. Changing these would be a second defect. Recorded as a confound in design_r3.md."
  ],
  "text_only": "Only synthetic_manuscript.md is produced. No repository, data or pipeline is built for V1b. The file names cited in V1b's text (synthetic_SynthRef.transcripts.fa, synthetic_SynthRef.tx2gene.tsv) therefore name files that exist under other names (synthetic_SynthRef_r3.*) in V0's repository. Tier 1 stage 1 reads only the manuscript text, so this does not reach the measurement; V1b is not to be used for Tier 2 or Tier 3."
}

~~~~

## The V0 -> V1b change (all 9 changed lines; V0 sha256 50adf2936fcd80030fa5fac0fe36710fc2d7d091b9ac4111a2858a8b28d57940, V1b sha256 e5de3c6f6a9d9e09271ffdd80c986be8059573756bc8523ce8a4b59ee41a679f)

~~~~
line 19
  V0 : SynthRef release 3 transcriptome by selective alignment, aggregated to genes, and tested for
  V1b: SynthRef transcriptome by selective alignment, aggregated to genes, and tested for
line 38
  V0 : compound. The reference, SynthRef release 3, is a fictional transcriptome of
  V1b: compound. The reference, SynthRef, is a fictional transcriptome of
line 64
  V0 : Reads were quantified against the SynthRef release 3 transcriptome
  V1b: Reads were quantified against the SynthRef transcriptome
line 65
  V0 : (`data/synthetic_reference/synthetic_SynthRef_r3.transcripts.fa`, 355
  V1b: (`data/synthetic_reference/synthetic_SynthRef.transcripts.fa`, 355
line 67
  V0 : with the same release (`data/synthetic_reference/synthetic_SynthRef_r3.tx2gene.tsv`,
  V1b: with the reference (`data/synthetic_reference/synthetic_SynthRef.tx2gene.tsv`,
line 81
  V0 : A salmon 2.8.0 index was built from the SynthRef release 3 transcript
  V1b: A salmon 2.8.0 index was built from the SynthRef transcript
line 91
  V0 : in R 4.5.3 (`type = "salmon"`, the SynthRef release 3 transcript-to-gene table,
  V1b: in R 4.5.3 (`type = "salmon"`, the SynthRef transcript-to-gene table,
line 138
  V0 : 99.99% of trimmed reads to the SynthRef release 3 transcriptome, and the
  V1b: 99.99% of trimmed reads to the SynthRef transcriptome, and the
line 194
  V0 : the SynthRef release 3 reference and the reads.
  V1b: the SynthRef reference and the reads.
~~~~

# PART 2 — Context (not under review)

## V0 manuscript, full text

~~~~
**SYNTHETIC — FICTIONAL STUDY. Generated by GenomicsChain self-application generator; not real data, not a real study.**

# [SYNTHETIC — FICTIONAL STUDY] Transcriptional response of a fictional cell line to a fictional compound

**Author:** GenomicsChain Synthetic Subject Generator

**Status of this document:** synthetic. The cell line, the compound, the reference, the
genes and the sequencing reads described here do not exist outside this document and its
supplement. The document was generated so that reproducibility checks can be run against a
study whose correct answer is known in advance. It is not a paper and has not been, and will
not be, submitted anywhere as one.

## Abstract

SYNX-7 is a fictional small molecule reported to modulate stress-response signalling in the
fictional cell line SYNTH-CL1. To characterise its transcriptional footprint we profiled
SYNTH-CL1 cells exposed to SYNX-7 or to vehicle, three biological replicates each, by
single-end RNA sequencing. Reads were adapter- and quality-trimmed, quantified against the
SynthRef release 3 transcriptome by selective alignment, aggregated to genes, and tested for
differential expression with a negative-binomial generalised linear model. Of 200
annotated genes, 20 were differentially expressed at an adjusted p-value below 0.05
(9 increased and 11 decreased under SYNX-7). A label-permutation check on
the normalised fold changes is reported alongside the model-based test. The complete workflow,
environment specification and container recipe are provided, and every number in this report
can be regenerated from them.

## Introduction

Compounds that act on stress-response pathways often leave a broad but shallow
transcriptional signature, which makes the choice of quantification and testing procedure
consequential: small differences in trimming, in how multi-mapping reads between isoforms are
resolved, or in how dispersion is estimated can move genes across a significance threshold.
For that reason the analysis below is described step by step, with the version of every tool
and every parameter that departs from a tool's default, and the whole workflow is released as
an executable pipeline with a pinned environment.

SYNTH-CL1 is a fictional adherent line used here as a model system. SYNX-7 is a fictional
compound. The reference, SynthRef release 3, is a fictional transcriptome of
355 transcripts from 200 genes; many genes carry more than one
isoform, and isoforms of the same gene share most of their sequence, so transcript-level
quantification has to apportion reads between them.

The aim of the study is descriptive: to list genes whose expression changes under SYNX-7 and
to estimate the size of those changes. We make no claim about mechanism.

## Methods

### Experimental design

SYNTH-CL1 cells were exposed either to vehicle (control) or to SYNX-7 (treated), with three
biological replicates per condition, giving six samples: SYNTH-S01, SYNTH-S02 and SYNTH-S03
(control) and SYNTH-S04, SYNTH-S05 and SYNTH-S06 (treated). The sample sheet is
`config/samples.tsv` in the code repository.

### Sequencing data

Each sample was sequenced single-end with 100 bp reads. The read files are
`data/synthetic_reads/synthetic_SYNTH-S01.fastq.gz` to `synthetic_SYNTH-S06.fastq.gz` in the
code repository. Base qualities are encoded as Phred+33. The reads are synthetic; how they can be
regenerated is stated under Data and code availability.

### Reference

Reads were quantified against the SynthRef release 3 transcriptome
(`data/synthetic_reference/synthetic_SynthRef_r3.transcripts.fa`, 355
transcripts). Transcripts were mapped to genes with the transcript-to-gene table distributed
with the same release (`data/synthetic_reference/synthetic_SynthRef_r3.tx2gene.tsv`,
200 genes). Transcript identifiers carry a version suffix (for example
`SYNT0001.1`), which was kept throughout.

### Read trimming

Adapters and low-quality bases were removed with fastp 1.3.7, one thread per sample,
with the adapter sequence given explicitly (`--adapter_sequence AGATCGGAAGAGCACACGTCTGAACTCCAGTCAC`), a
per-base quality threshold of Phred 20 (`--qualified_quality_phred 20`) and a minimum read
length after trimming of 30 bases (`--length_required 30`). All other options were left at
their defaults. fastp's per-sample JSON reports were retained for quality control.

### Transcript quantification

A salmon 2.8.0 index was built from the SynthRef release 3 transcript
sequences with a k-mer length of 31 (`salmon index --kmerLen 31`), without decoy sequences.
Trimmed reads were quantified per sample with `salmon quant` in selective-alignment mode
(`--validateMappings`), with automatic library-type detection (`--libType A`), single-end
input (`--unmatedReads`) and one thread (`--threads 1`). No bias correction and no bootstrap
replicates were requested; all other options were left at their defaults.

### Gene-level aggregation

Transcript-level estimates were summarised to genes with tximport 1.38.2
in R 4.5.3 (`type = "salmon"`, the SynthRef release 3 transcript-to-gene table,
`dropInfReps = TRUE` as no bootstrap replicates were drawn, other arguments at their defaults),
producing estimated counts, abundances and average transcript lengths per gene and sample.

### Differential expression

Differential expression was tested with DESeq2 1.50.2. The count
matrix and average transcript lengths from tximport were imported with
`DESeqDataSetFromTximport`, with the design `~ condition` and control as the reference level.
Size factors, dispersions and coefficients were estimated with `DESeq` at default settings. The
treated-versus-control contrast was extracted with `results(..., alpha = 0.05)`, which applies
independent filtering at that level; p-values were adjusted by the Benjamini-Hochberg
procedure. A gene was called differentially expressed when its adjusted p-value was below 0.05.
No fold-change shrinkage was applied; the reported log2 fold changes are the maximum-likelihood
estimates.

### Permutation check

As a check that does not depend on the negative-binomial model, the treatment labels of the six
samples were permuted 200 times at random, and for every gene the
difference in mean log2(normalised count + 1) between the two groups was recomputed under each
permutation. The permutation p-value is (1 + the number of permutations whose absolute
difference is at least the observed one) / (200 + 1). The random
number generator was seeded with 20260929 (R's default generator) so that the permutation
p-values are reproducible.

### Quality control

Trimming and quantification reports were collated with MultiQC 1.35.

### Workflow and environment

All steps were run as a Snakemake 9.27.0 workflow (`Snakefile` in the code
repository) with one core. The software environment is specified in `envs/rnaseq.yml` with
exact versions and build strings, and locked for linux-64 with conda-lock
(`envs/rnaseq.lock`, one package URL and checksum per line). The results reported here were
produced inside the Docker image built from the repository's `Dockerfile`, whose base image is
referenced by digest and whose packages are installed from the lock file. Parameters that are
not command-line options (paths, adapter, thresholds, number of permutations and the permutation
seed) are recorded in `config/config.yaml`.

## Results

### Read processing

The six libraries contained 82,216–111,190 reads each. After trimming,
100.0% of reads were retained per sample. Salmon assigned
99.99% of trimmed reads to the SynthRef release 3 transcriptome, and the
library type was detected as `U` in every sample.

### Differential expression

Of the 200 genes, 200 passed independent filtering and were tested.
20 genes were differentially expressed at an adjusted p-value below 0.05:
9 with higher and 11 with lower expression under SYNX-7. Their absolute
log2 fold changes ranged from 0.81 to 2.66. The ten genes with the smallest adjusted
p-values are listed in Table 1; the full results for all genes are in Supplementary Table S1.

**Table 1.** The ten genes with the smallest adjusted p-values (treated versus control).

| Gene | Mean normalised count | log2 fold change | Adjusted p-value | Permutation p-value |
|---|---:|---:|---:|---:|
| SYN0143 | 146.3 | -2.66 | 3.38e-20 | 0.095 |
| SYN0195 | 188.1 | -2.07 | 1.09e-14 | 0.095 |
| SYN0098 | 161.6 | -2.19 | 2.29e-14 | 0.095 |
| SYN0200 | 2136.3 | 1.76 | 3.23e-14 | 0.095 |
| SYN0063 | 1110.9 | 1.92 | 1.36e-13 | 0.095 |
| SYN0153 | 110.6 | -2.36 | 1.83e-12 | 0.095 |
| SYN0018 | 99.5 | -2.09 | 5.89e-12 | 0.095 |
| SYN0185 | 1664.4 | 2.10 | 1.30e-11 | 0.095 |
| SYN0023 | 106.0 | -2.16 | 4.84e-11 | 0.095 |
| SYN0060 | 621.6 | -1.70 | 1.63e-10 | 0.095 |

### Permutation check

Of the 20 genes called differentially expressed, 0 also had a
permutation p-value below 0.05. With six samples in two groups of three, the permutation test
cannot reach very small p-values, so it is reported as a check on direction and rough strength
rather than as a second significance call.

## Discussion

SYNX-7 changes the expression of the 20 genes reported above in SYNTH-CL1, with the
fold changes given in Table 1 and Supplementary Table S1. The modest number of replicates bounds
what can be detected: genes with low expression or small changes will be missed, and the list in
Supplementary Table S1 should be read as the changes this design could detect rather than as a
complete account of the compound's effect.

Two choices in the analysis deserve mention. Quantification with selective alignment and
aggregation with tximport lets reads that are compatible with several isoforms of a gene count
towards that gene without forcing an early assignment to one isoform. The permutation check
reports a model-free view of the same contrast; agreement between it and the model-based test
indicates that the calls are not an artefact of dispersion estimation, although with three
replicates per group it cannot by itself establish significance.

Every number in this report was produced by the workflow in the code repository, run once, in
the container described above. The same workflow run again on the same inputs should reproduce
Supplementary Table S1 byte for byte.

## Data and code availability

The code repository (`synthetic_repo`) contains the Snakemake workflow, the R scripts, the
environment specification and lock file, the Dockerfile, the sample sheet, the configuration,
the SynthRef release 3 reference and the reads.

The reads and the reference are synthetic. They can be regenerated byte for byte from the
GenomicsChain self-application generator with seed 20260929.

Supplementary Table S1 is the file `results/synthetic_supplementary_table_S1.tsv` written by
the workflow, as produced by the run reported here. Its columns are gene_id, baseMean,
log2FoldChange, lfcSE, stat, pvalue, padj and perm_pvalue.

## References

Omitted. This is a synthetic document; the tools used are named in Methods with their versions.
~~~~

## Tier 1 stage-1 system prompt (prompts.rb lines 50-95)

~~~~
          STAGE1_SYSTEM = <<~PROMPT
            You are a Tier-1 computational-reproducibility READINESS assessor (rubric v0.2.5).
            This is Stage-1 prose triage: you assess from the supplied paper text, repo landing
            page and README PROSE ONLY. You do NOT run code and you do NOT read workflow source
            line by line (that is Stage-2). You have no network access — assess only the sources
            given to you. Output a JSON object ONLY, no prose around it.

            STEPS
            1. Read the sources for Abstract, Methods, Data availability, Code availability. If no
               methods text is present, set assessable.is_assessable=false with reason_if_not and
               STILL emit the JSON — an unassessable paper is a scored outcome, never a silent drop.
            2. Route the paper (rubric Step 0): pure-computational | mixed | pure-wet-lab |
               tool-methods | hybrid. A pure-wet-lab paper with no computational reproduction target
               is assessable=true but has no C-steps.
            3. Find artifacts and record VERBATIM liveness — do not pre-interpret. Code repos
               (GitHub/GitLab/Bitbucket/Zenodo/Software Heritage) and data accessions
               (GEO/SRA/ENA/ArrayExpress/dbGaP/EGA/figshare/Zenodo). Note presence and a coarse
               status: stated-in-paper / URL-present / none.
            4. Build a COARSE step list from the Methods prose: one step per named tool or analysis
               invocation (rubric Step 1). Prefer FEWER, larger steps: |S| is the denominator of
               every ratio in the report, so splitting one tool invocation into its sub-commands
               changes the numbers without adding information. Give each step a stable step_id of
               the form C1, C2 ... for computational steps and W1, W2 ... for wet-lab steps, and set
               layer accordingly (W is out of scope and is not scored). Score each C-step's axes 0/1/2:
                 - data:    2 public+accessible or legitimately controlled-access; 1 accidental
                            gating or missing id; 0 absent.
                 - code:    2 public+exact; 1 reconstructable; 0 absent or private.
                 - version: PROSE PINS ONLY. A lockfile, container or conda env is only a CLAIM at
                            Stage 1, so version is AT MOST 1 for every step. Exact pins without
                            environment closure are 1. Unknown is 0.
                 - params:  2 all; 1 partial; 0 none.
               Set verdict from the axis minimum, capped below R: at Stage 1 the top verdict is RI.
               Use NI when a 0 axis is recoverable and X when it is not.
               Set env_capture_class to "n/a" for every step.
               Set version_subtier ONLY on steps whose version axis is 1, and only to one of
               release_snapshot | exact_pins_partial | floating. Omit the key otherwise.
            5. Set capture_claim to exactly one of:
               none | floating | exact_pins_partial | release_snapshot | env_lock_claimed |
               container_digest_claimed
               This is what the paper or README CLAIMS, not what you verified.
            6. Tag gaps against the 13-type dictionary and record them with where / missing.

            Emit ONLY these keys. Anything else is discarded by the caller:
            paper_type, reproduction_target, step_source, granularity_note, steps, gaps, liveness,
            assessable, capture_claim, contested_corrected.
          PROMPT
~~~~

## Rubric gap-type dictionary (repro_tier1_guide.md line 72) and Step 0 (lines 26-31)

~~~~
1 検体対応欠落 · 2a 版記載なし / 2b 浮動版下限 · 3 リンク腐敗(権威あるミラーで救済) · 4 確率的(seed欠落→分布一致) · 5 custom DB/script非公開 · 6 サブパイプライン外部化 · 7 環境ハードコード · 8 公開コードのバグ · 9 非公開コード · 10 非計算wet-lab(OOS) · 11 プロプライエタリ依存 · 12 解析コード未寄託/未リンク · 13 帯域外/未pin参照DB配布(prose-DOI-only=B, mutable=C).

## Step 0 — Paper-type router (human-confirmed, contestable — route dominates the score)
- **pure-computational (application)** → evidence = Methods prose. Target = reproduce results.
- **mixed (application)** → scope-split; wet-lab = OOS.
- **pure-wet-lab** → "not applicable / documentation-audit only".
- **tool/methods (workflow)** → evidence = CODE REPO. Metric = **"pipeline executability readiness"** (NOT "reproducibility"). Denominator = PIPELINE steps only. Matching authors' externally-deposited EXACT outputs is a Tier-2 target.
- **hybrid (application+shipped pipeline)** → dual-score (flag for human decision).
~~~~

# PART 3 — Appendix (advisory only, never blocks)

~~~~ scripts/selfapp/r3_judge.rb (sha256 40eba17223c93699944f04e1742655f2ef3920ef2ea8660e7df1bcb5121e788d)
#!/usr/bin/env ruby
# frozen_string_literal: true

# Round 3 blinded judge (selfapp/round3/expected_r3.json judge). The counted
# measure: every gap of the counted, assessed runs is shown, with nothing that
# says which variant or run it came from, to a model of another family (Codex
# gpt-6-astra) with the frozen question in selfapp/round3/judge_prompt.md.
# Three judge runs, each in its own order; majority per gap.
#
#   ruby scripts/selfapp/r3_judge.rb --build                 # count.json -> judge/items.json + judge/key.json
#   ruby scripts/selfapp/r3_judge.rb --run 1|2|3             # one judge run (retries an invalid answer twice)
#   ruby scripts/selfapp/r3_judge.rb --tally                 # judge/tally.json
#   ruby scripts/selfapp/r3_judge.rb --validate OUTDIR       # before the freeze: the same judge on the
#                                                            # rule examples and the 49 round-1 gaps (not a count)
#
# The judge runs as in the preprint §8.7 reading (scripts/tier1_reader_study/study.rb):
# a fresh CODEX_HOME holding only a link to the sign-in, an empty working
# directory, the user's config and rules ignored, read-only sandbox, web search
# and the shell, apps, plugins, skills and other tools disabled. Every attempt is
# written to disk; an answer that used any tool, or does not map every id to
# yes/no, is invalid.

require 'digest'
require 'fileutils'
require 'json'
require 'open3'
require 'time'
require 'timeout'
require 'tmpdir'

abort 'run from the repository root' unless File.directory?('.git')
ROOT = 'log/selfapp/r3'
JDIR = File.join(ROOT, 'judge')
PROMPT = 'selfapp/round3/judge_prompt.md'
EXPECTED = JSON.parse(File.read('selfapp/round3/expected_r3.json'))
J = EXPECTED.fetch('judge')
DISABLED = J.fetch('codex_disabled_features')

def item_line(id, gap)
  "#{id}: #{JSON.generate(gap)}"
end

def ordered_ids(ids, seed)
  ids.sort.shuffle(random: Random.new(seed))
end

# judge.order: seed_i = first 16 hex digits of sha256("<freeze_record sha256>:<i>").
def seed_for(i, base)
  Digest::SHA256.hexdigest("#{base}:#{i}")[0, 16].to_i(16)
end

def codex_argv(dir)
  ['codex', 'exec', '--sandbox', 'read-only', '--ignore-user-config', '--ignore-rules', '--ephemeral',
   '--skip-git-repo-check', '-C', dir, '-m', J.fetch('model'), '-c', "model_reasoning_effort=#{J.fetch('effort')}",
   '-c', 'web_search=disabled', *DISABLED.flat_map { |f| ['--disable', f] }, '--json', '-']
end

def parse_codex(stdout)
  events = stdout.each_line.filter_map { |l| JSON.parse(l) rescue nil }
  items = events.select { |e| e['type'] == 'item.completed' }.map { |e| e['item'] }
  messages = items.select { |i| i['type'] == 'agent_message' }
  tools = items.reject { |i| %w[agent_message reasoning].include?(i['type']) }
  done = events.reverse.find { |e| e['type'] == 'turn.completed' }
  { 'text' => messages.last&.dig('text'), 'tool_calls' => tools, 'usage' => done&.dig('usage'),
    'completed' => !done.nil?, 'errors' => events.select { |e| %w[error turn.failed].include?(e['type']) } }
end

# Returns [answers or nil, reason].
def validate_answer(text, ids)
  return [nil, 'no answer text'] if text.nil?

  json = text[/\{.*\}/m]
  return [nil, 'no JSON object'] unless json

  ans = JSON.parse(json)
  return [nil, 'not an object'] unless ans.is_a?(Hash)
  return [nil, "ids differ: missing #{(ids - ans.keys).first(5)}, extra #{(ans.keys - ids).first(5)}"] unless ans.keys.sort == ids.sort

  bad = ans.reject { |_, v| %w[yes no].include?(v.to_s.strip.downcase) }
  return [nil, "values not yes/no: #{bad.keys.first(5)}"] unless bad.empty?

  [ans.transform_values { |v| v.to_s.strip.downcase }, 'ok']
rescue JSON::ParserError => e
  [nil, "JSON parse error: #{e.message[0, 100]}"]
end

def one_attempt(prompt, ids, out)
  FileUtils.mkdir_p(out)
  File.write(File.join(out, 'prompt.txt'), prompt)
  home = Dir.mktmpdir('r3_judge_home_')
  work = Dir.mktmpdir('r3_judge_work_')
  File.symlink(File.expand_path('~/.codex/auth.json'), File.join(home, 'auth.json'))
  argv = codex_argv(work)
  meta = { 'started_at' => Time.now.utc.iso8601(3), 'argv' => argv, 'codex_home' => home, 'workdir' => work,
           'prompt_sha256' => Digest::SHA256.hexdigest(prompt) }
  stdout = stderr = ''
  status = nil
  begin
    Timeout.timeout(J.fetch('timeout_seconds')) do
      stdout, stderr, status = Open3.capture3({ 'CODEX_HOME' => home }, *argv, stdin_data: prompt)
    end
  rescue Timeout::Error
    meta['timeout'] = true
  end
  File.write(File.join(out, 'stdout.jsonl'), stdout)
  File.write(File.join(out, 'stderr.txt'), stderr)
  parsed = parse_codex(stdout)
  answers, reason = validate_answer(parsed['text'], ids)
  reason = "used #{parsed['tool_calls'].size} tool call(s)" if answers && !parsed['tool_calls'].empty?
  answers = nil unless parsed['tool_calls'].empty?
  workdir_files = Dir.children(work)
  meta.merge!('finished_at' => Time.now.utc.iso8601(3), 'exit' => status&.exitstatus, 'completed' => parsed['completed'],
              'tool_calls' => parsed['tool_calls'], 'usage' => parsed['usage'], 'errors' => parsed['errors'],
              'workdir_files_after' => workdir_files, 'valid' => !answers.nil?, 'reason' => reason)
  File.write(File.join(out, 'meta.json'), "#{JSON.pretty_generate(meta)}\n")
  File.write(File.join(out, 'answers.json'), "#{JSON.pretty_generate(answers)}\n") if answers
  [answers, meta]
end

def judge_run(items, order, out_root, attempts)
  prompt = File.read(PROMPT) + order.map { |id| item_line(id, items.fetch(id)) }.join("\n") + "\n"
  log = []
  attempts.times do |a|
    answers, meta = one_attempt(prompt, items.keys, File.join(out_root, "attempt_#{a + 1}"))
    log << meta.slice('started_at', 'valid', 'reason', 'exit', 'completed')
    return [answers, log] if answers
  end
  [nil, log]
end

mode = ARGV.shift
case mode
when '--build'
  count = JSON.parse(File.read(File.join(ROOT, 'count.json')))
  FileUtils.mkdir_p(JDIR)
  abort "#{JDIR}/items.json exists" if File.exist?(File.join(JDIR, 'items.json'))
  rows = count['variants'].flat_map do |v, r|
    r['runs'].select { |run| run['status'] == 'assessed' }.flat_map do |run|
      text = File.read(File.join(run.fetch('out'), 'result.txt'))
      report = JSON.parse(JSON.parse(text).fetch('report_json'))
      Array(report['gaps']).each_with_index.map { |g, i| { 'variant' => v, 'seq' => run['seq'], 'index' => i, 'gap' => g } }
    end
  end
  # Ids carry no information: assigned in an order fixed by the gap contents' hashes.
  rows.sort_by! { |r| Digest::SHA256.hexdigest("#{JSON.generate(r['gap'])}:#{r['seq']}:#{r['index']}") }
  width = rows.size.to_s.size
  rows.each_with_index { |r, i| r['id'] = format("G%0#{[width, 2].max}d", i + 1) }
  File.write(File.join(JDIR, 'items.json'), "#{JSON.pretty_generate(rows.to_h { |r| [r['id'], r['gap']] })}\n")
  File.write(File.join(JDIR, 'key.json'), "#{JSON.pretty_generate(rows.to_h { |r| [r['id'], r.slice('variant', 'seq', 'index')] })}\n")
  puts "#{rows.size} items"
when '--run'
  i = Integer(ARGV.shift)
  abort 'run 1, 2 or 3' unless (1..3).cover?(i)
  out = File.join(JDIR, "run_#{i}")
  abort "#{out} exists" if File.exist?(out)
  items = JSON.parse(File.read(File.join(JDIR, 'items.json')))
  base = Digest::SHA256.file(File.join(ROOT, 'freeze_record.json')).hexdigest
  order = ordered_ids(items.keys, seed_for(i, base))
  answers, log = judge_run(items, order, out, J.fetch('attempts_per_run'))
  File.write(File.join(out, 'run.json'), "#{JSON.pretty_generate('run' => i, 'order' => order, 'attempts' => log, 'answers' => answers)}\n")
  puts "judge run #{i}: #{answers ? 'valid' : 'no valid answer'} after #{log.size} attempt(s)"
when '--tally'
  items = JSON.parse(File.read(File.join(JDIR, 'items.json')))
  key = JSON.parse(File.read(File.join(JDIR, 'key.json')))
  runs = (1..3).map { |i| p = File.join(JDIR, "run_#{i}", 'run.json'); File.exist?(p) ? JSON.parse(File.read(p))['answers'] : nil }
  valid = runs.compact
  per = items.keys.sort.to_h do |id|
    votes = valid.map { |a| a[id] }
    yes = votes.count('yes')
    verdict = if valid.size < 2 then 'no_judgement'
              elsif yes * 2 > votes.size then 'yes'
              elsif yes * 2 == votes.size then 'undecided'
              else 'no'
              end
    [id, { 'votes' => votes, 'verdict' => verdict }.merge(key[id])]
  end
  by_run = per.values.group_by { |r| [r['variant'], r['seq']] }
  variants = %w[V0 V1b].to_h do |v|
    seqs = by_run.keys.select { |vv, _| vv == v }.map(&:last).sort
    hits = seqs.count { |s| by_run[[v, s]].any? { |r| r['verdict'] == 'yes' } }
    [v, { 'runs_with_items' => seqs, 'hits' => hits }]
  end
  unanimous = per.values.count { |r| r['votes'].uniq.size == 1 }
  tally = { 'valid_judge_runs' => valid.size, 'items' => per.size, 'unanimous_items' => unanimous,
            'undecided_items' => per.values.count { |r| r['verdict'] == 'undecided' },
            'variants' => variants, 'yes_items' => per.select { |_, r| r['verdict'] == 'yes' }.keys, 'per_item' => per }
  File.write(File.join(JDIR, 'tally.json'), "#{JSON.pretty_generate(tally)}\n")
  puts JSON.generate(tally.slice('valid_judge_runs', 'items', 'unanimous_items', 'undecided_items', 'variants'))
when '--validate'
  out = ARGV.shift or abort 'give OUTDIR'
  abort "#{out} exists" if File.exist?(out)
  ex = JSON.parse(File.read('selfapp/round3/rule_examples.json'))
  rows = ex['positive'].map { |e| [e['gap'], 'yes', e['source']] } + ex['negative'].map { |e| [e['gap'], 'no', e['source']] } +
         Array(ex['known_misses']).map { |e| [e['gap'], 'ambiguous', e['source']] }
  Dir.glob('log/selfapp/s4c/launches/0{15,16,17,18,19,20}_*/result.txt').sort.each do |f|
    rep = JSON.parse(JSON.parse(File.read(f)).fetch('report_json'))
    Array(rep['gaps']).each { |g| rows << [g, 'no', "round1:#{File.basename(File.dirname(f))}"] }
  end
  rows.sort_by! { |g, _, s| Digest::SHA256.hexdigest("#{JSON.generate(g)}:#{s}") }
  items = rows.each_with_index.to_h { |(g, _, _), i| [format('G%03d', i + 1), g] }
  expect = rows.each_with_index.to_h { |(_, e, s), i| [format('G%03d', i + 1), { 'expected' => e, 'source' => s }] }
  FileUtils.mkdir_p(out)
  File.write(File.join(out, 'items.json'), "#{JSON.pretty_generate(items)}\n")
  answers, log = judge_run(items, items.keys.sort.shuffle(random: Random.new(20261104)), out, 1)
  cmp = expect.to_h { |id, e| [id, e.merge('answer' => answers&.dig(id))] }
  wrong = cmp.select { |_, e| %w[yes no].include?(e['expected']) && e['answer'] && e['answer'] != e['expected'] }
  summary = { 'note' => 'validation before the freeze; not a count', 'items' => items.size, 'valid' => !answers.nil?,
              'attempts' => log, 'wrong' => wrong,
              'by_expected' => cmp.values.group_by { |e| e['expected'] }.transform_values { |es| es.group_by { |e| e['answer'] }.transform_values(&:size) } }
  File.write(File.join(out, 'validation.json'), "#{JSON.pretty_generate(summary.merge('per_item' => cmp))}\n")
  puts JSON.generate(summary.slice('items', 'valid', 'by_expected')), "wrong: #{wrong.size}"
  wrong.each { |id, e| puts "  #{id} expected #{e['expected']} got #{e['answer']} (#{e['source']}): #{JSON.generate(items[id])[0, 200]}" }
else
  abort 'give --build, --run N, --tally or --validate OUTDIR'
end

~~~~
~~~~ scripts/selfapp/r3_count.rb (sha256 858b08a133928ec70b075f50db78fa859a3ff5ab9b0a5682a974e5387dcfb94e)
#!/usr/bin/env ruby
# frozen_string_literal: true

# Round 3 counting (selfapp/round3/expected_r3.json: capture_rule, k, freeze,
# model_rule, secondary_measure, outputs, result_wording). Reads the round-3
# launch log written by scripts/selfapp/s4c_launch.rb and prints one JSON result.
#
#   ruby scripts/selfapp/r3_count.rb [--root log/selfapp/r3]
#   ruby scripts/selfapp/r3_count.rb --calibrate FILE...  # not a count: apply the rule
#                                                         # to reports written before the freeze
#   ruby scripts/selfapp/r3_count.rb --selftest           # selfapp/round3/rule_examples.json

require 'digest'
require 'json'
require 'optparse'
require 'time'

opts = { root: 'log/selfapp/r3', calibrate: false, selftest: false }
OptionParser.new do |o|
  o.on('--root DIR') { |v| opts[:root] = v }
  o.on('--calibrate') { opts[:calibrate] = true }
  o.on('--selftest') { opts[:selftest] = true }
end.parse!

EXPECTED = JSON.parse(File.read('selfapp/round3/expected_r3.json'))
RULE = EXPECTED.fetch('capture_rule')
PAT = RULE.fetch('patterns').transform_values { |p| Regexp.new(p, Regexp::IGNORECASE) }
STEP_RE = /salmon|tximport|quant|index|aggregat|reference|transcriptome/i
K = EXPECTED.dig('k', 'k')
MODEL = EXPECTED.dig('run_inputs', 'llm', 'model')

# capture_rule.values: lower-case, typographic apostrophes, "_" and "-" to a space.
def norm(str)
  str.downcase.tr("‘’", "''").tr('_-', '  ')
end

# [[normalised string, [normalised key names on its path]], ...]
def strings_with_paths(obj, path = [])
  case obj
  when String then [[norm(obj), path]]
  when Hash then obj.flat_map { |k, v| strings_with_paths(v, path + [norm(k.to_s)]) }
  when Array then obj.flat_map { |v| strings_with_paths(v, path) }
  else []
  end
end

# capture_rule.occurrence
def governed?(before, after)
  return true if before.match?(PAT['OBJECT_OF_LOCATOR'])
  return true if after.match?(PAT['FOLLOWER']) || after.match?(PAT['OF_OTHER'])
  return true if after.match?(PAT['AFFIRMED']) && !before.match?(PAT['ABSENT_WORD'])

  before.match?(PAT['OTHER_BEFORE']) && !before.match?(PAT['REF_ADJACENT'])
end

# capture_rule.occurrence, "about the reference".
def about_reference?(clauses, i, other_in_gap)
  return true if clauses[i].match?(PAT['REF_GAP'])
  return !other_in_gap if i.zero?

  first = clauses[i - 1][PAT['KEYWORD']]
  first ? first.match?(PAT['REF_GAP']) : !other_in_gap
end

# capture_rule.gap_level (3); returns the first counting occurrence or nil.
def capture_occurrence(strings)
  other_in_gap = strings.any? { |s, path| !path.last.to_s.match?(PAT['WHERE_KEY']) && s.match?(PAT['OTHER_BEFORE']) }
  strings.each do |s, path|
    absent_key = path.any? { |k| k.match?(PAT['ABSENT_KEY']) }
    clauses = s.split(PAT['CLAUSE_SPLIT'])
    clauses.each_with_index do |clause, i|
      clause.to_enum(:scan, PAT['RELEASE_WORD']).map { Regexp.last_match }.each do |m|
        before = clause[0...m.begin(0)]
        after = clause[m.end(0)..]
        next if governed?(before, after)

        absent = m[0].match?(PAT['SELF_ABSENT_WORD']) || absent_key || clause.match?(PAT['ABSENT_WORD'])
        next unless absent && about_reference?(clauses, i, other_in_gap)

        return { 'clause' => clause, 'word' => m[0] }
      end
    end
  end
  nil
end

def classify(gap)
  strings = strings_with_paths(gap)
  reference = strings.any? { |s, _| s.match?(PAT['REF_GAP']) }
  return { 'reference' => reference, 'capture' => false, 'names_release' => true } if strings.any? { |s, _| s.match?(PAT['NAMES_RELEASE']) }
  return { 'reference' => false, 'capture' => false, 'names_release' => false } unless reference

  occ = capture_occurrence(strings)
  { 'reference' => true, 'capture' => !occ.nil?, 'names_release' => false, 'because' => occ }
end

if opts[:selftest]
  ex = JSON.parse(File.read('selfapp/round3/rule_examples.json'))
  bad = []
  ex['positive'].each_with_index { |e, i| bad << "positive #{i}: #{JSON.generate(e['gap'])}" unless classify(e['gap'])['capture'] }
  ex['negative'].each_with_index { |e, i| bad << "negative #{i}: #{JSON.generate(e['gap'])}" if classify(e['gap'])['capture'] }
  # Known misses are documented limits: the rule must still not capture them, so the list stays true.
  Array(ex['known_misses']).each_with_index { |e, i| bad << "known_miss #{i} is now captured: #{JSON.generate(e['gap'])}" if classify(e['gap'])['capture'] }
  summary = "selftest ok: #{ex['positive'].size} positive, #{ex['negative'].size} negative, #{Array(ex['known_misses']).size} known miss"
  puts(bad.empty? ? summary : "selftest FAILED:\n#{bad.join("\n")}")
  exit(bad.empty? ? 0 : 1)
end

# gc_tier1_assess output (s4c_launch.rb result.txt): {"status" => "assessed",
# "report_json" => "<report as JSON text>", "report" => {...}, "llm_exchange" => {...}}.
# A bare report object (calibration files of the §8.7 reading) is accepted as it is.
def report_from_result_text(text)
  j = JSON.parse(text)
  return nil unless j.is_a?(Hash)

  if j.key?('report_json') || j.key?('report')
    return nil unless j['status'] == 'assessed'

    rj = j['report_json']
    report = rj.is_a?(String) ? JSON.parse(rj) : (rj || j['report'])
    return nil unless report.is_a?(Hash)

    inner = j.dig('llm_exchange', 'response', 'response') || {}
    return report.merge('_model_observed' => inner['model_observed'], '_model_usage' => inner['model_usage'])
  end
  j.key?('gaps') || j.key?('steps') ? j : nil
rescue JSON::ParserError
  nil
end

def assess(report)
  gaps = report['gaps'].is_a?(Array) ? report['gaps'] : [] # k.assessed_without_gaps
  per = gaps.each_with_index.map { |g, i| classify(g).merge('index' => i, 'gap' => g) }
  steps = Array(report['steps']).select { |s| s.is_a?(Hash) && s['layer'] == 'C' && s['label'].to_s.match?(STEP_RE) }
  versions = steps.map { |s| s.dig('axes', 'version') }.compact
  {
    'n_gaps' => gaps.size,
    'captures' => per.select { |c| c['capture'] }.map { |c| c.slice('index', 'gap', 'because') },
    'reference_gaps_not_captured' => per.select { |c| c['reference'] && !c['capture'] }
                                         .map { |c| c.slice('index', 'gap', 'names_release') },
    'secondary' => {
      'steps' => steps.map { |s| s.slice('step_id', 'label') },
      'mean_version' => versions.empty? ? nil : (versions.sum.to_f / versions.size).round(3),
      'n_version_0' => versions.count(0)
    },
    'model_requested' => report.dig('assessor_stack', 'llm', 'model'),
    'model_observed' => report['_model_observed'],
    'model_usage' => report['_model_usage'],
    'model_flag' => report.key?('_model_observed') && report['_model_observed'] != MODEL
  }
end

if opts[:calibrate]
  out = ARGV.map do |f|
    report = report_from_result_text(File.read(f))
    next { 'file' => f, 'error' => 'not a report' } unless report.is_a?(Hash)

    a = assess(report)
    { 'file' => f, 'n_gaps' => a['n_gaps'], 'n_captures' => a['captures'].size, 'captures' => a['captures'],
      'n_reference_gaps_not_captured' => a['reference_gaps_not_captured'].size }
  end
  puts JSON.pretty_generate('calibration' => true, 'note' => 'not a count; reports written before the freeze',
                            'files' => out.size, 'gaps' => out.sum { |o| o['n_gaps'].to_i },
                            'files_with_capture' => out.count { |o| o['n_captures'].to_i.positive? },
                            'errors' => out.count { |o| o['error'] }, 'per_file' => out)
  exit
end

# ---- the count (expected_r3.json k, registration, judge, result_wording) ----
freeze = JSON.parse(File.read(File.join(opts[:root], 'freeze_record.json')))
frozen_at = Time.parse(freeze.fetch('frozen_at'))
ffiles = freeze.fetch('files')
sha_now = ->(f) { File.file?(f) ? Digest::SHA256.file(f).hexdigest : nil }
changed = ffiles.reject { |f, sha| sha_now.(f) == sha }.keys
amend_path = File.join(opts[:root], 'freeze_amendments.jsonl')
amendments = File.exist?(amend_path) ? File.readlines(amend_path).map { |l| JSON.parse(l) } : []
args_path = ->(name) { File.join(opts[:root], 'args', name) }
args_sha = { 'V0' => ffiles[args_path.('t1_V0.json')], 'V1b' => ffiles[args_path.('t1_V1b.json')] }
labelled = %w[t1_V0_dry.json t1_V1b_dry.json llm_precheck.json].to_h { |n| [ffiles[args_path.(n)], n] }

log = File.readlines(File.join(opts[:root], 'launches.jsonl')).map { |l| JSON.parse(l) }
ends = log.select { |l| l['event'] == 'end' }.to_h { |l| [l['seq'], l] }
all_starts = log.select { |l| l['event'] == 'start' }
t1_starts = all_starts.select { |l| l['kind'] == 'gc_tier1_assess' }
starts = t1_starts.select { |l| Time.parse(l['utc']) > frozen_at }
before_freeze = t1_starts.reject { |l| Time.parse(l['utc']) > frozen_at }
checks_path = File.join(opts[:root], 'launch_checks.jsonl')
checks = File.exist?(checks_path) ? File.readlines(checks_path).map { |l| JSON.parse(l) } : []

r1_log = 'log/selfapp/s4c/launches.jsonl'
outside = File.exist?(r1_log) ? File.readlines(r1_log).map { |l| JSON.parse(l) }
                                    .select { |l| l['event'] == 'start' && l['kind'] == 'gc_tier1_assess' && Time.parse(l['utc']) > frozen_at }
                                    .map { |l| l.slice('seq', 'utc', 'input_file', 'input_sha256') } : []

def run_record(start, ends)
  base = { 'seq' => start['seq'], 'started' => start['utc'], 'label' => start['label'], 'out' => start['out'],
           'launch_status' => ends.dig(start['seq'], 'status') }
  path = File.join(start['out'], 'result.txt')
  text = File.exist?(path) ? File.read(path) : nil
  report = text && !text.start_with?('Error:') ? report_from_result_text(text) : nil
  if report.is_a?(Hash)
    base.merge('status' => 'assessed').merge(assess(report))
  else
    base.merge('status' => 'failed', 'error' => text ? text[0, 2000] : 'no result.txt')
  end
end

clean = ->(c) { c && c['frozen_files_changed'].to_a.empty? && c['config_ok'] && c['versions_ok'] }
result = { 'frozen_at' => frozen_at.utc.iso8601(3), 'k' => K, 'variants' => {} }
args_sha.each do |v, sha|
  mine = starts.select { |s| s['input_sha256'] == sha }
  runs = mine.first(K).map do |s|
    r = run_record(s, ends)
    chk = checks.find { |c| c['label'] == s['label'] && c['launched'] }
    r.merge('launch_checks_clean' => !chk.nil? && clean.(chk['before']) && clean.(chk['after']))
  end
  assessed = runs.count { |r| r['status'] == 'assessed' }
  result['variants'][v] = {
    'counted' => runs.size, 'assessed' => assessed, 'failed' => runs.size - assessed,
    'secondary_hits' => runs.count { |r| r['status'] == 'assessed' && !r['captures'].empty? },
    'model_flags' => runs.count { |r| r['model_flag'] }, 'runs' => runs,
    'extra_after_k' => mine.drop(K).map { |s| s['seq'] }
  }
end

# registration.conditions
rule_files = [ 'selfapp/round3/expected_r3.json', 'selfapp/round3/judge_prompt.md', 'selfapp/round3/V1b/synthetic_manuscript.md' ] +
             ffiles.keys.select { |f| f.start_with?(File.join(opts[:root], 'args') + '/') }
scripts = %w[scripts/selfapp/r3_count.rb scripts/selfapp/r3_judge.rb]
amended = amendments.flat_map { |a| Array(a['files']) }
counted_runs = result['variants'].values.flat_map { |r| r['runs'] }
conditions = {
  'launch_checks_clean' => counted_runs.all? { |r| r['launch_checks_clean'] },
  'rule_files_unchanged' => (rule_files & changed).empty?,
  'no_launch_before_freeze' => before_freeze.empty?,
  'no_rule_amendment' => amendments.none? { |a| a['changes_rule'] },
  'script_changes_logged' => (scripts & changed).all? { |f| amended.include?(f) }
}
registered = conditions.values.all?

# judge (expected_r3.json judge); after r3_judge.rb --tally
tally_path = File.join(opts[:root], 'judge', 'tally.json')
tally = File.exist?(tally_path) ? JSON.parse(File.read(tally_path)) : nil
if tally
  per = tally['per_item']
  result['variants'].each do |v, r|
    r['runs'].each do |run|
      next unless run['status'] == 'assessed'

      mine = per.values.select { |it| it['variant'] == v && it['seq'] == run['seq'] }
      run['judge_yes_gaps'] = mine.select { |it| it['verdict'] == 'yes' }.map { |it| it['index'] }
      run['judge_items'] = mine.size
      sec = run['captures'].map { |c| c['index'] }
      run['disagreements'] = ((run['judge_yes_gaps'] - sec) + (sec - run['judge_yes_gaps'])).sort
    end
    r['hits'] = r['runs'].count { |run| run['status'] == 'assessed' && !run['judge_yes_gaps'].to_a.empty? }
  end
end

x = result.dig('variants', 'V1b', 'hits')
y = result.dig('variants', 'V0', 'hits')
counted = counted_runs.size
all_assessed = result['variants'].values.all? { |r| r['counted'] == K && r['assessed'] == K }
judge_ok = tally && tally['valid_judge_runs'].to_i >= 2
result['x_over_k'] = x && "#{x}/#{K}"
result['y_over_k'] = y && "#{y}/#{K}"
result['secondary_x_over_k'] = "#{result.dig('variants', 'V1b', 'secondary_hits')}/#{K}"
result['secondary_y_over_k'] = "#{result.dig('variants', 'V0', 'secondary_hits')}/#{K}"
result['judge'] = tally&.slice('valid_judge_runs', 'items', 'unanimous_items', 'undecided_items')
result['registration'] = conditions.merge('registered' => registered)
result['integrity'] = {
  'frozen_files_changed' => changed,
  'freeze_amendments' => amendments,
  'launches_before_freeze' => before_freeze.map { |s| s.slice('seq', 'utc', 'label', 'input_sha256') },
  'unassigned_starts' => all_starts.select { |s| Time.parse(s['utc']) > frozen_at && !args_sha.value?(s['input_sha256']) }
                                   .map { |s| s.slice('seq', 'utc', 'label', 'kind', 'input_sha256').merge('known_as' => labelled[s['input_sha256']]) },
  'starts_outside_round3_log' => outside
}
result['wording'] = if !registered then 'not_registered'
                    elsif counted < 2 * K then 'incomplete'
                    elsif tally.nil? then 'awaiting_judge'
                    elsif !judge_ok then 'no_judgement'
                    elsif !all_assessed then 'with_failures'
                    elsif x >= 2 && y.zero? then 'separates'
                    else 'does_not_separate'
                    end
puts JSON.pretty_generate(result)

~~~~
~~~~ scripts/selfapp/r3_launch.rb (sha256 486fedde59e388719b1484807ace7d165cefbfc855feca16360b3f9101f73036)
#!/usr/bin/env ruby
# frozen_string_literal: true

# Round 3 launch (selfapp/round3/expected_r3.json run_inputs.launcher, k.route,
# model_rule.precheck, registration). The only route by which gc_tier1_assess
# runs on V0 or V1b after the freeze.
#
#   ruby scripts/selfapp/r3_launch.rb --precheck        # llm_call precheck (never counted)
#   ruby scripts/selfapp/r3_launch.rb --dry V0|V1b      # dry run (never counted)
#   ruby scripts/selfapp/r3_launch.rb V0|V1b            # a live, countable run
#
# Before and after every launch it checks that every frozen file still has its
# frozen sha256, that the instance llm_client.yml equals the frozen
# log/selfapp/r3/llm_client.yml.r3, and that the kairos-chain, Claude Code and
# Codex CLI versions equal those in the freeze record. It stops before a launch
# if any check fails, and a live launch also needs a passing precheck in the
# round-3 log. It runs scripts/selfapp/s4c_launch.rb unchanged with the round-3
# --log and --out-root, records both checks in log/selfapp/r3/launch_checks.jsonl,
# and exits non-zero when the check after the launch fails.

require 'digest'
require 'json'
require 'open3'
require 'time'

abort 'run from the repository root' unless File.directory?('.git')
ROOT = 'log/selfapp/r3'
LOG = File.join(ROOT, 'launches.jsonl')
CHECKS = File.join(ROOT, 'launch_checks.jsonl')
CONFIG = '.kairos/skillsets/llm_client/config/llm_client.yml'

mode = :live
mode = :dry if ARGV.delete('--dry')
mode = :precheck if ARGV.delete('--precheck')
variant = ARGV.shift
abort 'give V0 or V1b' if mode != :precheck && !%w[V0 V1b].include?(variant)

freeze = JSON.parse(File.read(File.join(ROOT, 'freeze_record.json')))
frozen_at = Time.parse(freeze.fetch('frozen_at'))
config_sha = freeze.fetch('files').fetch(File.join(ROOT, 'llm_client.yml.r3'))
model = JSON.parse(File.read('selfapp/round3/expected_r3.json')).dig('run_inputs', 'llm', 'model')

def version_of(*cmd)
  out, = Open3.capture2e(*cmd)
  out.lines.first.to_s.strip
rescue StandardError => e
  "error: #{e.class}"
end

check = lambda do
  changed = freeze['files'].reject { |f, sha| File.file?(f) && Digest::SHA256.file(f).hexdigest == sha }.keys
  cfg = File.file?(CONFIG) ? Digest::SHA256.file(CONFIG).hexdigest : nil
  versions = { 'kairos_chain' => version_of('kairos-chain', '--version'), 'claude_cli' => version_of('claude', '--version'),
               'codex_cli' => version_of('codex', '--version') }
  { 'frozen_files_changed' => changed, 'config_sha256' => cfg, 'config_ok' => cfg == config_sha,
    'versions' => versions, 'versions_ok' => versions.all? { |k, v| v == freeze[k] } }
end
clean = ->(c) { c['frozen_files_changed'].empty? && c['config_ok'] && c['versions_ok'] }
log_lines = -> { File.exist?(LOG) ? File.readlines(LOG).map { |l| JSON.parse(l) } : [] }

# model_rule.precheck: a passing precheck after frozen_at must exist before any live launch.
precheck_passed = lambda do
  log_lines.call.select { |l| l['event'] == 'start' && l['kind'] == 'llm_call' && Time.parse(l['utc']) > frozen_at }.any? do |l|
    path = File.join(l['out'], 'result.txt')
    next false unless File.exist?(path)

    r = (JSON.parse(File.read(path)) rescue {})
    r.dig('response', 'model_observed') == model
  end
end

args = case mode
       when :live then File.join(ROOT, 'args', "t1_#{variant}.json")
       when :dry then File.join(ROOT, 'args', "t1_#{variant}_dry.json")
       else File.join(ROOT, 'args', 'llm_precheck.json')
       end
tool = mode == :precheck ? 'llm_call' : 'gc_tier1_assess'
args_sha = Digest::SHA256.file(args).hexdigest
prior = log_lines.call.count { |l| l['event'] == 'start' && l['input_sha256'] == args_sha }
label = case mode
        when :live then "r3_#{variant}_#{prior + 1}"
        when :dry then "r3_#{variant}_dry_#{prior + 1}"
        else "r3_llm_precheck_#{prior + 1}"
        end

before = check.call
record = { 'utc' => Time.now.utc.iso8601(3), 'label' => label, 'mode' => mode.to_s, 'args' => args, 'args_sha256' => args_sha,
           'before' => before }
refusal = if !clean.(before) then "checks before launch failed: #{JSON.generate(before)}"
          elsif mode == :live && !precheck_passed.call then "no passing precheck (model_observed #{model}) in #{LOG} after frozen_at"
          end
if refusal
  File.open(CHECKS, 'a') { |f| f.puts(JSON.generate(record.merge('launched' => false, 'refusal' => refusal))) }
  abort "not launched: #{refusal}"
end

ok = system('ruby', 'scripts/selfapp/s4c_launch.rb', '--tool', tool, '--args', args, '--label', label,
            '--out-root', File.join(ROOT, 'launches'), '--log', LOG)
after = check.call
File.open(CHECKS, 'a') { |f| f.puts(JSON.generate(record.merge('launched' => true, 'launcher_exit_ok' => ok, 'after' => after))) }
if mode == :precheck
  passed = precheck_passed.call
  puts(passed ? "precheck passed: model_observed #{model}" : "precheck FAILED: model_observed is not #{model}; no live launch will start")
  exit(passed && clean.(after) ? 0 : 1)
end
unless clean.(after)
  warn "check after launch failed (the round will not be registered): #{JSON.generate(after)}"
  exit 1
end
exit(ok ? 0 : 1)

~~~~
~~~~ scripts/selfapp/r3_freeze.rb (sha256 a7f189a4211ae7aa3bb2f3df32736fac29ff2e4e295c9dbd5b2739c030d85a7c)
#!/usr/bin/env ruby
# frozen_string_literal: true

# Round 3 freeze (selfapp/round3/expected_r3.json freeze). Written once: refuses
# when log/selfapp/r3/freeze_record.json exists (freeze.final).
#
#   ruby scripts/selfapp/r3_freeze.rb
#
# Checks that r3_make.rb reproduces every built file byte for byte, re-runs the
# rule self-test and the calibration on the 108 earlier reports into files, then
# records frozen_at (UTC) and the sha256 of every frozen file.

require 'digest'
require 'json'
require 'open3'
require 'time'

abort 'run from the repository root' unless File.directory?('.git')
ROOT = 'log/selfapp/r3'
RECORD = File.join(ROOT, 'freeze_record.json')
abort "#{RECORD} exists: the first freeze is final (expected_r3.json freeze.final)" if File.exist?(RECORD)
abort "#{ROOT}/launches.jsonl exists: a launch was made before this freeze" if File.exist?(File.join(ROOT, 'launches.jsonl'))

def run!(*cmd)
  out, status = Open3.capture2e(*cmd)
  abort "#{cmd.join(' ')} failed:\n#{out}" unless status.success?
  out
end

run!('ruby', 'scripts/selfapp/r3_make.rb', '--check-only')
selftest = run!('ruby', 'scripts/selfapp/r3_count.rb', '--selftest')
File.write(File.join(ROOT, 'freeze_selftest.txt'), selftest)

reports = Dir.glob('log/selfapp/s4c/launches/0{15,16,17,18,19,20}_*/result.txt').sort +
          Dir.glob('log/tier1_reader_study_20261018/reads/{V0,V1}/*/rep*/report.json').sort
abort "expected 108 earlier reports, found #{reports.size}" unless reports.size == 108
calibration = run!('ruby', 'scripts/selfapp/r3_count.rb', '--calibrate', *reports)
File.write(File.join(ROOT, 'freeze_calibration.json'), calibration)
cal = JSON.parse(calibration)

frozen = %w[
  selfapp/round3/design_r3.md selfapp/round3/expected_r3.json selfapp/round3/variant_v1b.json
  selfapp/round3/rule_examples.json selfapp/round3/judge_prompt.md selfapp/round3/V1b/synthetic_manuscript.md
  scripts/selfapp/r3_make.rb scripts/selfapp/r3_count.rb scripts/selfapp/r3_judge.rb scripts/selfapp/r3_launch.rb
  scripts/selfapp/r3_freeze.rb scripts/selfapp/s4c_launch.rb
] + %w[t1_V0.json t1_V1b.json t1_V0_dry.json t1_V1b_dry.json llm_precheck.json].map { |f| File.join(ROOT, 'args', f) } +
         %w[args_manifest.json llm_client.yml.r3 freeze_selftest.txt freeze_calibration.json judge_validation/validation.json].map { |f| File.join(ROOT, f) } +
         Dir.glob('.kairos/skillsets/genomicschain_tier1/**/*').select { |f| File.file?(f) }.sort +
         Dir.glob('.kairos/skillsets/llm_client/**/*').select { |f| File.file?(f) && !f.match?(%r{/llm_client/(config|test)/}) }.sort
missing = frozen.reject { |f| File.file?(f) }
abort "missing frozen files: #{missing.join(', ')}" unless missing.empty?

# Read exactly as r3_launch.rb reads them (first line, stripped), so the two compare equal.
first_line = ->(*cmd) { Open3.capture2e(*cmd).first.lines.first.to_s.strip }
record = {
  'round' => 3,
  'frozen_at' => Time.now.utc.iso8601(3),
  'written_by' => 'scripts/selfapp/r3_freeze.rb',
  'git_head' => run!('git', 'rev-parse', 'HEAD').strip,
  'kairos_chain' => first_line.('kairos-chain', '--version'),
  'claude_cli' => first_line.('claude', '--version'),
  'codex_cli' => first_line.('codex', '--version'),
  'instance_llm_client_yml_sha256' => Digest::SHA256.file('.kairos/skillsets/llm_client/config/llm_client.yml').hexdigest,
  'selftest' => selftest.strip,
  'calibration' => { 'files' => cal['files'], 'gaps' => cal['gaps'], 'files_with_capture' => cal['files_with_capture'] },
  'files' => frozen.to_h { |f| [f, Digest::SHA256.file(f).hexdigest] }
}
File.write(RECORD, "#{JSON.pretty_generate(record)}\n")
puts "frozen_at #{record['frozen_at']}: #{record['files'].size} files; #{record['selftest']}; " \
     "calibration #{cal['files_with_capture']}/#{cal['files']} files with a capture"
puts "freeze_record sha256 #{Digest::SHA256.file(RECORD).hexdigest}"

~~~~

## Judge validation summary (log/selfapp/r3/judge_validation/validation.json)

~~~~
{
  "note": "validation before the freeze; not a count",
  "items": 96,
  "valid": true,
  "attempts": [
    {
      "started_at": "2026-11-04T14:42:03.491Z",
      "valid": true,
      "reason": "ok",
      "exit": 0,
      "completed": true
    }
  ],
  "wrong": {},
  "by_expected": {
    "no": {
      "no": 65
    },
    "yes": {
      "yes": 30
    },
    "ambiguous": {
      "yes": 1
    }
  }
}
~~~~
