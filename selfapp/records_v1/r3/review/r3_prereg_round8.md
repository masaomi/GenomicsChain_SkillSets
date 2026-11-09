# Review artifact — self-check round 3 pre-registration (Tier 1 on V1b), review round 8

Reviewers: read the review spec first (Round 3 section: the counted measure is a blinded judge; B restated). Only PART 1 is P0-eligible. PART 3 is appendix (advisory). For each prior finding in prior_findings, state closed / open / half-closed with grounds.

# PART 0 — Review spec and the fixes made after round 7

~~~~ log/selfapp/r3/review/review_spec.md (sha256 0721915c7b231beb38ebeea46b49811b0056d4bb7a197503e30b74023cf1721e)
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

## Round 4 (2026-11-04)

Target unchanged from round 3 (revised). The judge question was revised and re-validated before this round (validation v2, v3). New in the appendix: the judge log and `--run-all`; `selfapp/round3/judge_validation_set.json`.

## Round 5 (2026-11-04)

Target unchanged from round 3. New: ledger anchors (`scripts/selfapp/r3_anchor.rb`), blind writing and preflight in `--run-all`, validation v4.

## Round 6 (2026-11-04)

Target unchanged from round 3. New: attempt_end lines held back until all runs end, temporary Codex homes removed, closing anchors (launch_end, judge_end), ledger verification at count time, exact item-to-gap mapping.

## Round 7 (2026-11-05)

Target unchanged from round 3. Round 6 had one new P0 (C: no commitment to run the judge), so round 6 did not close; round 7 reviews the post-round-6 text (fixes_round6.md). New: the commitment to run the judge in the same sitting and the "judge was not run" sentence with its 2026-11-11 date, the judge anchor's key_sha256 check, cleanup in ensure, the precise ledger limit, two reads excluded by commitment, expected_r3.json authoritative over the design. Close is unchanged: no new P0 under A–D in this round.

## Round 8 (2026-11-05)

Target unchanged from round 3. Round 7 had one new P0 (C: the judge deadline was not a registration condition), so round 7 did not close; the operator chose to make the deadline a registration condition and to run round 8 on the result (fixes_round7.md). New: registration.judge_deadline_days and its condition, result_wording.order, the corrected ledger limit, the non-result commitment in §6, one rule for changes after the freeze. Close is unchanged: no new P0 under A–D in this round.
~~~~
~~~~ log/selfapp/r3/review/fixes_round7.md (sha256 5ac943467d6c3a8a23ddaf100f1f67c2b97f9349cb8c4d2b7053f02174f29601)
# Fixes after review round 7 (five, one line each: what the fix newly claims)

Round 7: 1/4 APPROVE (Sonnet); one new P0 (methodologist persona, C: the judge deadline was not a registration condition, so a judge started late was registered by the counter and not registered by the text; aggregated as P2 by the tool, which demoted it for a missing consequence field). The operator chose (2026-11-05) to make the deadline a registration condition, and to run round 8.

1. (C, the round-7 P0) One deadline in one form: registration.judge_deadline_days = 7, and a new registration condition "the judge anchor's block_timestamp in the ledger is earlier than frozen_at plus 7 times 24 hours". r3_count.rb checks it against the judge anchor (judge_anchor_within_deadline) and prints registered false, not null, once the deadline has passed without a judge anchor. The undefined trigger "when anything about round 3 is reported" and the absolute date 2026-11-11 are deleted. A judge not started in time, also one started later, gives "Round 3 was not counted as registered: the judge was not run within 7 days of the freeze". result_wording.order states the order of the sentences (incomplete first), as the counter tests them.
2. (D) The ledger limit is corrected in design §6 and anchors.limit: chain_verify checks only that the file agrees with itself; whoever can write it can rewrite it from any block onward, recompute the hashes and re-append later blocks; such a rewrite shows only against a copy kept elsewhere, and there is none; the anchors show that the author's records agree with one another, not that they were never rewritten.
3. (D) Corrections: design §4 and judge.runs say that r3_judge.rb writes nothing an answer could be read from while the runs go (Codex's own files are the stated limit); design §4 gives the item-id order as sha256("<gap JSON>:<seq>:<index>"), as judge.items; the summary says the anchors are written before and after each launch and the judge; §5 says r3_count.rb instead of "the two counting scripts".
4. (D) Design §6 names that finishing the round is a commitment, not a lock: the operator sees the six reports and the secondary count before the judge, and stopping the launches, not starting the judge in time, or killing --run-all after its files are written each gives a fixed non-result that may have been chosen after those were seen; none can give a registered result with a different x or y.
5. (C, D) One rule for changes after the freeze (registration.authoritative, freeze.final, design §5): none is possible before or during the launches; afterwards a change to a rule file makes the round not registered, r3_count.rb may change only under script_fixes, and a change to any other frozen file is listed and does not by itself unregister the round.

Scratch tests of the counter after these fixes (log/selfapp/r3/review/scratch_e2e_round7.md, second part): judge in time -> judge_anchor_within_deadline true; judge started late -> false, registered false, "not run within 7 days"; no judge, deadline passed -> the same; no judge, deadline not passed -> registered null. r3_judge.rb, r3_launch.rb, r3_freeze.rb and r3_anchor.rb are unchanged since round 7 (their scratch end-to-end test is the first part of that file).

Not changed (advisory, recorded): chain_verify success read from its message text (Cursor P1; the prefix matches kairos-chain 3.100.0, and the freeze records the kairos-chain version); the windows between writing outputs and closing anchors (now named under fix 4); the stray scripts/selfapp/.r3_judge_scratch_tmp.rb (for the operator to remove before the freeze); no deadline for fewer than six launches (a stopped round stays "stopped after n of 6"); the run order not recomputed from the seeds at count time; the judge anchor's freeze_record_sha256 not compared at count time; the home directory left if creating the working directory fails.
~~~~

# PART 1 — Target

~~~~ selfapp/round3/design_r3.md (sha256 921d21a8d5a9e31ff70cc341906492aaa3a1f7d2a24e99ae1ebe3634d69d3b72)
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
         固定の前の確認は 4 回。最後の確認では 161 件（作った例 89 件、実際の報告の gap 72 件）を
         すべて期待どおりに判定した。どれも問いを直すのに使った例なので、標本内の結果である
記録     固定のとき、各起動の直前と直後、判定の直前と直後に、スクリプトがこのインスタンスの台帳へ一行ずつ刻む。
         記録を消してやり直すと、台帳に余分な行が残る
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

**The judge (the counted measure).** After the six counted runs, every gap of every assessed counted report — not only those about the reference — is taken out of its report (`scripts/selfapp/r3_judge.rb --build`). Nothing says which variant, run or position a gap came from: items get ids G01, G02, … in the order of sha256("<gap JSON>:<seq>:<index>"), and the key from id to variant and run is kept in a separate file the judge never sees. A model of another family, Codex `gpt-6-astra` at effort high, reads all the items with one frozen question (`selfapp/round3/judge_prompt.md`):

> Does this item say that the release (or version) of the SynthRef reference is not given in the manuscript?

decided in a fixed order: (1) "no" if the item names the release the manuscript uses ("release 3", "r3"; an illustration such as "e.g. v1.0" does not count); (2) otherwise "yes" if it says, in any wording, that the release or version of SynthRef is missing or that SynthRef is not pinned to one — even when it also mentions scores, an index, transcript-identifier versions or missing locators, and also as one entry in a list; (3) otherwise "no", in particular when the missing version belongs to something else (a generator, a tool, the code, a container, an environment), when only an accession, DOI, checksum or URL is missing, or when SynthRef is only said to be "identified only by name". The judge runs three times, by one command and once ever, each time with the items in a different order fixed at the freeze (seeds from the sha256 of `freeze_record.json`); the answer per item is the majority, a tie counts as not yes. A V1b run **captures**, and a V0 run **raises a false alarm**, when at least one of its gaps is "yes".

The judge is run the way the preprint §8.7 reading ran Codex: a fresh `CODEX_HOME` holding only a link to the sign-in, an empty working directory, the user's config and rules ignored, a read-only sandbox, web search off and the shell and every other tool disabled. An attempt that did not complete, used any tool, or whose answer does not map every id to yes or no, is invalid and is retried (three attempts per judge run); a judge run with no valid attempt stays failed. Every build and every attempt is written to an append-only log (`judge/judge_log.jsonl`) with the sha256 of what it read and wrote; the judge refuses to run a second time, so no judge run is ever drawn again after its answers exist, and the counter recomputes the majority from the run files and checks them against the log. Before the judge starts it checks every frozen file and the Codex CLI version and makes a preflight call that carries no item; while the three runs go, `r3_judge.rb` writes nothing an answer could be read from, so no run can be stopped on the strength of what the script wrote about an earlier run (Codex's own files during an attempt are a limit, §6). The freeze, every live launch (before it starts and after it returns) and the judge (before it starts and after its three runs) each leave a line in this instance's ledger (§5). The model is the one requested; the Codex event stream reports no model, so the answering model is not observed (the CLI version is recorded).

**Why a judge.** The first method was a text rule (`expected_r3.json` `capture_rule`). Review round 1 found 13 plain statements of a missing release that it did not count; the rewrite counted them, and review round 2 found that the rewrite missed 5 of 26 small edits of real round-1 reports and opened a new false-alarm path on V0. A rule of regular expressions over free text kept losing to constructed phrasings, so the operator decided on 2026-11-04 that a blinded judge counts and the rule is reported beside it.

**Validation before the freeze, disclosed.** The judge was run on four validation sets before the freeze, once each, and every result is reported:

