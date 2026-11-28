# Extension E-2 of the Tier-1 reader study — the 21 set-ups on the text of version 1.1 (registered 2026-11-24, before any read)

**Status: registered 2026-11-24.** Drafted on 2026-11-21 by the orchestrating Claude Code session
(claude-opus-5-5) at the operator's request; frozen and completed for registration on 2026-11-24 by a
Claude Code session on the same model. E-2 is registered by the genomics-chain ledger record that
carries the SHA-256 of this file, of its five scripts and of its manifest (§7); this file cannot name
the block that records it, and the block number is given with the results. No read counted here is
made before that record.

## 人向けの要約

```
何をするか   すでに登録した 21 の読み手（10-18 の 17 ＋ 11-10 の E-1 の 4）が、論文 v1.1 の本文
             （P11）を各 3 回読む。計 63 回。読み手は 1 本の列で、1 回目を 21 人分、次に 2 回目、3 回目
何を読むか   P11 ＝ v1.1 の preprint.md に、10-18 と同じ「前後の空白を除くだけ」の変換をかけたもの。
             補遺（S1〜S3）は渡さない
いつ固めるか 2026-11-24 に、ほぼ確定した本文で一度だけ固めた（preprint.md 41f5c707…）。台帳に記録して
             から最初の読みを行う。他の読み手がまだ読んでいない 18 か所を含む（operator の判断、11-24）
変えないもの 10-18 の登録研究と E-1 の、指示文の組み立て・採点・手順・集計と、それらの結果すべて
既知の事情   P11 は 10-18 の P の約 2 倍の長さ（11-20 時点で 442,782 バイト。P は 214,722 バイト）。
             Cursor composer-2.5 は 11-20 に査読役として 145〜181 KB の入力で空の返答や
             「指摘なし」を返した。3 回とも失敗するかもしれないが、失敗も 3 回のうちに数え、
             やり直さず、読み手から外さない
報告の仕方   登録研究・E-1 の数字には混ぜず、「v1.1 本文についての日付つきの観察」として横に並べる
```

## 1. Why, and what this is not

The registered study (2026-10-18, `../PREREGISTRATION.md`, ledger block #72) and extension E-1
(2026-11-10, `../ext_fable52_20261110/EXTENSION_E1.md`) read P, the paper's text of 2026-10-18. The
text to be posted is version 1.1 (`docs/zenodo/genomicschain_tiers_preprint_v1.1/preprint.md`), which
has changed since and is about twice as long. E-2 records how the same 21 reader set-ups read that
text, with the same instrument. The operator asked for it on 2026-11-20 — 「v1.1のTier1 self readingを
実行してください。以前実行したのと同じように色々なモデルとeffort levelで試して良いです。」 — and chose,
of the two readings offered, 「①＋② の両方 (推奨)」, ② being these 63 reads, registered before the first
read and run once on the near-final text. On 2026-11-24 the operator decided to freeze the text as it
stood (「このまま凍結する (推奨)」) and to proceed (「E2ように凍結して、E2に進んでください。」).

E-2 is registered before its first read so that the document, the set-ups and the rules are fixed
before any result exists. It is not a re-run of the registered study or of E-1, and its results are
not pooled into their figures. It is not a search for a set-up that passes (at stage 1, R★ is
unreachable by construction), and no result changes the manuscript automatically.

Known before registration:

- **(a) Length.** On 2026-11-20 the paper's fixed reader read the version 1.1 text at 442,782 bytes
  after the transform, about twice the registered P (214,722 bytes). For scale only: the draft of
  2026-11-21 gave 446,589 bytes and a prompt of 451,401 bytes in an offline trial freeze that was
  discarded. The registered values are those of the freeze (§3).
- **(b) Cursor.** On 2026-11-20 Cursor `composer-2.5`, used as a review seat, returned an empty reply
  at 145 KB and at 171 KB, and "no findings" in 50 s at 181 KB. Its three reads of P11 may therefore
  fail. By the registered rule (§5 of the registration) a failed or invalid read counts in k and is not
  repeated. No set-up is dropped in advance, whatever the harness check (§4) shows.
- **(c) State of the text.** The frozen text includes passages no reader other than the drafting
  sessions has read: three sentences of §4.3 and two dated decisions in §9.3 added on 2026-11-24, and
  13 corrections made on 2026-11-23 after the falsifier pass on the round-2 fixes. §9.3 of the text says
  so. The numbers check comes after this freeze; any correction it makes leaves the posted text
  different from P11, and the report names P11 by its SHA-256.

## 2. What is fixed, and what differs

**Fixed — identical to the registered study:**

- **Instrument.** The prompt is built by the shipped package's own code path (`Prompts.system_for`
  for stage 1, `user_for`, `output_schema`; rubric v0.2.5, rubric_hash `4024d4d8…`) and flattened into
  one user turn by llm_client's CLI `build_prompt`, so all 21 set-ups receive the same bytes. The
  source block has the shape of P: `{kind: paper_text, ref: preprint.md, content, sha256}`.
