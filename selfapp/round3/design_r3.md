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