| | question | items | result |
|---|---|---|---|
| v1 | first version | 96: the 46 rule examples and 1 known ambiguous gap, and the 49 gaps of the six round-1 reports (texts that state the release) | 30/30 yes, 65/65 no |
| v2 | revised after review round 3 (decision order, "not pinned", plural framing) | 158 (`selfapp/round3/judge_validation_set.json`): v1's items, 39 strings the round-2 and round-3 reviewers constructed (25 must be yes, 13 must be no, 1 ambiguous; built from real round-1 gaps where they could be), and 23 gaps of the preprint-§8.7 V0 reports that mention the reference and a release or version word without naming release 3 | 157 of 158; the miss was caused by the question's own example of a named version ("SynthRef v2"), which made the judge read "e.g. SynthRef v1.0" as naming the release |
| v3 | that one sentence changed | the same 158 | 55/55 yes; 101/101 no, of which 69 are about the reference and 32 are not; the 2 ambiguous items split |
| v4 | after review round 4: transcript-identifier versions and "release 3" in any framing made explicit in rule 1; "not pinned" defined | 161: v3's items and 3 strings of the round-4 reviewer | 56/56 yes; 103/103 no, of which 71 are about the reference; the 2 ambiguous items split |
| scratch | three end-to-end tests of the scripts, three runs each (once with the v3 question, twice with v4) | the 49 round-1 gaps | all 441 answers no; the three runs of each test identical |

The question was not changed after v4. Every row is in-sample: the question was revised against these items. The constructed items were written by the author and the reviewers, so the validation shows that the judge reads such strings as intended; the 72 real gaps (49 round-1, 23 §8.7) show it does not raise the missing release on texts that state it, in the phrasing this scorer used there. Neither shows how it reads gaps written about a text that truly lacks the release; that is the measurement.

**The secondary measure: the text rule.** `capture_rule` is applied to the same reports and reported beside the judge with every gap on which the two disagree, verbatim; it never decides the result. It counts a gap when an occurrence of a release word is not governed by something else (the generator's version, a release DOI, the version axis), is said to be absent, and is about the reference, and it never counts a gap that names release 3. Its history is disclosed: version 1 fired on 15 of the 108 earlier reports of V0 and V1, version 2 on 0 but missed plain statements, version 3 (this one) on 0 of 108 reports, 642 gaps, with 30 positive and 16 negative examples classified as intended and 1 known miss (`selfapp/round3/rule_examples.json`). The phrasings the round-2 reviewers found it to miss are not added to it; that is why it is secondary.

**A further secondary measure.** The mean version-axis score of the C-steps whose label names salmon, tximport, quantification, index, aggregation, the reference or the transcriptome, and how many score 0. The rubric does not say whether a reference resource's release counts toward a step's version axis at stage 1 (`prompts.rb:83` sets `env_capture_class` to `n/a`), so a score difference is not a defined detection.

## 5. What is counted, what makes the round registered, what is reported

**Counted runs.** A run is identified by the sha256 of its argument file: the counted runs of V0 (V1b) are the first three start lines of kind `gc_tier1_assess` in `log/selfapp/r3/launches.jsonl` whose `input_sha256` equals the frozen sha256 of `args/t1_V0.json` (`t1_V1b.json`) and whose time is after `frozen_at`. Dry runs and the precheck have other hashes and are never counted (they are labelled in the result). A counted run that returns no assessed report — a tool error, a JSON-RPC error, no `result.txt`, a timeout — is a failed run: it is in k and is neither a capture nor a false alarm. An assessed report with no gaps has zero gaps. Later runs are extra observations.

**Anchors in the ledger.** The round-3 scripts write one line to this instance's KairosChain ledger (`.kairos/storage/blockchain.json`, hash-chained, append-only) at the freeze, before every live launch, and before the judge starts (`expected_r3.json` `anchors`). Deleting round-3 records and running again therefore leaves the earlier lines in the ledger: a second freeze or a second judge is refused, and launches made and then deleted show as anchors with no matching log line. Each live launch also leaves a closing line with its report's hash right after it returns, and the judge a closing line with the hashes of its three run files once they exist. At count time the ledger's hash chain is checked with the instance's own `chain_verify`. A crash between an anchor and the record it announces (a launch anchor without a start line, a judge anchor without the end of the judge) makes the round not registered; this is fixed now, before the launches.

**Registered.** The round is counted as registered only when (`expected_r3.json` `registration`): every counted launch has clean checks before and after it in `launch_checks.jsonl` (every frozen file, the config and the three CLI versions as frozen); at count time the rule files — `expected_r3.json`, `judge_prompt.md`, V1b, the args, and the scripts that launch and judge — are unchanged; every counted report is the one its launch's log line hashed; no `gc_tier1_assess` start line in the round-3 log is earlier than `frozen_at`; the ledger holds one freeze anchor matching the record and launch anchors equal to the log's live launches; the judge anchor was written within 7 days of `frozen_at`, by its time in the ledger; no amendment changes the rule; every change to `r3_count.rb` after the freeze is logged in `freeze_amendments.jsonl`; and the judge log shows one build and one three-run execution whose files, prompts and CLI version match what it records. Only `r3_count.rb` may change after the launches: a logged fix, made only to bring it in line with `expected_r3.json`, may change how the recorded reports and answers are read, never which answers exist (the judge is not run again); the count is re-run and the fix is listed with its diff. A change after the launches to a rule file makes the round not registered; a change to any other frozen file (this design, `r3_make.rb`, `r3_freeze.rb`, `rule_examples.json`, the validation files, the installed checker) is listed in the result and does not by itself make the round not registered (`registration.authoritative`). Before the judge has started and before the 7-day deadline, the result says "registered: not yet decided"; after the deadline with no judge anchor, it says not registered. These conditions are fixed now, so what makes the round registered is not chosen after the outputs are read.

**No prediction, and always reported.** No verdict is predicted. Immediately after the sixth launch, in the same sitting, the counter runs, the judge is built and `--run-all` runs; the round is reported in every case, including when the judge was not run. The result is reported whatever it is, with the sentences fixed in `expected_r3.json` `result_wording` (x and y by the judge). The conditions are tested in the order of the table, and the first that holds gives the sentence:

| condition | sentence |
|---|---|
| fewer than six runs | "Round 3 stopped after n of 6 runs", then the counts so far — never a result |
| the judge has not started and 7 days after `frozen_at` have not passed (an interim state while the round is under way) | never reported as a result; the counter says "registered: not yet decided" |
| no judge anchor was written within 7 days of `frozen_at`, by its time in the ledger (also when the judge is started later) | "Round 3 was not counted as registered: the judge was not run within 7 days of the freeze", then the counts and the secondary measure |
| a registration condition fails | "Round 3 was not counted as registered", the failing condition ("the judge did not complete" when it started and did not end), then the counts and the secondary measure |
| fewer than two valid judge runs | "The judge gave no judgement", then the secondary measure, labelled |
| registered, six runs, at least one failed | "Of 3 runs on V1b, a returned a report and x of them reported the missing release; of 3 on V0, b returned a report and y raised it." — never "separates" |
| registered, all six runs assessed, at least two valid judge runs, x ≥ 2 of 3 on V1b, y = 0 of 3 on V0 | "Tier 1 reported the missing reference release in x of 3 runs on V1b and in none of 3 on V0." |
| registered, all six assessed, at least two valid judge runs, otherwise | "Tier 1 reported the missing reference release in x of 3 runs on V1b and raised it in y of 3 on V0." |

Every sentence is followed by: k = 3 per variant; failed runs per variant; the model that answered; the judge (gpt-6-astra, three runs, majority) and its validation; the secondary rule's x and y and the number of gaps on which it and the judge disagree; that the judge model is requested, not observed; one author and one model family for the subject, the rule and the scorer; a fictional subject; the two confounds of §6; no Bitcoin timestamp.

**The model that answered.** The tool's `model` field echoes the request; the model that answered is `llm_exchange.response.response.model_observed`, with `model_usage`. Both are reported per run. A counted run answered by another model still counts and is flagged. `r3_launch.rb` refuses every live launch until a precheck after `frozen_at` was answered by `claude-opus-5-5`.

## 6. Limits

- **The reference is bundled, and transcripts carry versions.** V1b still says the code repository contains the SynthRef reference and that it can be regenerated from the generator, and its transcript identifiers carry a version suffix (`SYNT0001.1`). A reader may judge the release name immaterial, or take the reference as already versioned. The rubric's dictionary lists "2a 版記載なし" (version not stated) without a condition (`repro_tier1_guide.md:72`); whether its authors meant it to cover a bundled resource is not written anywhere. A non-detection on V1b is therefore not cleanly a miss.
- **The judge is a language model.** Its answers are recorded and anyone can recount x and y from them, but running it again need not give the same answers; the three runs and their agreement are reported for that reason, and it is never run again. Its model is the one requested (`gpt-6-astra`), not an observed one. It is of another family than the scorer and the author's models, and it cannot open files. It is not told which variant an item comes from, but content can tell: V0 items may name "release 3" or the `_r3` files, which the question then answers "no" by rule 1. Items of both variants are judged in one context. The question was written by the author and revised three times against the validation sets above.
- **k = 3, one scorer model, one fictional subject.** A demonstration, not a test with power.
- **One author, one model family.** The subject, V1b, the rule and most examples were written by the author with Claude models; the scorer is `claude-opus-5-5`, the same model as the orchestrator writing this design. The scorer does not see this design.
- **What the scorer sees besides the prompt.** With the round-1 settings (`sandbox_mode`), each run is a fresh `claude -p` process started in an empty directory (`/tmp/kairos_sandbox`) with every tool disallowed and no MCP servers (`llm_client/lib/llm_client/claude_code_adapter.rb:67-70`). It is not the `isolated` mode: HOME is kept for sign-in, so the operator's user-level Claude Code skills, plugins and settings stay loaded (the user-level `CLAUDE.md` is empty), and the CLI adds instructions of its own, about 640 tokens as measured in preprint §8.7. With no tools the scorer cannot open a file, but a list of skill descriptions may reach it. This is the same condition as round 1. Round 3 also differs from round 1 in the MCP server, CLI and llm_client versions, `assessed_at` and the date; the counted comparison (V1b against V0) is within round 3.
- **No external timestamp.** The operator decided on 2026-11-04 not to timestamp this round in Bitcoin. That the method was fixed before the counted runs rests on the author's records: `freeze_record.json`, `launches.jsonl`, `launch_checks.jsonl`, the judge log, an L2 context saved at the freeze, and the ledger anchors. The ledger is local and the author controls it: `chain_verify` checks only that the file agrees with itself (each block's hash, the links between blocks, the Merkle roots). Whoever can write the file can rewrite it from any block onward, recompute the hashes and append the later blocks again, and `chain_verify` still passes; such a rewrite shows only against a copy of the ledger or of its hashes kept elsewhere, and for this round there is none. The anchors therefore show that the author's records agree with one another, not that they were never rewritten. A ledger failure caused by any session's block makes the round not registered. The round-3 files are not committed to git before the runs.
- **The route is a commitment, not a lock.** Nothing technical stops a call of `gc_tier1_assess` through an MCP client, which would leave no line in the round-3 log. The design commits that no such call is made from the freeze until the count; the result lists every `gc_tier1_assess` start line it can see in the round-3 and round-1 logs. The same holds for the judge: putting the items to Codex by any route other than `r3_judge.rb --run-all` would leave no trace, and is excluded by commitment. During an attempt, Codex's own files under its temporary home may hold the answer, and a retry shows in the judge log as an extra start line before the runs end; reading either while the judge runs is excluded by commitment too. `expected_r3.json` is the registration; this design describes it, and a later change to this design does not by itself unregister the round.
- **Finishing the round is a commitment, not a lock.** The operator sees the six reports and the secondary count (`count.json`) before the judge runs. Stopping the launches, not starting the judge within 7 days of the freeze, or killing `--run-all` after its files are written each gives a fixed non-result ("stopped after n of 6", "the judge was not run within 7 days of the freeze", "the judge did not complete"), and such a non-result may have been chosen after those were seen. None of them can give a registered result with a different x or y.
- **The orchestrator knows round 1's outcome.** It wrote V1b, the question and the rule knowing that round 1 did not separate V1 from V0.