- **Pre-commit values.** `assessed_at` = 2026-10-18 and `assessor_id` = `tier1_reader_study/0.1`, as
  registered. Neither is in the prompt; the date is a fixed label, not the date of the read (each
  read's times are in `record.json` and `runs.jsonl`).
- **Call paths and isolation.** `../study.rb` (`f9f8c23a…`), unchanged: the argv per family, the fresh
  working directory and home per read, `CLAUDE_CODE_MAX_OUTPUT_TOKENS=64000`, 3,600 s per attempt.
- **Rules of §5.** Three reads per set-up; transport failures retried after 60 s and 300 s; outcomes
  `invalid` and `failed` count in k; a read with a `record.json` is never repeated.
- **Endpoints and analysis of §6**, including the D-1/D-2 corrections of `outside_access` as they
  stand in `../analyze.rb`.
- **Set-ups.** The 17 of §4 of the registration and the four of E-1 (E-1's `ext.rb` is loaded unchanged).

**Differs by design:**

- **Document.** P11 only — the transformed `preprint.md` of version 1.1. The supplements S1, S2 and S3
  are separate files and are not supplied, as P was supplied without S1/S2. Any `@@…@@` placeholders
  left at the freeze are part of the text read; the manifest lists them (`placeholders`). The draft of
  2026-11-21 had `@@VERSION_DATE@@` once and `@@ZENODO_DOI@@` twice.
- **Length.** P11's prompt is about twice as long as P's 219,534 bytes. The registered harness check
  (§8) records that "both CLIs accepted a 383 KB stdin prompt"; that does not cover P11, hence the
  length check in §4.
- **Order.** One stream, one read at a time (the registered study ran five streams; E-1 one).
  The 51 registered reads of P took 1.6 h of call time in all (median 82 s, longest 364 s).
- **Refusal before any record.** `run_read_ext2.rb` and `run_plan_ext2.rb` rebuild P11's prompt from
  the frozen copy and refuse, creating nothing, when it differs from the manifest's. `../run_read.rb`
  would record such a mismatch as a `failed` read that can never be re-run, so a change to the code
  after the freeze would use up reads. A read refused this way was never sent and is not a read.
- **Analysis.** D2, R1 and the version mean are computed by the unchanged code, but P11 has no planted
  difference, so they are not V-arm endpoints. The hosted-run reference ("data point zero") belongs
  to P and is not used.
- **Harness, no edit.** The registered `DOCUMENTS` is frozen and `content` reads only the registered
  inputs, so the harness cannot take P11 without a change. `ext2.rb` adds P11 by two overrides that
  dispatch only P11; no existing file is changed.

**Declared differences in the code loaded** (found 2026-11-21; nothing was restored). The registered
manifest names git `509e5bf` and Tier-1 package 0.2.4. Today the main checkout is at `d796fe7`, the
package is still 0.2.4 (`skillset.json` byte-identical), and four files the reads depend on differ:

| file | registered → today | what changed | effect |
|---|---|---|---|
| `genomicschain_tier1/assets/report_schema_v0_2_6.json` | `045fd135…` → `c85b0959…` | commit `eac2058` (2026-11-11): one `description` text (`code_rule_hint`) reworded | none on the prompt, whose schema is a different object; a description does not constrain validation |
| `genomicschain_tier1/lib/genomicschain_tier1/assess/derivation.rb` | `6e1eeb20…` → `25cb452c…` | `eac2058`: two comments reworded | none: no code line changed |
| `.kairos/skillsets/llm_client/lib/llm_client/codex_adapter.rb` | `122c00fe…` → `f251d700…` | git-ignored file, dated 2026-10-21 (llm_client 0.4.0); the change itself is not recoverable from git | the prompts of P, V0, V1 and PILOT rebuild byte-identical to the registered hashes (`4bb75028…`, `73733196…`, `217c7c59…`, `47fe39f6…`) |
| `scripts/tier1_reader_study/analyze.rb` | `cc7a17bc…` → `ebac02d8…` | deviations D-1/D-2 | the corrected analysis is used, as in E-1 |

Unchanged: `prompts.rb`, `pre_commit.rb`, `assessor.rb`, `validator.rb`, `genomicschain_tier1.rb` and
the rubric file. E-1's reads (2026-11-10) predate `eac2058`. Not recorded at registration, recorded
now: kairos-chain gem 3.103.0 at the freeze (3.102.0 when this file was drafted; loaded for
`kairos_mcp/version` and `base_tool`), llm_client 0.4.0, json_schemer 2.5.0 and json-schema 6.2.1 (the
validator's back-ends). Ruby is 3.4.10 of the same revision; its platform string now reads
`arm64-darwin27` (registered: `arm64-darwin23`).
CLI versions — registered: Claude Code 2.1.302, codex-cli 0.163.0, cursor-agent 2026.10.16-e3cb207;
E-1: Claude Code 2.1.322. At the freeze (2026-11-24T13:20:49Z): Claude Code 2.1.331, codex-cli 0.172.0,
cursor-agent 2026.11.22-e9042b2. The CLIs update themselves: the same session read Claude Code 2.1.330
and codex-cli 0.171.0 earlier that day, so the pilot and the length check (§4) ran under one of the two
versions of each, not recorded per call. The harness records versions at the freeze only; they may
change again during the 63 reads. Read again on 2026-11-25 just before the ledger record: Claude Code
2.1.332, codex-cli 0.172.0, cursor-agent 2026.11.22-e9042b2 — Claude Code had updated once more, so the
first reads run under 2.1.332, not the freeze's 2.1.331. The versions are read once more after the last
read and reported beside these.

The Tier-1 0.3.0 branch (`tier1-v030-improvement`, not merged) changes `prompts.rb`. If it, or any
other change to the prompt path, reaches the main checkout between the freeze and the last read, every
remaining read is refused before sending, and the change is recorded in §8.

## 3. What is added

- **Document** P11, served from `log/tier1_reader_study_ext_v1_1_text/inputs/P11.txt` (`ext2.rb`).
- **Order** (`run_plan_ext2.rb --list`, 63 reads): reads 1–21 are repetition 1 in the order opus55,
  fable51, sonnet55 (each low → xhigh), astra (low → xhigh), composer25, fable52 (low → xhigh);
  reads 22–42 repetition 2; reads 43–63 repetition 3.
- **Output** `log/tier1_reader_study_ext_v1_1_text/` (git-ignored). The registered and E-1 directories
  are read, never written.
- **Code**, SHA-256 as drafted on 2026-11-21; none of the five changed before the freeze (the
  manifest's `code_sha256` gives the same values).
  - `ext2.rb` `fa87c9df0871b4f3480fb97bd7ac5ad933dcea09a705b0211518ba4fd4ac34cb`
  - `freeze_input_ext2.rb` `b404756795208673db3452d36cfa62b5fb7a7f9eb4bc804503ea7d60bfdf89d4`
  - `run_read_ext2.rb` `dd42046de4fa18e12dfb2fb9c77fca522300c43b481f30d8e13ee98db5011844`
  - `run_plan_ext2.rb` `7736448bbf9be7ec2fa75fdb4c2645b41a02d15cf3ef36d7af5eee135e984b59`
  - `analyze_ext2.rb` `88e1d1591ded135bab9fd96a08049320f9306b3a318b48aa71e7bfbaf652b581`
- **How each differs from what it copies.** `run_read_ext2.rb` differs from `../run_read.rb`
  (`f129b857…`) only in requiring `ext2.rb`, accepting only P11, writing under the extension's
  directory, taking the expected prompt hash from the extension's manifest, refusing before creating
  anything (no manifest, no hash for P11, or a differing prompt), and naming the extension in the
  record. `analyze_ext2.rb` differs from `../analyze.rb` (`ebac02d8…`) only in requiring `ext2.rb` and
  refusing before the freeze, its directories, iterating over P11 and the 21 set-ups, and naming the
  extension and its manifest in `summary.json` without the hosted-run reference. `freeze_input_ext2.rb`
  adapts `../freeze_inputs.rb` (`92bd2907…`) to one document and adds three records: the registered
  prompts rebuilt with today's code, the files that differ from the registered manifest, and the
  package and gem versions loaded (§7).
  `run_plan_ext2.rb` follows E-1's `run_plan_ext.rb` (`0a3f1e08…`) and adds the prompt check.
- **Frozen values**, from `manifest.json`:

  | item | SHA-256 | bytes |
  |---|---|---|
  | source `preprint.md` (version 1.1) | `41f5c707497cfc6fb58fea9a13352f45058f59d367b1243d8305a2b1072d75da` | 460,560 |
  | P11 (after `strip`) | `99e75fe1ff61cec03049df7bec73ee60198ec82419964f36e0b465bed84e7113` | 460,559 |
  | prompt of P11 | `f0ab3aab2c04b863c0eea4d1d94a733aff004049a58a4b29356224bc1e62b668` | 465,371 |
  | `manifest.json` (frozen at 2026-11-24T13:20:49.836Z) | `b0b741856f6bafbf6c1417967a93c7298fe03a3c5f69d8200c733b344d461b95` | — |

  Placeholders left in P11 and read as part of it: `@@VERSION_DATE@@` once, `@@ZENODO_DOI@@` twice.
  Git head at the freeze: `d796fe7`. Rubric hash `4024d4d8…`, as registered.

## 4. Harness check before registration (not data)

In this order; none of it is analysed.

1. **Pilot.** One read per path of the 751-byte fictional note (`run_read_ext2.rb --pilot`, which
   never reads P11 and needs no manifest), recorded under `pilot/`: that each path still answers under
   the isolation of §4 of the registration with today's CLI versions, that no tool call leaves the
   empty working directory, and which model the CLI reports.
   *Done 2026-11-24, 13:17:51–13:18:37Z, one read per model rather than per path* (a retired model
   would fail all three of its reads, which a per-path check would not show): opus55-low, fable51-low,
   sonnet55-low, fable52-low, astra-low, composer25. All six: outcome `assessed` on the first attempt,
   exit 0, prompt `47fe39f6…` (the registered PILOT prompt), no tool call, counts S 4 / RI 0 / NI 0 /
   X 4. The CLI reported `claude-opus-5-5`, `claude-fable-5-1`, `claude-sonnet-5-5`,
   `claude-fable-5-2` and `Composer 2.5` as answering; codex reports no model, as in the registered
   study. Records: `pilot/` and `pilot_runs.jsonl`.
2. **Length.** Each of the three paths (Claude Code, Codex, Cursor) is given a non-study prompt at least
   as long as P11's prompt, to see whether it is taken without truncation, as the registered check did
   for 383 KB. P11 itself is not sent.
   Whatever the Cursor path does here, composer25 stays in the plan (fact b).
   *Done 2026-11-24, 13:19:39–13:20:39Z, again one call per model,* by `length_probe_ext2.rb`
   (`23c2df86ffb4910e8454cacfed794f4e88fbc4cd243a968a0c91bb81db72deb8`, added to this directory for the
   check and not used by any read). The probe: an instruction (above and below), then numbered lines of
   common English words mixed with 8-digit hexadecimal strings and percentages, a random
   `HEAD-<12 hex>` marker on the first line and `TAIL-<12 hex>` on the last; the model is asked to return
   both markers and the last line number. Markers are drawn per call, so each probe has its own SHA-256
   (in `length_check/runs.jsonl`). Bytes alone do not decide whether a prompt fits; tokens do. The
   registered reads of P (prompt 219,534 bytes) were counted at about 81,000 input tokens by Claude Code
   and 65,150 by Codex, which scales to about 172,000 and 138,000 for P11's prompt. A first probe of
   99,905 bytes (sonnet55-low, astra-low, composer25) measured the probe's own density; the counted
   probe was then 474,865 bytes, 5,306 lines — larger than P11's prompt (465,371 bytes) — and every model
   returned both markers and line 5306 (`taken_whole`), exit 0, no tool call:

   | set-up | input tokens reported | against P11's estimate |
   |---|---|---|
   | opus55-low, sonnet55-low, fable51-low, fable52-low | 203,417–203,439 (cache creation) | about 18% above |
   | astra-low | 139,782 | about 1% above |
   | composer25 | 137,446 + 3,392 cache read | about 2% above |

   For Codex and Cursor the margin over the estimate is small, and the estimate is a proportion, not a
   count of P11's tokens. Records: `length_check/` (probe, stdout, stderr, record per call).
3. **Freeze.** `freeze_input_ext2.rb`, once, on the near-final text. In the manifest:
   `registered_prompts_recomputed` must read `same` for P, V0, V1 and PILOT; `code_differs_from_registered`
   must list exactly the four files of §2 (any other file is declared in §2 before registration);
   `cli_versions` must name real versions.
   *Done 2026-11-24T13:20:49Z,* once, on `preprint.md` `41f5c707…` (§3). All four registered prompts
   rebuilt `same`; exactly the four files of §2 differ; CLI versions as in §2.
4. **Fill** every `TO BE FILLED AT REGISTRATION` in this file, then make the ledger record (§7).
   *Done 2026-11-24;* the record follows the operator's go for it.

## 5. Reporting

As a dated observation on the version 1.1 text: per set-up, the endpoints of §6 of the registration
for P11's three reads, beside — never merged into — the registered study and E-1. The paper's
statements about the registered study (17 set-ups, 4 to 25 steps, 0 of 17 identical in three reads,
the V-arm counts) stay as they are, and E-1's four rows stay as reported. A set-up's three values on P11
may be set beside its three values on P, as two observations of two texts on two dates; no difference
is attributed to the text or to the reader, because the text, its length and the date all differ.
Failed and invalid reads are reported with the rest.

The reading is planned, run, counted and reported by the drafting model family (Claude, through
Claude Code); 16 of the 21 set-ups are Claude models.

## 6. Data flow

P11, the unposted version 1.1 text, goes to Anthropic (the operator's Claude Code subscription),
OpenAI (the operator's Codex/ChatGPT subscription) and Cursor (the operator's account, for
composer-2.5), by the same paths as §7 of the registration; the Claude Code preamble carries the
operator's e-mail address, which that provider already holds. Raw responses stay under
`log/tier1_reader_study_ext_v1_1_text/` unless a later decision deposits them, as D-3 did for the
registered study. The operator's go: on 2026-11-24, 「E2ように凍結して、E2に進んでください。」; asked
the same day whether to make the ledger record and send P11 to Anthropic, OpenAI and Cursor for the 63
reads, the operator deferred it until returning home (「あと1時間後くらいに帰宅予定なので、これは帰宅後に
実行することにします。」), and on 2026-11-25 answered 「続きをお願いします。」

## 7. Records

- `manifest.json` — written once by `freeze_input_ext2.rb`, which refuses when a frozen input or a
  manifest exists. It holds: the source path, SHA-256 and bytes; the transform; P11's SHA-256 and
  bytes, its placeholders and `supplements_supplied: false`; the prompt's SHA-256 and bytes; the 21
  set-ups and the plan size; the SHA-256 of every code file the reads depend on (the registered list,
  E-1's `ext.rb`, the five scripts here); the files that differ from the registered manifest; the
  registered prompts rebuilt with today's code; the package and gem versions loaded; the CLI and Ruby
  versions; the rubric hash; the git head; the registered manifest's SHA-256.
- `inputs/P11.txt`, `inputs/prompt_P11.txt`.
- `reads/P11/<set-up>/rep<k>/` — `attempt<n>.stdout|stderr`, `answer.txt`, `report.json`, `record.json`;
  `runs.jsonl`; `pilot/` and `pilot_runs.jsonl`.
- `analysis/` — `reads.tsv`, `cells.tsv`, `summary.json` from `analyze_ext2.rb`.
- Ledger: one `chain_record` before the first read (the SHA-256 of this file, of the five scripts, of
  the extension's manifest, of the registered manifest `1b2b8d3e…` and of E-1's `ext.rb` `cdf87f6d…`),
  and one after the analysis (the analysis files' SHA-256 and the deviation list).

## 8. Deviations

Appended here with time and reason, before the analysis is run.

**D-1 (2026-11-25; written before any analysis and before any read is made again).**

*What happened.* The plan started at 05:43:04Z. Between 05:49 and 07:53Z, 15 reads failed because the
provider refused the call at the account level, before any model read P11. The 14 Fable reads made —
fable51 at all four efforts in repetitions 1 and 2, fable52 at all four in repetition 1 and at low and
medium in repetition 2 — got HTTP 429 `rate_limit_error` / `usage_limit_reached` ("You've hit your Fable
limit · resets 4am (Europe/Zurich)"); astra-xhigh in repetition 2 got "Your workspace is out of credits.
Add credits to continue." In each of the 15, all three attempts were refused within about a second and
reported 0 output tokens. The orchestrating session saw the refusals at 07:11Z and tried to stop the
plan; its stop command was refused by the permission layer. The operator stopped the plan at 07:52:30Z;
the read then in progress (fable52-medium, repetition 2) finished and was recorded at 07:53:31Z. At the
stop: 40 of 63 reads recorded (25 `assessed`, the 15 refused), 23 not started.

*Rule as registered.* A failed read counts in k and is not made again (§2, "Rules of §5").

*Deviation.* Operator, 2026-11-25: 「明日creditがresetされたから読み直します。」 A read whose every
attempt was refused by its provider at the account level, with no model output, is treated as not sent
— as this extension already treats a read refused before sending (§2, "Refusal before any record").
Its directory is moved, not deleted, to `reads_refused_quota/`, and the move is logged in
`refused_quota.jsonl` with the SHA-256 of its `record.json`. The reads are made again after the limits
reset, in the registered order, by `resume_ext2.rb`
(`f5528923250029cd43b5754f648de3d374952e61c6d0ecdf8a395b157b180e34`), which calls the registered
`run_read_ext2.rb` unchanged and stops right after the first new refusal, moving that read the same way.
`runs.jsonl` is append-only and keeps the refused reads' start and end lines. Any later stop of this
kind is appended below with its time.

*What this changes, declared.* (i) Time order: the reads are no longer one unbroken stream; the
re-made reads of repetitions 1 and 2 run on a later date than the other reads of those repetitions.
(ii) Versions: the 25 assessed reads ran on 2026-11-25 under Claude Code 2.1.332 and codex-cli 0.172.0
(cursor-agent 2026.11.22-e9042b2); the remaining reads run later, possibly under other versions, which
are read again at the end (§2). (iii) The decision was taken after the session had seen the 25 results
(their counts are in `runs.jsonl` and `run_plan.out`); it concerns only reads that produced no model
output and does not depend on any value. (iv) The Fable limit was not used up by E-2's reads, which
received no model output; other use of the same subscription in the preceding days drew on it —
claude-fable-5-2 as the orchestrating model until 2026-11-24, the Fable seat of review round 2 on
2026-11-23, and E-2's own harness check on 2026-11-24 (one pilot read each on fable51 and fable52, and one
length probe of about 203,400 input tokens each). How much each contributed was not measured.
(v) Reporting: the 15 refused reads are listed beside the results, with their causes.

**D-2 (2026-11-25, 14:5xZ; written before the reads it covers).**

*What changes.* The 14 reads that do not use a Fable model are made before the Fable limit resets,
out of the registered order: astra-xhigh in repetition 2 (refused for credits, D-1), then the
repetition-3 reads of opus55 (low → xhigh), sonnet55 (low → xhigh), astra (low → xhigh) and
composer25, in that order. The 24 Fable reads (fable51 and fable52, every effort, repetitions 1–3,
including the 14 refused under D-1 and the 10 not yet started) follow after the reset, in the
registered order. Operator, 2026-11-25: Codex's five-hour credit was back (weekly 38% left, reset in
19 h) — 「先にcodex creditを使うことはできませんか？」 — and, asked how far to go, chose 「Fable 以外の
14 回 (推奨)」.

*How.* `resume_ext2.rb` gains `--except` (prefixes of set-up ids to skip in this run); everything else
in it is unchanged, so D-1's refusal rule and stop still apply. Its SHA-256 is now
`50a712be71164f81e3562c2aaaea77cb9fa6803a5cc3ba757c5915f92996b5bd` (D-1's `f5528923…` was the version
without `--except`). Run: `resume_ext2.rb --except fable51,fable52`, which first moves the 15 refused
reads of D-1.

*What this changes, declared.* Order only: each read is still one process in a fresh empty directory
with the frozen prompt, so no read sees another. Repetition 3 of the non-Fable set-ups is made before
repetitions 1–3 of the Fable set-ups. The session had seen the 25 assessed results when this was
decided (D-1 (iii)); the choice of which reads go first follows the providers' limits, not any value.

**Note on completion (2026-11-26, written before the analysis).** The 24 Fable reads ran from
03:22:06Z to 04:17:26Z on 2026-11-26 by `resume_ext2.rb` without `--except`, in the registered order;
every one was `assessed` on its first attempt and none was refused, so D-1's stop did not trigger.
All 63 reads are recorded, all `assessed`; the 15 refused reads of D-1 stay in `reads_refused_quota/`.
CLI versions read after the last read (04:17:38Z): Claude Code 2.1.332, codex-cli 0.172.0,
cursor-agent 2026.11.22-e9042b2 — the same as on 2026-11-25 before the ledger record, so every
counted read ran under these versions (§2). No further deviation.

**Note on names (2026-11-26).** `analyze_ext2.rb` lists "D-1" and "D-2" in `summary.json`; those are
the registered study's deviations (the corrected `outside_access` check, §2), carried over with
`../analyze.rb`. They are not this extension's D-1 and D-2 above. In reports, this extension's two
are called E2-D1 (reads refused at the account level, made again) and E2-D2 (non-Fable reads made
first); the file and script names above are left as they are so that the recorded hashes hold.