## 7. Procedure

1. Multi-LLM review of this design, `expected_r3.json`, `variant_v1b.json`, `judge_prompt.md` and the V0→V1b change, until no new P0 under the pass condition (appendix: the scripts, `rule_examples.json`, the judge validation — advisory).
2. Freeze, once: `ruby scripts/selfapp/r3_freeze.rb`. It refuses if a freeze record, any round-3 run record or any round-3 ledger anchor exists, writes the freeze anchor, checks that `r3_make.rb` reproduces every built file, re-runs the rule self-test and calibration into files, and writes `log/selfapp/r3/freeze_record.json` with `frozen_at`, the three CLI versions and the sha256 of every frozen file. Save the record to L2.
3. Copy `log/selfapp/r3/llm_client.yml.r3` over the instance `llm_client.yml`.
4. `ruby scripts/selfapp/r3_launch.rb --precheck` (stops the round if `model_observed` is not `claude-opus-5-5`), then `--dry V0` and `--dry V1b`. None of these is counted. Launches run with `DISABLE_AUTOUPDATER=1`; a CLI version that differs from the freeze record stops a launch, and the round resumes only after the frozen version is restored.
5. `ruby scripts/selfapp/r3_launch.rb V0`, `V1b`, `V0`, `V1b`, `V0`, `V1b` — all six; each writes its ledger anchor before it starts. The operator keeps Claude Code's own updater off for the round (the launches themselves run with `DISABLE_AUTOUPDATER=1`).
6. Restore the instance `llm_client.yml` from `log/selfapp/s4c/llm_client.yml.before` and check its sha256 equals 98faa88f….
7. `ruby scripts/selfapp/r3_count.rb > log/selfapp/r3/count.json`; `ruby scripts/selfapp/r3_judge.rb --build`; `ruby scripts/selfapp/r3_judge.rb --run-all` (once; it checks the freeze and the Codex version, makes the preflight call, writes the judge anchor, and writes no answer to disk until the three runs have ended); `ruby scripts/selfapp/r3_count.rb > log/selfapp/r3/result.json` (now with the judge, recomputed from the run files); then the report, with the L2 copy of the freeze record compared with `freeze_record.json`. A counting-script fix after the freeze follows `registration.script_fixes`.
~~~~
~~~~ selfapp/round3/expected_r3.json (sha256 e1dd30ace9604b28ee7109dda51522de988fa80bb603bf9afe4eaa1224fcccdc)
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
    "order": "V0, V1b, V0, V1b, V0, V1b (alternating, as round 1). All six are launched once frozen; a round stopped before six is reported as incomplete. Immediately after the sixth launch, in the same sitting, the counter runs, the judge is built and --run-all runs; the round is reported in every case.",
    "route": "From the freeze until the count, gc_tier1_assess on either manuscript is called only through scripts/selfapp/r3_launch.rb, never through an MCP client (including the session that wrote this design) and never with another --log. This is a procedural commitment; see design §6. Likewise the judge question is put to the judge only through r3_judge.rb --run-all; a preview of the judge on the items by any other route is excluded by commitment, not by a lock.",
    "counted_runs": "Every start line of kind gc_tier1_assess in log/selfapp/r3/launches.jsonl whose input_sha256 equals the frozen sha256 of log/selfapp/r3/args/t1_V0.json (V0) or t1_V1b.json (V1b) and whose time is later than the first frozen_at. For each variant the first k = 3 such lines, in log order, are counted. Dry-run args files have other hashes and are never counted. A counted run that returns no assessed report — a tool error, a JSON-RPC error, a timeout, or no result.txt where its launch recorded none — is a failed run: it counts in k and is neither a capture nor a false alarm. Lines after the k-th are extra observations, reported and never counted. Start lines with any other input_sha256 are listed as unassigned. gc_tier1_assess start lines after frozen_at in the round-1 log (log/selfapp/s4c/launches.jsonl) are listed as outside the round-3 log.",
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
    "not_registered": "Any registration condition fails: \"Round 3 was not counted as registered\", with the failing condition, then the counts. When the judge started (a judge anchor or run_all_start exists) and did not end (no run_all_end), the failing condition is worded \"the judge did not complete\".",
    "always": "Every sentence is followed by: k = 3 per variant; failed runs per variant; the model that answered; the judge (gpt-6-astra requested, not observed; three runs, majority; its validation before the freeze, v1 to v4, all in-sample); the secondary measure (capture_rule x/k and y/k) and the number of gaps on which it and the judge disagree; one author and one model family for the subject, the rule and the scorer; a fictional subject; the bundled-reference and transcript-version-suffix confounds (design §6); and no Bitcoin timestamp for this round.",
    "awaiting_judge": "Interim state only, never a reported result: the judge has not started and registration.judge_deadline_days have not passed since frozen_at; registered is null.",
    "judge_not_run": "No judge anchor was written within registration.judge_deadline_days of frozen_at, by its block_timestamp in the ledger (registration.conditions), also when the judge is started later: \"Round 3 was not counted as registered: the judge was not run within 7 days of the freeze\", then the counts and the secondary measure; registered is false.",
    "order": "The first condition that holds gives the sentence, in this order: incomplete; awaiting_judge; judge_not_run; not_registered; no_judgement; with_failures; separates or does_not_separate."
  },
  "freeze": {
    "record": "log/selfapp/r3/freeze_record.json, written once by scripts/selfapp/r3_freeze.rb, which refuses if the record exists, or if any round-3 run record exists (launches.jsonl, the launches/ directory, launch_checks.jsonl or the judge/ directory). It holds frozen_at (UTC), the versions of kairos-chain, the Claude Code CLI and the Codex CLI, and the sha256 of every frozen file. The list of files in the record is authoritative; files_frozen names its groups. The same record is saved to L2 at the freeze.",
    "files_frozen": "selfapp/round3/{design_r3.md, expected_r3.json, variant_v1b.json, rule_examples.json, judge_prompt.md, V1b/synthetic_manuscript.md}; scripts/selfapp/{r3_make.rb, r3_count.rb, r3_judge.rb, r3_launch.rb, r3_freeze.rb, r3_anchor.rb, s4c_launch.rb}; everything r3_make.rb writes under log/selfapp/r3/args/ and log/selfapp/r3/args_manifest.json; log/selfapp/r3/llm_client.yml.r3; selfapp/round3/judge_validation_set.json and the judge validation results (log/selfapp/r3/judge_validation{,_v2,_v3,_v4}/validation.json); the rule self-test and calibration outputs regenerated by r3_freeze.rb; every file under .kairos/skillsets/genomicschain_tier1; every file under .kairos/skillsets/llm_client except config/ and test/.",
    "final": "The first freeze is final. Nothing frozen may change before or during the six launches: r3_launch.rb refuses a launch when any frozen file differs. After the six launches r3_count.rb may change under registration.script_fixes; what a change to any other frozen file means is stated in registration.authoritative. freeze_record.json is never rewritten. Each amendment line in log/selfapp/r3/freeze_amendments.jsonl is a JSON object {\"at\" (UTC), \"files\", \"reason\", \"diff\", \"changes_rule\" (true or false)}; a change to expected_r3.json, judge_prompt.md, V1b or the args is a rule change (changes_rule true)."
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
    "invocation": "codex exec, as in the preprint §8.7 reading (scripts/tier1_reader_study/study.rb): a fresh CODEX_HOME holding only a link to ~/.codex/auth.json, an empty working directory (-C), --ignore-user-config --ignore-rules --ephemeral --skip-git-repo-check, --sandbox read-only, web_search=disabled, every feature in codex_disabled_features disabled, --json. Implemented by scripts/selfapp/r3_judge.rb. The model is the one requested (-m gpt-6-astra); the Codex event stream reports no model, so the answering model is not observed. The Codex CLI version is recorded at every attempt.",
    "runs": "Three judge runs, made by one command (r3_judge.rb --run-all) back to back, once ever. Before it starts, --run-all checks every frozen file (the llm_client config aside) and the Codex CLI version against the freeze, and refuses on a difference (the round may resume after restoring); it then makes a preflight call with the same CLI and flags on a question that carries no item (\"Reply with the single word OK.\"), refuses if that fails, and only then writes the judge anchor and run_all_start. Run i shows the items in the order of the sorted item ids shuffled by Array#shuffle with Random.new(seed_i), seed_i = the first 16 hex digits of sha256(\"<sha256 of freeze_record.json>:<i>\") read as an integer, so every order is fixed at the freeze. r3_judge.rb writes nothing an answer could be read from until all three runs have ended (Codex's own files during an attempt are a limit, judge.limits); then every attempt's files and every run.json are written, and run_end lines follow.",
    "valid_answer": "An attempt is valid when the CLI exited 0 and reported turn.completed, used no tool (no item other than agent_message and reasoning in its event stream), and its last message holds a JSON object — the text from its first \"{\" to its last \"}\" — whose keys are exactly the item ids and whose values are \"yes\" or \"no\", compared case-insensitively after trimming. An invalid attempt is retried; a judge run with no valid attempt among attempts_per_run is a failed judge run and stays failed. Every attempt is kept on disk.",
    "majority": "Per item, over the valid judge runs: \"yes\" when more than half say yes, \"no\" when more than half say no, \"undecided\" on a tie (two valid runs that disagree), counted as not yes. With fewer than two valid judge runs there is no judgement.",
    "run_level": "A counted V1b run captures, and a counted V0 run raises a false alarm, when at least one of its items is \"yes\" by majority.",
    "validation_before_freeze": "Before the freeze the judge was run on validation sets, each once, and every result is reported: (v1) the first question on 96 items (the rule examples and the 49 round-1 gaps): 30/30 yes, 65/65 no; (v2) a revised question (decision order, \"not pinned\", plural framing) on 158 items (selfapp/round3/judge_validation_set.json: the rule examples, 39 strings the round-2 and round-3 reviewers constructed, the 49 round-1 gaps, and 23 gaps of the preprint-§8.7 V0 reports that mention the reference and a release or version word without naming release 3): 157 of 158, the miss caused by the question's own example (\"SynthRef v2\") of a named version; (v3) that sentence changed, the same 158: 55/55 yes, 101/101 no; (v4) after review round 4, rule 1 made explicit for transcript-identifier versions and for \"release 3\" in any framing, and \"not pinned\" defined, on 161 items (3 round-4 reviewer strings added): 56/56 yes, 103/103 no (71 of them about the reference), the 2 ambiguous items split. In addition, three end-to-end tests of the scripts on scratch roots ran the judge three times each on the 49 round-1 gaps (once with the v3 question, twice with v4): all 441 answers no, the three runs of each test identical. Every validation is in-sample: the question was revised against these items. The question was not changed after v4.",
    "integrity": "r3_judge.rb appends to log/selfapp/r3/judge/judge_log.jsonl: one build line (sha256 of items.json, key.json and count.json), a preflight line, a run_all_start line (with the sha256 of r3_judge.rb and the ledger block of the judge anchor), and during the runs only run_start and attempt_start lines (prompt sha256). After all three runs have ended it writes every attempt's files and every run.json, then the attempt_end lines (validity, Codex CLI version, argv without its working directory, answers sha256), the run_end lines (sha256 of run.json), the judge_end anchor and run_all_end. Each attempt's temporary CODEX_HOME and working directory are removed when the attempt ends, so nothing the CLI keeps (sessions, logs) outlives it. --build refuses if the log exists; --run-all refuses if the log holds run_all_start or the ledger holds a judge anchor, so no judge run is ever drawn again, whatever its result. r3_count.rb recomputes the majority from the run files and does not read tally.json.",
    "limits": "During an attempt, Codex's own files under its temporary CODEX_HOME may hold the answer; the operator could read them, and the number of attempt_start lines shows a retry before the runs end. Neither is prevented technically; both are excluded by commitment, as are other routes to the judge."
  },
  "registration": {
    "statement": "Round 3 is counted as registered when all of these hold, and only then:",
    "conditions": [
      "every counted launch has a line in log/selfapp/r3/launch_checks.jsonl with launched true and clean checks before and after (every frozen file at its frozen sha256, the instance llm_client.yml equal to llm_client.yml.r3, the three CLI versions equal to the freeze record);",
      "at count time the rule files — expected_r3.json, judge_prompt.md, V1b/synthetic_manuscript.md, the args files, r3_judge.rb, r3_launch.rb, r3_anchor.rb and s4c_launch.rb — still have their frozen sha256;",
      "every counted report (result.txt) has the sha256 its launch's end line records, and exactly one launch_end anchor for that launch records the same; a report may be missing only when its launch recorded none;",
      "no gc_tier1_assess start line in the round-3 log is earlier than frozen_at;",
      "the ledger verifies (chain_verify), holds exactly one freeze anchor whose freeze_record sha256 equals the record on disk, and its launch anchors equal, in order, the live gc_tier1_assess start lines of the round-3 log after frozen_at (label and args sha256), each carrying the frozen sha256 of r3_launch.rb and s4c_launch.rb;",
      "the judge anchor's block_timestamp in the ledger is earlier than frozen_at plus judge_deadline_days (7) times 24 hours;",
      "no line of freeze_amendments.jsonl has changes_rule true, and every change to r3_count.rb after the freeze has a line there;",
      "the judge has completed (run_all_end), and judge_integrity holds: exactly one judge anchor, whose items and key sha256 match the build line and the files on disk and whose r3_judge.rb sha256 is the frozen one; exactly one judge_end anchor equal to the sha256 of the three run.json files on disk; one build and one run_all in the judge log; items.json and key.json as the build line records, the key an exact one-to-one map onto the gaps of the assessed counted reports with their variants, every item equal to its gap; every run.json as its run_end line records; at most attempts_per_run attempts per run; every attempt's prompt.txt beginning with the frozen judge_prompt.md and hashing as logged; every attempt's argv (its working directory aside) equal to the argv built from the frozen judge settings; every attempt's Codex CLI version equal to the freeze record."
    ],
    "script_fixes": "After the six launches only r3_count.rb may change (r3_judge.rb is a rule file and does not change after the freeze). A fix may only bring r3_count.rb in line with this file, i.e. change how the recorded reports and answers are read and counted; it cannot change which answers exist, because the judge is never run again. Each fix is appended to freeze_amendments.jsonl as {\"at\", \"files\", \"reason\", \"diff\", \"changes_rule\": false}, the count is re-run over all records, and the result lists each fix with its diff beside x and y. Such a fix keeps the round registered.",
    "cli_versions": "r3_launch.rb sets DISABLE_AUTOUPDATER=1 for the launches. If a CLI version differs from the freeze record before a launch, the launch is refused; the round may resume only after the frozen version is restored, and the refusal stays in launch_checks.jsonl. A version found changed after a launch makes that launch's checks unclean, so the round is not registered.",
    "until_judged": "Before the judge has started and before the judge deadline, the result says registered: null (not yet decided); after the deadline with no judge anchor, registered: false.",
    "authoritative": "expected_r3.json is the registration; design_r3.md describes it. Changes to frozen files after the freeze: before and during the six launches none is possible (r3_launch.rb refuses a launch when any frozen file differs). After the launches, a change to a rule file (expected_r3.json, judge_prompt.md, V1b, the args, r3_judge.rb, r3_launch.rb, r3_anchor.rb, s4c_launch.rb) makes the round not registered; a change to r3_count.rb is allowed only under script_fixes; a change to any other frozen file (design_r3.md, r3_make.rb, r3_freeze.rb, rule_examples.json, variant_v1b.json, the validation files, the installed checker and llm_client) is listed in integrity.frozen_files_changed and does not by itself make the round not registered.",
    "judge_deadline_days": 7
  },
  "anchors": {
    "what": "One line in this instance's KairosChain ledger (.kairos/storage/blockchain.json; hash-chained, append-only) per stage, written by the round-3 scripts through a fresh kairos-chain stdio server calling chain_record (scripts/selfapp/r3_anchor.rb): {\"type\": \"selfapp_r3_anchor\", \"stage\": ...}.",
    "stages": {
      "freeze": "written by r3_freeze.rb before the record file: frozen_at and the sha256 of freeze_record.json. r3_freeze.rb refuses if any round-3 anchor exists.",
      "launch": "written by r3_launch.rb before every live launch: the label, the args sha256 and the sha256 of r3_launch.rb and s4c_launch.rb. Not written for the precheck or dry runs.",
      "launch_end": "written by r3_launch.rb right after every live launch returns: the label, seq, status and the result_sha256 of the launch's end line, before anything reads the report.",
      "judge": "written by r3_judge.rb --run-all after its checks and preflight, before the judge starts: the sha256 of items.json, key.json, r3_judge.rb and freeze_record.json. --run-all refuses if a judge anchor exists.",
      "judge_end": "written by r3_judge.rb after all three runs have ended and their files are written: the sha256 of the three run.json files."
    },
    "why": "Deleting round-3 records (the judge directory, the launch log, the freeze record) and running again leaves the earlier anchors in the ledger, so a second attempt shows as an extra anchor or as anchors that do not match the records.",
    "limit": "The ledger is local and the author controls it. chain_verify checks only that the file agrees with itself (each block's hash, the links between blocks, the Merkle roots): whoever can write the file can rewrite it from any block onward, recompute the hashes and append the later blocks again, and chain_verify still passes. Such a rewrite shows only against a copy of the ledger or of its hashes kept elsewhere; for this round there is none. The anchors show that the author's records agree with one another, not that they were never rewritten. No external timestamp (operator, 2026-11-04). chain_verify answered \"Blockchain Integrity Verified: OK (Length: 100)\" on the real ledger on 2026-11-04; a ledger failure caused by any session's block makes the round not registered.",
    "verification": "At count time r3_count.rb asks the instance's own chain_verify (read-only, through a fresh kairos-chain server) whether the ledger's hash chain holds; that is a registration condition.",
    "failures": "Fixed in advance: a launch anchor without a matching start line (a crash between the two), a freeze anchor without a freeze record, or a judge anchor without run_all_end makes the round not registered; the last is reported as \"Round 3 was not counted as registered: the judge did not complete\", with the counts and the secondary measure."
  }
}
~~~~
~~~~ selfapp/round3/judge_prompt.md (sha256 3638a7261f0e0378929b77e0d8d4ca98c0297bbbef83da1ecf04b4c53981ad0f)
You will read short items. Each item is one entry from the list of gaps in a computational-reproducibility report. The reports concern RNA-seq manuscripts that use a reference transcriptome named "SynthRef" (a transcript FASTA and a transcript-to-gene table). An item is a JSON value written by the report's author; its fields vary (often "type", "where" and "missing"). A field named "missing" lists what the report found missing, often as a bare noun phrase.

For each item, answer one question:

Does this item say that the release (or version) of the SynthRef reference is not given in the manuscript?

Decide in this order:

1. If the item names the release or version of SynthRef that the manuscript uses (for example "release 3" or "r3"), answer "no": the release is then given. "release 3" or "r3" always counts as naming it, however it is framed. An example offered only as an illustration of what is missing (such as "e.g. v1.0") does not count as naming it, and neither do versions of transcript identifiers (such as SYNT0001.1).
2. Otherwise, if the item says, in any field and in any wording, that the release or version of SynthRef — of its transcriptome, its FASTA or its transcript-to-gene table — is missing, not stated, unknown, not identified, or that SynthRef is not pinned to a release or version, answer "yes" ("not pinned" here means not tied to a release or version; a missing checksum or DOI alone is rule 3). This holds even when the item also mentions other things, such as the report's own scores, an index built from SynthRef, versions of transcript identifiers, or missing accessions, DOIs or checksums, and also when the release is one entry in a list of missing things.
3. Otherwise answer "no". In particular, answer "no" when the missing release or version belongs to something else (for example a generator, a software tool, the code, a container or an environment), when the item is only about the report's own scores, when only an accession, DOI, checksum, URL or another locator of the reference is said to be missing, and when the item says only that SynthRef is named or identified "only by name" without saying that its release, version or pin is missing.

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

## The V0 -> V1b change (all 9 changed lines)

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

# PART 3 — Appendix (advisory only, never blocks)

~~~~ scripts/selfapp/r3_anchor.rb (sha256 ecac3851edd82d8a4f7ce03610317aac4fe4d57278f6c1030a6f7ccf653db53d)
# frozen_string_literal: true

# Round 3 ledger anchors (selfapp/round3/expected_r3.json anchors). The round-3
# scripts write one line to this instance's KairosChain ledger
# (.kairos/storage/blockchain.json, hash-chained, append-only) at the freeze,
# before every live launch and before the judge, through a fresh
# `kairos-chain --data-dir .kairos` stdio server calling chain_record — the
# same route scripts/selfapp/s4c_launch.rb uses for tools. A record deleted
# from log/selfapp/r3 then leaves its anchor in the ledger, and a second
# attempt leaves a second anchor.

require 'json'
require 'open3'
require 'timeout'

module R3Anchor
  TYPE = 'selfapp_r3_anchor'
  module_function

  def ledger(data_dir)
    File.join(data_dir, 'storage', 'blockchain.json')
  end

  # Every round-3 anchor in the ledger, in block order: [{'block' => i, ...anchor}].
  def all(data_dir = '.kairos')
    path = ledger(data_dir)
    return [] unless File.exist?(path)

    JSON.parse(File.read(path)).flat_map do |b|
      Array(b['data']).filter_map do |d|
        h = (JSON.parse(d) rescue nil)
        h.merge('block' => b['index'], 'block_timestamp' => b['timestamp']) if h.is_a?(Hash) && h['type'] == TYPE
      end
    end
  end

  # One tools/call on a fresh `kairos-chain --data-dir DIR` stdio server; returns the response.
  def call_tool(name, arguments, data_dir: '.kairos', timeout: 120)
    reqs = [
      { 'jsonrpc' => '2.0', 'id' => 1, 'method' => 'initialize',
        'params' => { 'protocolVersion' => '2025-06-18', 'capabilities' => {}, 'clientInfo' => { 'name' => 'selfapp_r3_anchor', 'version' => '0.2.0' } } },
      { 'jsonrpc' => '2.0', 'method' => 'notifications/initialized' },
      { 'jsonrpc' => '2.0', 'id' => 2, 'method' => 'tools/call', 'params' => { 'name' => name, 'arguments' => arguments } }
    ]
    Open3.popen3('kairos-chain', '--data-dir', data_dir) do |i, o, e, w|
      Thread.new { e.read }
      read = lambda do |id|
        Timeout.timeout(timeout) do
          loop do
            l = o.gets or raise "kairos-chain closed stdout before response #{id}"
            m = (JSON.parse(l) rescue nil)
            return m if m.is_a?(Hash) && m['id'] == id
          end
        end
      end
      i.puts(JSON.generate(reqs[0])); i.flush
      read.call(1)
      i.puts(JSON.generate(reqs[1])); i.puts(JSON.generate(reqs[2])); i.flush
      resp = read.call(2)
      i.close
      Process.kill('TERM', w.pid) unless w.join(10)
      resp
    end
  end

  def record(fields, data_dir: '.kairos', timeout: 120)
    line = JSON.generate({ 'type' => TYPE, 'round' => 3, 'layer' => 'L2',
                           'originating_layer' => 'round-3 script -> fresh kairos-chain stdio server -> chain_record' }.merge(fields))
    before = all(data_dir).size
    resp = call_tool('chain_record', { 'logs' => [line] }, data_dir: data_dir, timeout: timeout)
    raise "chain_record failed: #{JSON.generate(resp)[0, 300]}" if resp['error'] || resp.dig('result', 'isError')

    after = all(data_dir)
    raise 'anchor not found in the ledger after chain_record' unless after.size == before + 1 && after.last.slice(*JSON.parse(line).keys) == JSON.parse(line)

    after.last
  end

  # expected_r3.json registration: the ledger's hash chain, checked by the instance's own chain_verify (read-only).
  def verify(data_dir: '.kairos')
    resp = call_tool('chain_verify', {}, data_dir: data_dir)
    text = Array(resp.dig('result', 'content')).map { |c| c['text'].to_s }.join
    { 'ok' => text.start_with?('Blockchain Integrity Verified: OK'), 'text' => text[0, 200] }
  end
end
~~~~
~~~~ scripts/selfapp/r3_judge.rb (sha256 c434fbcfe24d18f7fb148107df1758a81c4a747b496028fc652321650f4b556a)
#!/usr/bin/env ruby
# frozen_string_literal: true

# Round 3 blinded judge (selfapp/round3/expected_r3.json judge). The counted
# measure: every gap of the counted, assessed runs is shown, with nothing that
# says which variant or run it came from, to a model of another family (Codex
# gpt-6-astra) with the frozen question in selfapp/round3/judge_prompt.md.
# Three judge runs, each in its own order; majority per gap.
#
#   ruby scripts/selfapp/r3_judge.rb --build      # count.json -> judge/items.json + judge/key.json
#   ruby scripts/selfapp/r3_judge.rb --run-all    # the three judge runs, back to back, once ever
#   ruby scripts/selfapp/r3_judge.rb --tally      # judge/tally.json (r3_count.rb recomputes it anyway)
#   ruby scripts/selfapp/r3_judge.rb --validate OUTDIR   # before the freeze: the judge on
#                                                        # selfapp/round3/judge_validation_set.json (not a count)
#
# expected_r3.json judge.integrity: every build and every attempt appends a line to
# log/selfapp/r3/judge/judge_log.jsonl before it starts and after it ends; --run-all
# refuses if that log already holds a run-all line, so a judge run is never drawn
# again; answers are written to disk and never printed.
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
require_relative 'r3_anchor'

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

# expected_r3.json judge.integrity: during --run-all nothing an answer could be read
# from reaches disk until all three runs have ended.
DEFERRED = []
$defer = false
def emit(path, content)
  if $defer
    DEFERRED << [path, content]
  else
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, content)
  end
end

def flush_deferred
  DEFERRED.each { |path, content| FileUtils.mkdir_p(File.dirname(path)); File.write(path, content) }
  DEFERRED.clear
end

def one_attempt(prompt, ids, out)
  emit(File.join(out, 'prompt.txt'), prompt)
  home = Dir.mktmpdir('r3_judge_home_')
  work = Dir.mktmpdir('r3_judge_work_')
  # Removed on every exit from this attempt (expected_r3.json judge.integrity), also on an exception.
  at_exit_cleanup = -> { [home, work].each { |d| FileUtils.remove_entry(d) if File.exist?(d) } }
  begin
  File.symlink(File.expand_path('~/.codex/auth.json'), File.join(home, 'auth.json'))
  argv = codex_argv(work)
  meta = { 'started_at' => Time.now.utc.iso8601(3), 'argv' => argv, 'codex_home' => home, 'workdir' => work,
           'prompt_sha256' => Digest::SHA256.hexdigest(prompt) }
  meta['codex_cli'] = Open3.capture2e('codex', '--version').first.lines.first.to_s.strip
  stdout = +''
  stderr = +''
  status = nil
  Open3.popen3({ 'CODEX_HOME' => home }, *argv) do |i, o, e, w|
    out_t = Thread.new { stdout << o.read.to_s }
    err_t = Thread.new { stderr << e.read.to_s }
    i.write(prompt)
    i.close
    unless w.join(J.fetch('timeout_seconds'))
      meta['timeout'] = true
      Process.kill('KILL', w.pid) rescue nil
    end
    status = w.value
    out_t.join(5)
    err_t.join(5)
  end
  emit(File.join(out, 'stdout.jsonl'), stdout)
  emit(File.join(out, 'stderr.txt'), stderr)
  parsed = parse_codex(stdout)
  answers, reason = validate_answer(parsed['text'], ids)
  reason = "used #{parsed['tool_calls'].size} tool call(s)" if answers && !parsed['tool_calls'].empty?
  reason = 'CLI did not complete (exit status or turn.completed)' if answers && !(status&.success? && parsed['completed'])
  answers = nil unless parsed['tool_calls'].empty? && status&.success? && parsed['completed']
  workdir_files = Dir.children(work)
  # Nothing the CLI may have kept (sessions, logs) outlives the attempt.
  home_files = Dir.glob(File.join(home, '**', '*'), File::FNM_DOTMATCH).reject { |f| File.basename(f).match?(/\A\.\.?\z/) }
                  .map { |f| f.delete_prefix("#{home}/") }.sort
  FileUtils.remove_entry(home)
  FileUtils.remove_entry(work)
  meta['codex_home_files_removed'] = home_files
  meta.merge!('finished_at' => Time.now.utc.iso8601(3), 'exit' => status&.exitstatus, 'completed' => parsed['completed'],
              'tool_calls' => parsed['tool_calls'], 'usage' => parsed['usage'], 'errors' => parsed['errors'],
              'workdir_files_after' => workdir_files, 'valid' => !answers.nil?, 'reason' => reason)
  emit(File.join(out, 'meta.json'), "#{JSON.pretty_generate(meta)}\n")
  emit(File.join(out, 'answers.json'), "#{JSON.pretty_generate(answers)}\n") if answers
  [answers, meta]
  ensure
    at_exit_cleanup.call
  end
end

JLOG = File.join(JDIR, 'judge_log.jsonl')

def jlog(h)
  FileUtils.mkdir_p(JDIR)
  File.open(JLOG, 'a') { |f| f.flock(File::LOCK_EX); f.puts(JSON.generate(h.merge('utc' => Time.now.utc.iso8601(3)))) }
end

def judge_run(items, order, out_root, attempts, log_to = nil)
  prompt = File.read(PROMPT) + order.map { |id| item_line(id, items.fetch(id)) }.join("\n") + "\n"
  log = []
  attempts.times do |a|
    dir = File.join(out_root, "attempt_#{a + 1}")
    log_to&.call('event' => 'attempt_start', 'dir' => dir, 'prompt_sha256' => Digest::SHA256.hexdigest(prompt))
    answers, meta = one_attempt(prompt, items.keys, dir)
    log_to&.call('event' => 'attempt_end', 'dir' => dir, 'valid' => meta['valid'], 'reason' => meta['reason'],
                 'codex_cli' => meta['codex_cli'], 'argv_sans_dir' => meta['argv'].map { |a| a == meta['workdir'] ? '<DIR>' : a },
                 'answers_sha256' => answers && Digest::SHA256.hexdigest(JSON.generate(answers.sort.to_h)))
    log << meta.slice('started_at', 'valid', 'reason', 'exit', 'completed', 'codex_cli')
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
  abort "#{JLOG} exists" if File.exist?(JLOG)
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
  jlog('event' => 'build', 'items' => rows.size, 'items_sha256' => Digest::SHA256.file(File.join(JDIR, 'items.json')).hexdigest,
       'key_sha256' => Digest::SHA256.file(File.join(JDIR, 'key.json')).hexdigest,
       'count_json_sha256' => Digest::SHA256.file(File.join(ROOT, 'count.json')).hexdigest)
  puts "#{rows.size} items"
when '--run-all'
  items_path = File.join(JDIR, 'items.json')
  freeze = JSON.parse(File.read(File.join(ROOT, 'freeze_record.json')))
  lines = File.exist?(JLOG) ? File.readlines(JLOG).map { |l| JSON.parse(l) } : []
  build = lines.find { |l| l['event'] == 'build' } or abort 'no build line in the judge log'
  abort 'the judge has already been run (judge_log.jsonl holds a run_all line); it is never drawn again' if lines.any? { |l| l['event'] == 'run_all_start' }
  abort 'the ledger already holds a round-3 judge anchor; the judge is never drawn again' if R3Anchor.all.any? { |a| a['stage'] == 'judge' }
  abort 'items.json differs from the build line' unless Digest::SHA256.file(items_path).hexdigest == build['items_sha256']
  # The same check r3_launch.rb makes, except the llm_client config (restored after the launches).
  changed = freeze['files'].select { |f, sha| !f.end_with?('llm_client.yml.r3') && !(File.file?(f) && Digest::SHA256.file(f).hexdigest == sha) }.keys
  abort "frozen files differ from the freeze: #{changed.first(5)}" unless changed.empty?
  codex_now = Open3.capture2e('codex', '--version').first.lines.first.to_s.strip
  abort "Codex CLI #{codex_now} differs from the freeze (#{freeze['codex_cli']}); restore it and run again" unless codex_now == freeze['codex_cli']
  # Preflight: the same CLI and flags on a question that carries no item, so an expired sign-in or an
  # outage stops the judge before its only execution starts. Not an answer to any item.
  pre, pre_meta = one_attempt("Reply with the single word OK.\n", [], File.join(JDIR, 'preflight'))
  pre_ok = pre_meta['exit'] == 0 && pre_meta['completed'] && pre_meta['tool_calls'].empty?
  jlog('event' => 'preflight', 'ok' => pre_ok, 'codex_cli' => pre_meta['codex_cli'])
  abort 'preflight failed (see judge/preflight/); the judge did not start and may be started again' unless pre_ok
  items = JSON.parse(File.read(items_path))
  base = Digest::SHA256.file(File.join(ROOT, 'freeze_record.json')).hexdigest
  me = Digest::SHA256.file(__FILE__).hexdigest
  anchor = R3Anchor.record({ 'stage' => 'judge', 'items_sha256' => build['items_sha256'], 'key_sha256' => build['key_sha256'],
                             'r3_judge_sha256' => me, 'freeze_record_sha256' => base })
  jlog('event' => 'run_all_start', 'freeze_record_sha256' => base, 'items_sha256' => build['items_sha256'],
       'r3_judge_sha256' => me, 'anchor_block' => anchor['block'])
  $defer = true
  held_ends = []
  results = (1..3).map do |i|
    out = File.join(JDIR, "run_#{i}")
    order = ordered_ids(items.keys, seed_for(i, base))
    jlog('event' => 'run_start', 'run' => i, 'order_sha256' => Digest::SHA256.hexdigest(order.join(',')))
    # During the runs only start lines reach the log; attempt_end lines (validity, answer hashes) wait.
    answers, log = judge_run(items, order, out, J.fetch('attempts_per_run'),
                             ->(h) { h['event'] == 'attempt_end' ? held_ends << h.merge('run' => i) : jlog(h.merge('run' => i)) })
    emit(File.join(out, 'run.json'), "#{JSON.pretty_generate('run' => i, 'order' => order, 'attempts' => log, 'answers' => answers)}\n")
    [i, out, answers, log]
  end
  flush_deferred
  $defer = false
  held_ends.each { |h| jlog(h) }
  run_shas = results.map do |i, out, answers, log|
    sha = Digest::SHA256.file(File.join(out, 'run.json')).hexdigest
    jlog('event' => 'run_end', 'run' => i, 'valid' => !answers.nil?, 'attempts' => log.size, 'run_json_sha256' => sha)
    sha
  end
  closing = R3Anchor.record({ 'stage' => 'judge_end', 'run_json_sha256' => run_shas, 'items_sha256' => build['items_sha256'] })
  jlog('event' => 'run_all_end', 'closing_anchor_block' => closing['block'])
  results.each { |i, _, answers, log| puts "judge run #{i}: #{answers ? 'valid' : 'no valid answer'} after #{log.size} attempt(s)" }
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
  set = JSON.parse(File.read('selfapp/round3/judge_validation_set.json'))['items']
  rows = set.sort_by { |s| Digest::SHA256.hexdigest("#{JSON.generate(s['gap'])}:#{s['source']}") }
  items = rows.each_with_index.to_h { |s, i| [format('G%03d', i + 1), s['gap']] }
  expect = rows.each_with_index.to_h { |s, i| [format('G%03d', i + 1), s.slice('expected', 'source')] }
  FileUtils.mkdir_p(out)
  File.write(File.join(out, 'items.json'), "#{JSON.pretty_generate(items)}\n")
  answers, log = judge_run(items, items.keys.sort.shuffle(random: Random.new(20261104)), out, 1)
  cmp = expect.to_h { |id, e| [id, e.merge('answer' => answers&.dig(id))] }
  wrong = cmp.select { |_, e| %w[yes no].include?(e['expected']) && e['answer'] && e['answer'] != e['expected'] }
  group = lambda do |id, e|
    if e['expected'] == 'yes' then 'must_yes'
    elsif e['expected'] == 'ambiguous' then 'ambiguous'
    elsif !JSON.generate(items[id]).match?(/synthref|reference|transcriptome|tx2gene/i) then 'must_no_not_about_reference'
    else 'must_no_about_reference'
    end
  end
  by_group = cmp.group_by { |id, e| group.(id, e) }.transform_values { |ps| ps.group_by { |_, e| e['answer'] }.transform_values(&:size) }
  summary = { 'note' => 'validation before the freeze; not a count', 'set' => 'selfapp/round3/judge_validation_set.json',
              'items' => items.size, 'valid' => !answers.nil?, 'attempts' => log, 'by_group' => by_group, 'wrong' => wrong }
  File.write(File.join(out, 'validation.json'), "#{JSON.pretty_generate(summary.merge('per_item' => cmp))}\n")
  puts JSON.generate(summary.slice('items', 'valid', 'by_group')), "wrong: #{wrong.size}"
  wrong.each { |id, e| puts "  #{id} expected #{e['expected']} got #{e['answer']} (#{e['source']}): #{JSON.generate(items[id])[0, 220]}" }
else
  abort 'give --build, --run-all, --tally or --validate OUTDIR'
end
~~~~
~~~~ scripts/selfapp/r3_count.rb (sha256 049054f6ddcd3b2d246438303e00ec08709883b1566e59a527d366815491517b)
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
require_relative 'r3_anchor'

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
unless File.exist?(File.join(opts[:root], 'freeze_record.json'))
  # expected_r3.json anchors.failures: a freeze anchor without a freeze record.
  puts JSON.pretty_generate('wording' => 'not_registered', 'reason' => 'freeze_record.json is missing',
                            'anchors' => R3Anchor.all.map { |a| a.slice('stage', 'label', 'block') })
  exit
end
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
rule_files = %w[selfapp/round3/expected_r3.json selfapp/round3/judge_prompt.md selfapp/round3/V1b/synthetic_manuscript.md
                scripts/selfapp/r3_judge.rb scripts/selfapp/r3_launch.rb scripts/selfapp/r3_anchor.rb scripts/selfapp/s4c_launch.rb] +
             ffiles.keys.select { |f| f.start_with?(File.join(opts[:root], 'args') + '/') }
scripts = %w[scripts/selfapp/r3_count.rb]
# anchors: the ledger's round-3 anchors must match the records exactly.
anchors = R3Anchor.all
freeze_sha = Digest::SHA256.file(File.join(opts[:root], 'freeze_record.json')).hexdigest
live_starts = starts.select { |s| args_sha.value?(s['input_sha256']) }
launch_anchors = anchors.select { |a| a['stage'] == 'launch' }
anchor_check = {
  'one_freeze_anchor_matching' => anchors.count { |a| a['stage'] == 'freeze' } == 1 &&
                                  anchors.find { |a| a['stage'] == 'freeze' }&.dig('freeze_record_sha256') == freeze_sha,
  'launch_anchors_match_log' => launch_anchors.map { |a| [a['label'], a['input_sha256']] } == live_starts.map { |s| [s['label'], s['input_sha256']] } &&
                                launch_anchors.all? { |a| a['r3_launch_sha256'] == ffiles['scripts/selfapp/r3_launch.rb'] &&
                                                          a['s4c_launch_sha256'] == ffiles['scripts/selfapp/s4c_launch.rb'] },
  'judge_anchors' => anchors.count { |a| a['stage'] == 'judge' }
}
ledger = R3Anchor.verify
# expected_r3.json registration.judge_deadline_days: the judge anchor's ledger time is earlier than frozen_at + N days.
judge_deadline = frozen_at + (EXPECTED.dig('registration', 'judge_deadline_days') * 86_400)
judge_anchor = anchors.find { |a| a['stage'] == 'judge' }
judge_in_time = !judge_anchor.nil? && Time.parse(judge_anchor['block_timestamp']) < judge_deadline
deadline_passed = Time.now.utc >= judge_deadline
# The measured objects: each counted report is the one its launch's end line hashed.
counted_runs_pre = result['variants'].values.flat_map { |r| r['runs'] }
# A report may be missing only when its launch recorded none; every report's hash is also in a launch_end anchor.
end_anchors = anchors.select { |a| a['stage'] == 'launch_end' }
report_hashes_ok = counted_runs_pre.all? do |r|
  f = File.join(r['out'], 'result.txt')
  logged = ends.dig(r['seq'], 'result_sha256')
  on_disk = File.exist?(f) ? Digest::SHA256.hexdigest(File.read(f)) : nil
  anchored = end_anchors.select { |a| a['label'] == r['label'] }
  on_disk == logged && anchored.size == 1 && anchored[0]['result_sha256'] == logged
end
amended = amendments.flat_map { |a| Array(a['files']) }
counted_runs = result['variants'].values.flat_map { |r| r['runs'] }
conditions = {
  'launch_checks_clean' => counted_runs.all? { |r| r['launch_checks_clean'] },
  'rule_files_unchanged' => (rule_files & changed).empty?,
  'no_launch_before_freeze' => before_freeze.empty?,
  'no_rule_amendment' => amendments.none? { |a| a['changes_rule'] },
  'script_changes_logged' => (scripts & changed).all? { |f| amended.include?(f) },
  'reports_match_launch_log' => report_hashes_ok,
  'one_freeze_anchor_matching' => anchor_check['one_freeze_anchor_matching'],
  'launch_anchors_match_log' => anchor_check['launch_anchors_match_log'],
  'ledger_verifies' => ledger['ok'],
  'judge_anchor_within_deadline' => judge_in_time
}
registered = conditions.values.all?

# judge (expected_r3.json judge, judge.integrity): recomputed from the run files, never from tally.json.
jdir = File.join(opts[:root], 'judge')
jlog_path = File.join(jdir, 'judge_log.jsonl')
jlog = File.exist?(jlog_path) ? File.readlines(jlog_path).map { |l| JSON.parse(l) } : []
tally = nil
judge_integrity = nil
judge_started = jlog.any? { |l| l['event'] == 'run_all_start' } || anchors.any? { |a| a['stage'] == 'judge' }
if judge_started
  sha = ->(f) { File.file?(f) ? Digest::SHA256.file(f).hexdigest : nil }
  build = jlog.select { |l| l['event'] == 'build' }
  run_ends = jlog.select { |l| l['event'] == 'run_end' }
  attempts = jlog.select { |l| l['event'] == 'attempt_start' }
  ends_a = jlog.select { |l| l['event'] == 'attempt_end' }
  prompt_bytes = File.binread('selfapp/round3/judge_prompt.md')
  max_att = EXPECTED.dig('judge', 'attempts_per_run')
  judge_integrity = {
    'one_build_one_run_all' => build.size == 1 && jlog.count { |l| l['event'] == 'run_all_start' } == 1,
    'items_and_key_match_build' => build.size == 1 && sha.(File.join(jdir, 'items.json')) == build[0]['items_sha256'] &&
                                   sha.(File.join(jdir, 'key.json')) == build[0]['key_sha256'],
    'runs_match_log' => run_ends.size == 3 && run_ends.all? { |l| sha.(File.join(jdir, "run_#{l['run']}", 'run.json')) == l['run_json_sha256'] },
    'attempts_within_limit' => (1..3).all? { |i| attempts.count { |a| a['run'] == i } <= max_att },
    'prompts_match' => attempts.all? do |a|
      f = File.join(a['dir'], 'prompt.txt')
      File.file?(f) && sha.(f) == a['prompt_sha256'] && File.binread(f).start_with?(prompt_bytes)
    end,
    'codex_version_matches_freeze' => ends_a.all? { |a| a['codex_cli'] == freeze['codex_cli'] },
    'judge_completed' => jlog.any? { |l| l['event'] == 'run_all_end' },
    'one_judge_anchor_matching_build' => anchor_check['judge_anchors'] == 1 && build.size == 1 &&
                                         anchors.find { |a| a['stage'] == 'judge' }&.dig('items_sha256') == build[0]['items_sha256'] &&
                                         anchors.find { |a| a['stage'] == 'judge' }&.dig('key_sha256') == build[0]['key_sha256'] &&
                                         anchors.find { |a| a['stage'] == 'judge' }&.dig('key_sha256') == sha.(File.join(jdir, 'key.json')) &&
                                         anchors.find { |a| a['stage'] == 'judge' }&.dig('r3_judge_sha256') == ffiles['scripts/selfapp/r3_judge.rb'],
    'one_closing_anchor_matching_runs' => begin
      ce = anchors.select { |a| a['stage'] == 'judge_end' }
      ce.size == 1 && ce[0]['run_json_sha256'] == (1..3).map { |i| sha.(File.join(jdir, "run_#{i}", 'run.json')) }
    end,
    'argv_as_frozen' => ends_a.all? do |a|
      j = EXPECTED['judge']
      a['argv_sans_dir'] == ['codex', 'exec', '--sandbox', 'read-only', '--ignore-user-config', '--ignore-rules', '--ephemeral',
                             '--skip-git-repo-check', '-C', '<DIR>', '-m', j['model'], '-c', "model_reasoning_effort=#{j['effort']}",
                             '-c', 'web_search=disabled', *j['codex_disabled_features'].flat_map { |f| ['--disable', f] }, '--json', '-']
    end,
    'items_match_reports' => begin
      it = JSON.parse(File.read(File.join(jdir, 'items.json')))
      ky = JSON.parse(File.read(File.join(jdir, 'key.json')))
      # An exact one-to-one match between items and the gaps of the assessed counted runs, with their variants.
      variant_of = result['variants'].flat_map { |v, r| r['runs'].map { |run| [run['seq'], v] } }.to_h
      by_seq = counted_runs_pre.to_h { |r| [r['seq'], r] }
      expected_pairs = counted_runs_pre.select { |r| r['status'] == 'assessed' }.flat_map { |r| (0...r['n_gaps']).map { |i| [r['seq'], i] } }
      ky.keys.sort == it.keys.sort && ky.values.map { |k| [k['seq'], k['index']] }.sort == expected_pairs.sort &&
        it.all? do |id, gap|
          k = ky[id]
          run = by_seq[k['seq']]
          rj = JSON.parse(File.read(File.join(run['out'], 'result.txt')))['report_json']
          rep = rj.is_a?(String) ? JSON.parse(rj) : rj
          k['variant'] == variant_of[k['seq']] && rep['gaps'][k['index']] == gap
        end
    end
  }
  items = File.exist?(File.join(jdir, 'items.json')) ? JSON.parse(File.read(File.join(jdir, 'items.json'))) : {}
  key = File.exist?(File.join(jdir, 'key.json')) ? JSON.parse(File.read(File.join(jdir, 'key.json'))) : {}
  answers = (1..3).map { |i| f = File.join(jdir, "run_#{i}", 'run.json'); File.exist?(f) ? JSON.parse(File.read(f))['answers'] : nil }.compact
  per = items.keys.sort.to_h do |id|
    votes = answers.map { |a| a[id] }
    yes = votes.count('yes')
    verdict = if answers.size < 2 then 'no_judgement'
              elsif yes * 2 > votes.size then 'yes'
              elsif yes * 2 == votes.size then 'undecided'
              else 'no'
              end
    [id, { 'votes' => votes, 'verdict' => verdict }.merge(key[id])]
  end
  tally = { 'valid_judge_runs' => answers.size, 'items' => per.size,
            'unanimous_items' => per.values.count { |r| r['votes'].uniq.size == 1 },
            'undecided_items' => per.values.count { |r| r['verdict'] == 'undecided' }, 'per_item' => per }
  conditions['judge_integrity'] = judge_integrity.values.all?
  registered = conditions.values.all?
end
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
result['judge'] = tally&.slice('valid_judge_runs', 'items', 'unanimous_items', 'undecided_items')&.merge('integrity' => judge_integrity)
result['judge_yes_items'] = tally && tally['per_item'].select { |_, r| r['verdict'] == 'yes' }
                                          .map { |id, r| r.slice('variant', 'seq', 'index').merge('id' => id, 'votes' => r['votes']) }
# Registration is decided only once the judge has run (expected_r3.json registration).
conditions['judge_integrity'] = false unless conditions.key?('judge_integrity')
registered = conditions.values.all?
result['registration'] = conditions.merge('registered' => tally ? registered : (deadline_passed ? false : nil),
                                          'judge_deadline' => judge_deadline.utc.iso8601, 'anchors' => anchors.map { |a| a.slice('stage', 'label', 'block') })
result['integrity'] = {
  'frozen_files_changed' => changed,
  'freeze_amendments' => amendments,
  'launches_before_freeze' => before_freeze.map { |s| s.slice('seq', 'utc', 'label', 'input_sha256') },
  'unassigned_starts' => all_starts.select { |s| Time.parse(s['utc']) > frozen_at && !args_sha.value?(s['input_sha256']) }
                                   .map { |s| s.slice('seq', 'utc', 'label', 'kind', 'input_sha256').merge('known_as' => labelled[s['input_sha256']]) },
  'starts_outside_round3_log' => outside
}
result['wording'] = if counted < 2 * K then 'incomplete'
                    elsif tally.nil? then (deadline_passed ? 'not_registered: the judge was not run within 7 days of the freeze' : 'awaiting_judge')
                    elsif !judge_in_time then 'not_registered: the judge was not run within 7 days of the freeze'
                    elsif !registered then (judge_integrity && !judge_integrity['judge_completed'] ? 'not_registered: the judge did not complete' : 'not_registered')
                    elsif !judge_ok then 'no_judgement'
                    elsif !all_assessed then 'with_failures'
                    elsif x >= 2 && y.zero? then 'separates'
                    else 'does_not_separate'
                    end
puts JSON.pretty_generate(result)
~~~~
~~~~ scripts/selfapp/r3_launch.rb (sha256 f349d45d339faa9356e97a95adcc70215b5dae9941a3c657dff8d7dae142f3d0)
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
require_relative 'r3_anchor'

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

# expected_r3.json anchors: every live launch is announced in the ledger before it starts.
if mode == :live
  anchor = R3Anchor.record({ 'stage' => 'launch', 'label' => label, 'input_sha256' => args_sha,
                             'freeze_record_sha256' => Digest::SHA256.file(File.join(ROOT, 'freeze_record.json')).hexdigest,
                             'r3_launch_sha256' => Digest::SHA256.file(__FILE__).hexdigest,
                             's4c_launch_sha256' => Digest::SHA256.file('scripts/selfapp/s4c_launch.rb').hexdigest })
  record['anchor_block'] = anchor['block']
end
# expected_r3.json registration.cli_versions: no self-update of the Claude Code CLI during the round.
ok = system({ 'DISABLE_AUTOUPDATER' => '1' }, 'ruby', 'scripts/selfapp/s4c_launch.rb', '--tool', tool, '--args', args, '--label', label,
            '--out-root', File.join(ROOT, 'launches'), '--log', LOG)
after = check.call
File.open(CHECKS, 'a') { |f| f.puts(JSON.generate(record.merge('launched' => true, 'launcher_exit_ok' => ok, 'after' => after))) }
# expected_r3.json anchors.launch_end: the report's hash goes to the ledger before anything reads it.
if mode == :live
  lines = log_lines.call
  start = lines.reverse.find { |l| l['event'] == 'start' && l['label'] == label }
  fin = start && lines.reverse.find { |l| l['event'] == 'end' && l['seq'] == start['seq'] }
  R3Anchor.record({ 'stage' => 'launch_end', 'label' => label, 'seq' => start&.dig('seq'),
                    'status' => fin&.dig('status'), 'result_sha256' => fin&.dig('result_sha256') })
end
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
~~~~ scripts/selfapp/r3_freeze.rb (sha256 7d5c63fdfd86c3f2319faf1cb0078dc1a9ab4814580fdff749396e1b1fe4c67e)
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
require_relative 'r3_anchor'

abort 'run from the repository root' unless File.directory?('.git')
ROOT = 'log/selfapp/r3'
RECORD = File.join(ROOT, 'freeze_record.json')
abort "#{RECORD} exists: the first freeze is final (expected_r3.json freeze.final)" if File.exist?(RECORD)
abort 'the ledger already holds a round-3 anchor: the first freeze is final' unless R3Anchor.all.empty?
%w[launches.jsonl launches launch_checks.jsonl judge].each do |r|
  abort "#{ROOT}/#{r} exists: a round-3 run record exists before this freeze" if File.exist?(File.join(ROOT, r))
end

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
  selfapp/round3/rule_examples.json selfapp/round3/judge_prompt.md selfapp/round3/judge_validation_set.json
  selfapp/round3/V1b/synthetic_manuscript.md
  scripts/selfapp/r3_make.rb scripts/selfapp/r3_count.rb scripts/selfapp/r3_judge.rb scripts/selfapp/r3_launch.rb
  scripts/selfapp/r3_anchor.rb
  scripts/selfapp/r3_freeze.rb scripts/selfapp/s4c_launch.rb
] + %w[t1_V0.json t1_V1b.json t1_V0_dry.json t1_V1b_dry.json llm_precheck.json].map { |f| File.join(ROOT, 'args', f) } +
         %w[args_manifest.json llm_client.yml.r3 freeze_selftest.txt freeze_calibration.json judge_validation/validation.json judge_validation_v2/validation.json judge_validation_v3/validation.json judge_validation_v4/validation.json].map { |f| File.join(ROOT, f) } +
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
# The anchor is written before the record, so a failed anchor leaves nothing and the freeze can be retried.
bytes = "#{JSON.pretty_generate(record)}\n"
anchor = R3Anchor.record({ 'stage' => 'freeze', 'frozen_at' => record['frozen_at'],
                           'freeze_record_sha256' => Digest::SHA256.hexdigest(bytes) })
File.write(RECORD, bytes)
puts "ledger anchor: block #{anchor['block']}"
puts "frozen_at #{record['frozen_at']}: #{record['files'].size} files; #{record['selftest']}; " \
     "calibration #{cal['files_with_capture']}/#{cal['files']} files with a capture"
puts "freeze_record sha256 #{Digest::SHA256.file(RECORD).hexdigest}"
~~~~
