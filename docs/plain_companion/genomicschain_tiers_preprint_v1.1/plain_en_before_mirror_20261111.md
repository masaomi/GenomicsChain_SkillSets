---
title: "Does the code run as the paper says? — plain-language companion (English; synced to the posted text 503365c4)"
date: 2026-11-10
type: accessibility_companion
language: en
status: "Draft. Not yet reviewed. Not published"
companion_of:
  title: "Does the code run as the paper says? A mechanical, contestable check for genomics papers, applied to a fictional paper, to 1,000 preprints and to itself"
  version: "1.0 (before posting)"
  file: docs/zenodo/genomicschain_tiers_preprint_v1.0/preprint.md
  same_bytes_as: docs/preprint/zenodo_v1_0_prep/batch_20261110/preprint_after_batch20_503365c4.md
  synced_text_date: 2026-11-10
  synced_to_sha256: 503365c4111de3eb31a7a5494e30c039f58b79290892d3351649ec8bb2ca791d
  doi: "@@ZENODO_DOI@@"
author: Masaomi Hatakeyama
license: CC BY 4.0
deposited_on_zenodo: false
drafted_by: "claude-opus-5-5 through Claude Code, at the author's request. Written section by section from plain_ja.md in this folder, which follows the same text; same sections, same order, same tables and figures"
review: "This companion has not been reviewed. The paper's text went through round 10 of a multi-LLM review on 2026-11-10; the corrections after it were checked by a separate session of the drafting model and by claude-fable-5-2 (a model from the same vendor). The author's later corrections (batches 16 to 20) were checked by a separate session of the drafting model, and the corrections made after that check have not been reviewed again. The drafting session's own re-reading is not an independent check"
sibling: plain_ja.md
sync_rule: >
  This companion follows the text with the SHA-256 above. Every claim here must be a claim that text makes,
  with the same limits. If the paper's text changes from that SHA-256, this companion must be checked again.
---

# Does the code run as the paper says? — a plain-language companion

Masaomi Hatakeyama · Genomics on Blockchain, Zurich, Switzerland  
© 2026 Masaomi Hatakeyama · License CC BY 4.0

This is a **plain-language companion**. The paper it accompanies is *Does the code run as the paper says? A mechanical, contestable check for genomics papers, applied to a fictional paper, to 1,000 preprints and to itself* (version 1.0, not yet posted; it is to be deposited on Zenodo, a public archive that keeps research outputs and gives each a permanent identifier). The companion retells the same argument, in the same order, in plainer words and with diagrams. **Where this companion and the paper differ, the paper governs.**

> **The text this follows, and the state of review**
>
> - **The text it follows**: the paper's text as it is to be posted (the posting file `docs/zenodo/genomicschain_tiers_preprint_v1.0/preprint.md`, as it stood after the last corrections of 2026-11-10). Its SHA-256 is `503365c4111de3eb31a7a5494e30c039f58b79290892d3351649ec8bb2ca791d`. A SHA-256 is a 64-character value computed from a file's content; if even one character of the content changes, the value changes. This companion calls such values **fingerprints**. It follows the text with this fingerprint.
> - **What changed from the previous version**: the paper's text was restructured into a single argument on 2026-11-08 and corrected on 11-09. On 2026-11-10, at the author's request, mainly the following changed. The result on the defect planted in the fictional paper was reduced to the count on a variant that states the release nowhere (V1b; section 5.3). Section 1 gained a short survey of other checking systems and of peer review, and the reasons for the design gained citations. The way the survey readers fetched the full texts was written down (section 6.1). The step-by-step tables of each tier (Appendix C) were written from the code. Where the text and the code disagreed, the text was made to say what the code does. The proofs issued by the production server that signs the service's records (the record keeper; section 4.6) were described, and so was an entrance, linked from nowhere on the site, through which Tier 2 runs (section 4.3). The five pre-posting reads (section 7.4) were added. After the check by claude-fable-5-2 (section 12), several passages were made more exact (what a Tier-1 proof carries, section 4.6, among them). The details of how the full texts were fetched were moved to an appendix (section 6.1). Four more reader set-ups for this paper's own text were added under a separate registration (section 7.3). A closing section was written (section 13).
> - **State of review**: according to the paper, the text with the 11-10 corrections went through round 10 of a multi-LLM review — the first review of the restructured text. None of the five seats (the reviewer positions, each read by a different AI) approved. After its findings were corrected, there were two checks. The author's later corrections were checked by a separate session of the drafting model, and its findings were corrected (section 12). Those last corrections have not been reviewed again. This companion has not been reviewed yet. A multi-LLM review is this project's procedure of having several language models (AI that reads and writes text) read a text separately to look for errors; it is not journal peer review.
> - **What is still blank**: the paper's DOI (a permanent identifier for a paper or a dataset) and its version date are set at posting. There are also things the author has not decided yet (section 11). This companion does not fill them in either.
> - Words in double quotation marks that come from the paper or the code are quoted in their original English.
> - A number in square brackets, such as [30], is the number of a reference in the list at the end of the paper. This companion does not give the titles of the references.

![Figure 1 — The paper's argument on one page](figures_en/fig01_argument.svg)

*Figure 1. The flow of the paper's argument. Each of the three applications has what it showed (○) and what it did not show (×). All three are self-reported demonstrations by the author, not an independent judgment. The words in the figure are explained in the text. In short: a tier is a check that answers one narrow question; re-derivable means that the same procedure gives the same record whoever carries it out; the deterministic part is the part that always gives the same output from the same input; the checker is the set of checking tools; the record keeper is the server that signs records; a preprint is a manuscript made public before peer review.*

## 1. The problem — "Does the code run?" and "does the code run as the paper says?" are different questions

When someone re-runs a published analysis, two questions arise that look alike but are different.

- **Does the code run?** If the tools install, start and finish without an error, the answer is yes. AI agents (AI that plans its own steps and carries out the work) can now answer this question at scale: they build an environment from a paper's repository (the place that holds its code) and repair what breaks [14].
- **Does the code run as the paper says?** This asks whether a document, the paper, and one computation correspond. It can fail at four places, each on its own.
  1. The paper must **declare** what a re-run needs: data, code, versions and parameter values.
  2. The code must actually **pin** what the paper says it pins. To pin something is to fix it to one version so that it cannot move.
  3. The run that produced the result must have **recorded** what it pinned.
  4. A re-run must match the output the paper names, within a tolerance (the range of difference counted as agreement) fixed **before anyone looked at the result**.

A tool that answers the first question is easily taken to have answered the second. The paper's example: a pipeline (a chain of analysis steps run one after another automatically) that does not fix its random seed (the starting value that makes a sequence of random numbers come out the same each time) will produce two different files when run twice. Whether that counts as "reproduced" cannot be settled afterwards by looking at the files. It is settled by what was declared beforehand.

![Figure 2 — The same mismatch, with and without a target declared first](figures_en/fig02_target.svg)

*Figure 2. An illustration, not a case from the paper. Left: nothing was declared before the run, so the mismatch cannot be judged. Right: the fingerprint of the expected table (the target) was declared and dated before the run, so the comparison is mechanical and gives the same answer whoever makes it. The target settles whether the output matches, not why it differs.*

**Self-reports are not enough.** Almost all the evidence a reader has on the second question is a **self-report**: it comes from the party that ran the analysis. A README (the explanatory document kept in a repository) that says "tested on Ubuntu 22.04"; a lockfile (a file that lists every piece of software used, each with its exact version) kept in the repository; a badge given when the authors declare that the data are open. Each may be true. But the reader has no procedure for checking it, and the party that ran the analysis kept no record of what it committed to before running. A badge such as "Results Reproduced" is different: a review committee re-runs the artifact and awards it when the results agree "within an allowed tolerance" [29]. Even so, it is a judgment people make after the run, not a record from which a third party can re-derive the same thing with the same procedure.

Where self-reports were checked, they often did not hold. Three of the examples the paper gives: of 14 papers in *Psychological Science* that carried an open-data badge, 1 was fully reproducible and 3 were reproducible apart from small deviations [30]. Of the 127 papers conditionally accepted by the *American Journal of Political Science* whose verification was complete by February 2018, 8 (about 6%) reproduced all analyses on the first try [32]. In genomics, 10 of 18 published microarray analyses could not be reproduced [46].

The paper further holds that generative AI is making this worse, "at least at the margin": it makes plausible artifacts cheaper to produce without making them cheaper to check [148]. The paper calls this a "crisis of trust in self-reports". This is a view borrowed from the diagnosis of earlier studies; the paper does not claim it as a fact it found itself. Nor does it say that the general public's trust in science is in crisis.

**Checking systems cluster at the two ends of the path.** Think of the path from a paper to its result. The paper holds that existing checking systems cluster at the two ends of that path: the end that reads the document, and the end that re-runs the code (more in section 9).

| Place on the path | Systems that exist (the paper's examples) | What the paper found |
|---|---|---|
| Document end | Recompute or check reported statistics by published rules (statcheck, the GRIM test) [123, 124] | — |
| Middle | Tools that check how an environment is pinned, without running it [126, 154]. Formats for recording a run (BioCompute Object, Workflow Run RO-Crate) [11, 12]. TRACE, which signs records of runs [131] | The tools serve the safety of software on its way to its users, not papers. The formats describe a run but do not grade how firmly it pinned things, and in the documentation read they define no signature over the record. TRACE rests trust on the system that ran, and checks no result against a target. The middle is covered least |
| Execution end | People in a dedicated role re-run the code (CODECHECK, journal data editors, cascad and others) [6, 79, 111]. AI agents also reproduce results, and the maintainers of one benchmark of that task, CORE-Bench, have declared it solved [7, 118] | When people re-run, the tolerance is judged after the run, and no signature on the verdict is documented |

In the documentation the paper read, no system issues a verdict, per paper and per question, that has all four of the following: it is signed; it is held in an append-only register in which each entry is chained to the one before; a third party can re-derive it with the same procedure; and it is compared with a target fixed before the run.

**Peer review does not fill this gap.** The paper found no study that measures how often reviewers run authors' code, so the evidence is indirect. More than 80% of 1,142 reviewers who answered a publishing group's survey said they rarely see a study's raw data [62]. In the medical and health sciences in 2016–2021, code was publicly available for below 0.5% of papers [65]. Where execution checks exist, they sit in a dedicated role outside ordinary review [6, 78, 79, 80]. From this the paper infers that ordinary review certifies at most "that a computation is described well enough to attempt". No study the paper found measures this, so it is the paper's own inference. Language models (AI that reads and writes text) have also entered review. At ICML 2026, an international conference with a no-LLM policy, 165 of 732 responding reviewers (22.5%) reported using one anyway [84]. Current policies place accountability on the human reviewer and rely largely on the reviewer's own declaration for compliance.

> **Words so far** — *self-report*: what the party that ran a computation says about that run. *Declare*: a paper or code writes down what it uses. *Pin*: fix something to one version so it cannot move. *Record*: the run that produced a result writes down what it pinned. *Target*: the output a re-run is compared with, declared in advance. *Tolerance*: the range of difference counted as agreement.

## 2. The claim — a tiered, mechanical record makes the question checkable

The paper makes one claim.

> **A tiered, mechanical record is useful for showing, with records a third party can re-derive, how far a paper's computation can be reproduced and where the path from paper to result breaks.**

A *tier* is a check that answers one narrow question (section 4). *Reproduction* means that the same data, the same code and the same method give consistent results. Whether new data lead to the same conclusion (replication), and whether a result is scientifically correct, are not covered.

Here **mechanical** means four things. The criteria for the verdict are fixed before the result exists. The party being judged can re-run the same procedure. No step interprets what a differing result means. What the procedure cannot decide is not filled in by guessing: the decision is left outside the procedure, and the record says that it was.

The paper says a useful record has two conditions.

1. It is **re-derivable**: apply the same procedure to the same input, and a third party gets the same record.
2. It states its own **scope**: what it checked, and, just as plainly, what it did not check.

The first, "re-derivable", is, the paper says, reproduction in the sense above (the sense used by NASEM, the US national academies) applied strictly to the record itself [1]. A record that meets both conditions can be contested with evidence rather than opinion. No tier, however, meets both conditions in full.

| Tier | The part a third party can redo with the same procedure | How the scope is stated |
|---|---|---|
| 1 | Only the computation after the language model's answer is fixed. The reading itself differs from run to run | In its own fields |
| 2 | The whole result (given the same files, the same interpreter version and so on). The repository's location and commit are as the submitter stated them | Only in part. Skipped files appear only as a count |
| 2.5 | The whole result (given the same bundle file and the same rule version) | Carries a fixed list of what was not checked (`not_checked`) |
| 3 | Computing the fingerprints of the given output files, and comparing them with the target. A re-run is a new observation each time | In its own fields |

An *interpreter* is a program that runs programs (such as Ruby or Python). A *commit* is the version of a repository at one point in time; it is called by a short name such as `8091516`.

**What the paper does not claim.** It does not call any paper "reproducible". It does not say that a reproduced result is correct: a wrong analysis can be reproduced faithfully. And it claims no more of any tier than that tier does.

> **Words so far** — *Tier*: a check that answers one narrow question. *Re-derivable*: apply the same procedure to the same input, and anyone gets the same record. *Mechanical*: criteria first, re-runnable, no interpretation, and what cannot be decided is left outside and recorded. *Scope*: what was checked and what was not. *Commit*: the version of a repository at one point in time.

## 3. How it is shown — three applications

To show the claim, the paper applies the tool three times. Each application tests something the other two cannot.

| | Applied to | What it tests |
|---|---|---|
| Application 1 | A fictional RNA-seq paper and pipeline, built with planted defects | Whether the tiers find what was planted. Whether their verdicts are re-derivable |
| Application 2 | Real papers. 1,000 bioRxiv genomics preprints (Tier 1); 28 repositories selected through earlier Tier-1 readings (Tier 2); one published pipeline (Tier 3; result withheld) | What is found where the answer is not known in advance. How much the finding depends on the reader |
| Application 3 | This paper and its own repository | Whether the procedure can be applied to its own author. What it finds there (the result of Tier 2 on this repository is not reported in this version, apart from one row of the verdict table of section 5) |

*RNA-seq* is an experiment that reads and counts the RNA in a sample to measure how active each gene is. *bioRxiv* is a server for life-science preprints (manuscripts made public before peer review).

**Why these three.** Planting defects in a fictional paper follows studies that measured what peer reviewers find by planting errors in a manuscript [67–69]. Reading 1,000 preprints has a precedent in FAIRsoft, which scored tens of thousands of software tools against indicators [4]. Applying the tool to its own author is this paper's choice. The paper calls applications 1 and 3 **self-applications**: the author applies the tool to subjects the author made — a fictional paper built for the purpose, and this paper with its repository.

All three are **self-reports**. The author built the tool, chose the subjects and ran the checks. What they can show is that the procedure runs, and what it reports. They are not an independent judgment of the procedure. This companion calls this a **self-reported demonstration**.

## 4. The tool — four tiers and their records

### 4.1 Why four

The path from a paper to its result breaks at four places. There is one tier for each place.

![Figure 3 — The path from paper to result, and the four tiers](figures_en/fig03_path.svg)

*Figure 3. Each tier looks at one place on the path and answers one question. Only Tier 3 runs code. The "state" row at the bottom is the state the text of 2026-11-10 describes.*

**Why these four places.** The genomics failures the paper reviewed lie in what is declared and in the environment [46–48]. Two studies of re-running code measure "it ran" and "it matched" as separate gates [43, 44].

**The order, and why.** The tiers are ordered by what they examine. Roughly, this is also the order of what each needs.

| Order | Tier | Looks at | Needs | Who can apply it | Runs code? |
|---|---|---|---|---|---|
| 1 | Tier 1 | the paper's document | the paper | anyone who holds what it needs (a third party too) | no |
| 2 | Tier 2 | the code's declarations | the repository | anyone who holds what it needs (a third party too) | no |
| 3 | Tier 2.5 | a run that already happened | the cooperation of whoever ran the analysis | whoever ran the analysis, on its own run | no |
| 4 | Tier 3 | a new run | the input data and a computer | in the paper's words, "whoever can actually obtain the input data" | yes |

- **The document is read first.** This follows an earlier argument that "preproducibility" — being described well enough for a reproduction to be attempted — must come before reproducibility [57].
- **Tier 2.5 sits between the declarations and the new run.** Like Tier 3 it looks at an execution; like Tiers 1 and 2 it runs nothing.
- **The evidence comes from two sides.** One side is the record that whoever ran the analysis keeps of its own run (Tier 2.5). The other is the checks other parties make of the paper, the code and a new run (Tiers 1, 2 and 3). When a check fails, the four records together show where the path broke. But even a record from every tier does not make a paper reproducible or its result correct. And today, for no record can a third party check the record keeper's signature, because the record keeper's public key has not been published (section 4.6).
- **A tier is not a level a paper reaches.** Each tier answers its own question with its own record. Tier 3 does not rank above Tier 1. A cheaper tier can, however, select what a costlier one is applied to: of the 28 repositories Tier 2 read in application 2, 22 belong to papers that a Tier-1 reading found ready for the code check.
- **The number 2.5.** Tier 2.5 was added after Tiers 1–3. The labels `tier1`, `tier2` and `tier3` are part of the claim strings inside signed records; renumbering the others would change what an existing label refers to. So the others were not renumbered, and the new tier was slotted in between as 2.5.
- **The two in the middle.** As section 1 showed, existing systems cluster at the two ends of the path. The paper says that the two middle tiers are where this design differs most (section 9).

**The code the paper describes.** The paper mainly describes the code at commit `8091516` (12 October 2026). A later commit, `290ccc4` (21 October 2026), added some parts to Tier 2.5 and Tier 3. **The added parts were used in none of the applications this paper reports.** The paper's Appendix C tabulates each tier's procedure: who does what, and where in the code it is done. In those tables, "operator", "submitter" and "executor" mean whoever holds the key the tier's record is signed with — a person, or a program a person runs (section 4.6). The model that drafted the tables checked them against the code; that is not an independent check. Where the text and the code disagreed, the text was rewritten to say what the code does (section 4.2 and elsewhere).

**Seven words for how far a part has got.** The paper uses seven words to say how far a part has progressed. This companion uses them in the same sense.

| The paper's word | In plain terms | Meaning |
|---|---|---|
| designed | on paper only | written in a design document, but there is no code |
| built | the code exists | the code is in the repository at the named commit |
| tested | its own tests pass | the code's own test suites run and pass. They were run by the code's author |
| deployed | running in production | running on the production record keeper (the server that signs the service's records; section 4.6) |
| hosted | open to anyone online | running as an entrance on genomicschain.ch that anyone can use |
| offered | switched on for customers | enabled by the operator for customers. A part can be built and deployed and still be switched off |
| published | available to the public | obtainable by the general public: through a public repository, a public archive, or another public route |

"Hosted" and "published" are different words. The first says only that an entrance is running and anyone can use it. For example, the web code that runs the hosted service has not been published.

**How far things have got today.** Tier 1 and Tier 2 are hosted, both free of charge. Tier 2 is hosted only at one entrance that is linked from nowhere on the site (section 4.3). All four are built and tested. The paths for submitting Tier-1 and Tier-2 records have run on the production record keeper (section 4.6). Tier 2.5 is not deployed. For Tier 3, the production record keeper has not yet signed a single record. None of the parts added at `290ccc4` is deployed. GenomicsChain intends to make Tier 2.5 and Tier 3 paid services at cost-covering prices, while Tier 1 and Tier 2 stay free (the author is its founder). Whether Tier 4 (section 5.1) will be paid has not been decided. GenomicsChain's packages run on a host — the underlying system they are installed into — made of KairosChain and HestiaChain. The author wrote these too.

### 4.2 Tier 1 — reading the paper's text

Tier 1 reads whether a paper declares, for each **computational step**, what a re-run needs. A *computational step* is one rule of the workflow file when the repository has one; otherwise, one run of a tool named in the Methods section. Lab-bench work is noted but left out of every ratio.

Each step is scored 0, 1 or 2 on four **axes** — data, code, versions and parameters. By the rubric (the written scoring rules), a step's **verdict** is set by its lowest axis. The rubric also sets cases in which a ceiling applies.

| Verdict | Meaning under the rubric |
|---|---|
| R★ | all four axes at 2 |
| RI | every axis at least 1 |
| NI | some axis at 0, but recoverable |
| X | not recoverable |

*Stage 1* reads the paper's text it is given (the survey readers of section 6.1 ran outside the tool, and also fetched and read the pages the text points to). Prose alone cannot show that the environment is closed, so the code caps the version axis at 1 and the verdict at RI. **So at stage 1, R★ is out of reach by construction.** *Stage 2* adds, as evidence, the repository files the caller supplies, and a step may then reach R★. The reader is told that it has no network access and that it should inspect only the repository files supplied. So what stage 2 can credit is decided by **which files it was given**.

| | Tier 1, stage 2 | Tier 2 |
|---|---|---|
| What it reads | only the files the caller supplied | walks the whole repository it is given (except seven fixed folder names), and reads files with fixed names or extensions |
| How it reads | a language model reads and scores | by fixed rules; no language model |
| Files it does not read | files not supplied are invisible to it (and it has no network) | files without the fixed names or extensions are skipped and reported only as a count (section 4.3) |

The rubric (`repro_tier1_guide.md`, version 0.2.5) puts near its top a sentence it wants every reader to keep: "Never call a paper 'reproducible' from Tier-1 — say 'ready for a reproduction attempt / documented sufficiently'." What Tier 1 gives is a **ceiling** on readiness, not a reproduction rate.

**The rubric and the code decide verdicts differently.** Where the text and the code disagree, the paper describes what the code does. The tool's code (`8091516`) does not enforce the rubric's verdict rule in full.

| | The rubric (document) | The tool's code |
|---|---|---|
| Verdict | set by the lowest axis | re-derives the verdict from the axis scores the model gave. Only the choice between NI and X, for a step with an axis at 0, stays as the reader made it (NI if it made none) |
| Ceilings | caps steps that rely on software not freely available, code that is "public" in name only, and random steps that do not use a seed | the ceilings appear in neither the tool's prompt nor its code. So a step that a reader held at NI for such a reason rises to RI if every axis is at least 1 |
| R★ at stage 2 | all four axes at 2 | if five conditions hold, the reader's verdict is kept as it is (below). So R★ can stand with data at 1, or with parameters below 2 |

The five conditions: the data axis is at least 1; the code and version axes are both at 2; the reader classes the step as having its version or reference pinned inside the repository (`A_verified_in_code`); and the reader states that the environment lock covers the step's tools. The class and the statement about what the lock covers are the reader's own; the code does not check them against the files' content.

**Who does what.** A language model drafts the steps, the axis scores and the gaps (what a re-run lacks). The code re-derives the verdicts as above. The counts and headline figures are also computed by the code, by fixed rules, from the steps the model returned. The rubric defines 13 types of gap, and the tool asks the reader to tag gaps with them. But the tool does not send the list of types, and the report format leaves a gap's type free. So the gaps in the tool's reports need not carry the rubric's types (on the fictional subject, none did).

A report comes out as an unsigned draft. The rubric requires a person to sign before anything is recorded or published. But the gate that accepts records checks only that the sign-off field **is present**; it does not enforce a person's signature. All 198 Tier-1 proofs on the production record keeper were recorded without a person's signature (section 4.6). The same paper can give different results from run to run, and from reader to reader.

The hosted service has three entrances: genomicschain.ch/assess/tier1; /assess/draft, for unpublished manuscripts; and /assess/draft-with-code, which takes a manuscript and its code (the third is linked from nowhere on the site; section 4.3). All three return an unsigned stage-1 draft written by `claude-sonnet-5-5` on Amazon Bedrock in the EU. Stage 2 is not run, and no person is involved.

### 4.3 Tier 2 — reading what the code pins

Tier 2 only reads the repository files on disk (or files passed inside the call); it runs nothing. It does not connect to the network. It uses no language model. It looks neither at the code's logic nor at whether the code has bugs. At `290ccc4` it extracts declarations from five formats (conda-lock, Snakefile, Dockerfile, YAML with `dependencies`, other YAML — all formats of files that describe the software, data or workflow used) and grades them on a single **six-level ladder**. The levels are ordered by what a locator (a way of naming something: a version number, a container tag, a link, a file location and so on) lets a third party holding only the repository actually do. Not by whether the writer looks careful.

| Level | Meaning (examples) |
|---|---|
| immutable | named by a fingerprint of the content. Fetching it again cannot give something different |
| versioned | a name that should not move, but nothing enforces that (a container tag, an exact conda version, a DOI) |
| ranged | a specification that allows more than one answer (`python>=3.10,<3.12`) |
| floating | a name only, a branch, `:latest` |
| local_path | only a file location, with no way of obtaining it written down |
| absent | used, but not declared |

*conda* is a tool, common in the life sciences, that installs software and builds environments. A *container* is a box that packs a whole software environment; a *tag* is a version name attached to a container, and it can be moved to different content. A *branch* is a line of work inside a repository that keeps moving. Besides the levels, Tier 2 also reports structural **findings**, such as software that is pinned while the data are not. In the paper's words, "none of them says whether the paper was wrong."

At `290ccc4`, files such as `requirements.txt`, `pyproject.toml` and `Gemfile.lock`, and files ending in `.toml`, `.cfg` or `.json`, are read but have no format that interprets them. Files ending in `.py`, `.R` or `.sh`, `Gemfile`, and Nextflow, CWL and WDL files (all workflow formats) are skipped. So a Python project pinned only with pip, or a Ruby project pinned with Bundler, comes out with zero declarations (pip and Bundler are the tools that install Python and Ruby packages). Skipped files are reported only as a count. Tier 2 results can be linked to Tier 1 steps only for Snakemake workflows (Snakemake is one workflow format; a Snakefile is a file in that format).

**The hosted service's entrance.** The service runs Tier 2 at only one entrance, /assess/draft-with-code. It takes an unpublished manuscript and a zip (a file that bundles and compresses other files) of its code. The manuscript gets the same stage-1 reading as at /assess/draft; the code gets Tier 2's reading and a comparison with the Tier-1 report. It is linked from nowhere on the site and is excluded in the site's robots.txt (a file that tells automated crawlers which parts of a site they may read), but anyone can use it. It signs nothing on the record keeper and records nothing. For this entrance the paper relied on the operator's service code, which has not been published. According to the entrance's own description, the code is only read on the service's own server and is sent to no language model; when a check succeeds, it is discarded together with the manuscript, and only fingerprints are kept. The manuscript and code of a failed run are kept, to find the cause.

### 4.4 Tier 2.5 — grading the record of a run that already happened

Tier 2.5 is the tier a research group uses on its own analysis. Whoever ran the pipeline writes a **bundle** — one file that says what ran, with which versions and on which inputs — in the public format BioCompute Object (IEEE 2791-2020), signs its identity with their own key, and submits it. The **record keeper** (section 4.6) recomputes the fingerprint and the grades from the content it received, checks the submitter's signature, and issues a signed, dated **proof**.

The levels are the same six as Tier 2's, given to each of four parts — the workflow, the runtime (the machinery that runs the pipeline itself), the environment and the inputs. The overall grade is set by the weakest part. (The signed record also carries grades for software and containers, but these affect the overall grade only through the environment grade.) One example in the paper is the clearest explanation of this tier.

![Figure 4 — The same computation, recorded with and without collecting fingerprints](figures_en/fig04_388.svg)

*Figure 4. The paper's example, which is itself a test of the tool that writes bundles. A two-step shell computation gives (223 + 553) ÷ 2 = 388. With every fingerprint collected and recorded, all four parts and the whole are immutable. Without the fingerprints (same plan, same steps), the workflow drops to floating (no fingerprint of the script, no commit), the runtime and the environment to versioned (the version names are still there), and the inputs to local_path (because the plan names the inputs by a relative location); the whole is local_path, the weakest.*

- **What the record says, and does not say.** The record says "this bundle had this digest at this time" and "the grade is N"; it does not say "this can be rebuilt". It carries only identities, grades and counts with their denominators. It does not carry the bundle's content, the locations of inputs or outputs, or the parameter values. Applied to the example of Figure 4: the values 223 and 388 do not appear in the record.
- **All self-reported.** Fingerprints and versions are counted as written; they are not fetched again to check. Every record carries a fixed list of what was not checked (`not_checked`; 9 items at record version 0.3 — whether the written locations can really be reached, whether the bundle's content is true, and so on).
- **A record is issued at any grade.** What a grade is accepted for is decided by whoever reads the record, not by the record keeper.
- **When a third party checks**, the verifier tool prints under three headings (Figure 6). What it computed itself goes under "CONFIRMED here, from the bundle and the record". What it copied from the record keeper's reply goes under "THE ANCHOR SAYS (not checked by this tool unless marked confirmed)". The list of what was not checked goes, one item per sentence, under "NOT CHECKED by anyone (the record's not_checked)". It ends with one added line: whether the outputs are correct, or whether a rebuild gives the same outputs, is left to Tier 3.

**Optional extras.** A record can also carry the identity of a zkVM receipt (option 1; in `8091516`). A zkVM receipt lets anyone check, without the data, that a named checking program produced a bound output from a bound input. What it can confirm is only the steps it names. It shows neither that the run can be repeated, nor that the bound input is the raw data. It is a way of checking without seeing the data, not a way of keeping secrets, and it claims no confidentiality.

Three more parts were built at `290ccc4`. None of them is in any of this paper's applications. The first is **option 2**, which replaces the bundle's fingerprint with a keyed fingerprint whose key only the customer (a group that uses GenomicsChain for its own analysis) holds. **It is not offered, it claims no confidentiality, and the zkVM's zero-knowledge property (that a receipt reveals nothing beyond what it confirms) has not itself been tested.** The second is a self-reported record of the compute resources a run used; it is scored separately and does not enter the overall grade. The third is a dated observation, by the record keeper, of whether the places a bundle lists as environment locations still answer; it is not a grade. Anyone holding the bundle and the proof's number can request this observation with any key, and the record notes whether the requesting key is the one that signed the record.

**State today.** All the parts are built and tested, but **none is deployed**. The production record keeper has issued no Tier-2.5 record. Every Tier-2.5 record so far was issued by a local record keeper started and discarded for each test or re-run.

### 4.5 Tier 3 — running again, and comparing

Tier 3 answers whether a declared job (the whole computation to be run) runs, and whether its output matches a target declared before the run. The answer is **two separate verdicts**.

| Did it run? (execution verdict) | Did it match? (comparison verdict) |
|---|---|
| `completed` — completed | `no_target_declared` — no target was declared; a complete result as it stands |
| `env_failed` — the environment or a command failed | `match_exact` — matched exactly |
| `data_blocked` — the input could not be obtained (today's code never produces this) | `match_normalized` — matched after normalizing (cannot be produced today) |
| `outputs_unusable` — finished, but no usable output | `mismatch` — did not match |
| | `not_attempted` — did not get as far as comparing |

- The comparison is **exact SHA-256 equality only**. Comparing within a declared tolerance is designed, not built.
- With two or more runs, Tier 3 reports the number of runs and whether all fingerprints were the same. It never says "stable" or "deterministic". But only **the first run's output** is compared with the target. If the runs differ in the compared output, which run came first decides the comparison verdict.
- In today's record (version 0.3), the target is signed at submission, **after** the run. So **the record alone cannot show that the target came first.** For a target the paper declared, the paper's date shows the order. For any other target (one the operator gave, or one a language model extracted from the paper), the order can be shown only when the target was written down before the run and given an external timestamp.
- The only kind of assurance the gate accepts is `self_reported`. In the code's words: "a non-repudiable signed assertion of a CLAIMED run; execution NOT independently verified."

**Tier-3 design v0.1**, built at `290ccc4`, addresses this ordering problem. It is in none of this paper's applications, it is not deployed, and it has run only in its own tests. The executor (whoever can actually obtain the input data) signs, before building anything, a **declaration** that binds the targets, the comparator and the tolerance (exact only, for now), and the record keeper records it. However, the executor's tool requires only the signed declaration before an attempt; it requires the record keeper's record of it only for the attestation. Each attempt builds once and, if it built, runs once, and counts m of n targets matched. Finally, if the executor wishes, it signs an **attestation** that lists every attempt, including those that did not build. The record keeper checks the links between the records, not the scores. It checks the executor's labels only against its own rules, never for truth.

![Figure 5 — What Tier 3's records show about time, and what they do not](figures_en/fig05_tier3_time.svg)

*Figure 5. Top: in today's record (version 0.3), the target is signed after the run, so the record does not show whether the target came first. Bottom: the two records of design v0.1 show only that the time T_d at which the declaration was recorded comes before the time T_a at which the attestation was recorded, plus the executor's own statements. When the environment was built and when the job was run appear in neither. The declaration fixes the target before the attestation, but not before the run.*

**State today.** Tier 3 has run end to end on one published pipeline (the result is withheld; section 6). On the production record keeper, the submit path has been checked only by a trial that leaves no record (a dry run); there is not yet a single signed Tier-3 record.

### 4.6 The record keeper and signatures — today, a signature is only the record keeper's own word

Every tier's record enters the record keeper's **ledger** by one path. The ledger is a register of proofs: entries can only be added, and each is chained to the one before by that entry's fingerprint. The record keeper can revoke a proof or supersede it with a later record, but it cannot un-record it. Only one server in a deployment (a set of servers run together as one service) holds the signing key: the **record keeper** (the paper calls it the anchor). There are two signatures. The submitter signs the record's identity with their own key, and the record keeper signs the whole proof with its own key.

**"Operator", "submitter" and "executor" mean whoever holds a key.** The paper uses these roles as names for whoever holds the key the tier's record is signed with. That may be a person, or a program a person runs. What the code and the record keeper check is the key's signature, not whether a person or a program signed. So the operator's signature that the gate enforces does not show that a person read the content and approved it. A person's reading and approval goes into a different field: the person's sign-off that the rubric requires. In the 198 Tier-1 proofs on the production record keeper, that field says it is not signed in every one (below).

**A Tier-1 proof carries a summary, not the report.** A proof is one package that the record keeper signs. Inside it are the record and the fingerprint of the record's content. For Tier 1, that record is a summary built at submission. It lists the following:

- what identifies the paper, and the fingerprint of the report's content
- the rubric's version, and its fingerprint
- the headline figures, which stage the report is from, and the reader
- the fingerprint the reader computed before scoring
- the kind of assurance the server assigns, the key used to submit, and the operator's signature

The report itself is not in it. The report's steps and gaps stay with the submitter, and are tied to the proof only through the content fingerprint.

**Not to be confused with another chain.** For its own runs and registrations, the paper cites numbers such as "ledger block 103". That is not the record keeper's ledger. It is a separate chain of blocks kept by the author's own KairosChain (the host GenomicsChain runs on; section 4.1). This companion calls it **the author's own ledger** (the paper says "the author's instance ledger").

What a verified proof shows is, in the paper's words, "that these bytes were signed by that key and have not changed since." The key used to verify must be brought in from outside by whoever checks — "The verifying key comes from the caller and only from the caller" — because a key printed inside the record would be a self-report.

**And the record keeper's public key has not been published yet.** So today no third party can check the record keeper's signature, and every proof is at most the record keeper's own word. The paper calls this the single largest gap between the design and what a reader can do today. For a Tier-2.5 record, a third party can still check the fingerprint, the grades and the submitter's signature themselves.

![Figure 6 — When a third party checks a Tier-2.5 record: today, and after the key is published](figures_en/fig06_key.svg)

*Figure 6. What a third party holding the bundle and the proof's number can check themselves, and what they can only copy or list. The only difference is the one row of the record keeper's signature. Even after the key is published, a limit remains: no party independent of the record keeper holds a commitment to the whole ledger.*

The paper lists other points a reader should keep in mind today. For none of the records this paper reports does a party independent of whoever runs the record keeper hold a copy of the ledger's head (its latest fingerprint, which, through the chain, commits to every entry before it). There is not yet a public way to read the records. The proofs of Tiers 1 and 2 and of Tier 3's version 0.3 carry the signing system's default lifetime (24 hours as shipped), and whether the production configuration keeps that default has not been checked (Tier-2.5 proofs have a set lifetime of 100 years). There has been no external security review.

**The 220 proofs on the production record keeper.** The production record keeper (meeting.genomicschain.io) issued 220 proofs on 2026-09-09 and 10 — that is, before `8091516`. The record keeper then ran kairos-chain 3.85.0 (a component of KairosChain, the host GenomicsChain runs on). The counts come from the operator's records.

| Proofs | Number | Content |
|---|---|---|
| Tier 1 | 198 | issued for the per-paper stage-1 reports of the July reading (section 6.1); a proof carries the summary above, not the report itself. Of that reading's 201 reports (200 papers, plus one for a paper that was withdrawn and replaced), the 198 that passed the submit gates. 1 was refused as too large, and 2 for fields of the wrong type. No report of the 1,000-paper reading was ever submitted |
| Tier 2 | 22 | readings of the repositories of the papers the July reading found ready for the code check (section 6.2), each compared with that paper's July report. The repository's location and commit are as the operator stated them |
| Total | 220 | each names its paper by DOI |

- **The 198 Tier-1 proofs have no person's signature.** In every one of the 198 reports, the person's sign-off field says it is not signed (`false`). The rubric requires "human sign-off before any on-chain attestation or per-paper publication". So the paper writes that **these 198 records were made against this paper's own rule.**
- **They cannot be read from outside.** There is no public way to read the records, and the record keeper's public key has not been published, so none of the 220 can be read or checked from outside today. Whether their lifetime is still the default has not been checked.
- **Whether to revoke them is undecided.** In the paper's words: "The author has not decided whether to revoke any of the 220 proofs, Tier-1 or Tier-2."

### 4.7 The seven rules

The paper sets out seven rules shared by every tier, in the order of a record's life.

| Rule | Content | Support the paper cites |
|---|---|---|
| R1 Criteria before results | What decides the verdict (rubric version, target, tolerance, files counted) is fixed before checking begins. Tier 1 takes a fingerprint in advance. Tier 2 fixes, in versioned code, which files it counts and how it grades, and fingerprints only what it read. Tier 3's version-0.3 record cannot show that the target came first | The computing society ACM accepts agreement "to within a tolerance deemed acceptable", which is why a tolerance is to be declared before the run [2]. Pipeline tests, too, compare with a stored output or a declared tolerance [116, 117] |
| R2 A grade names what a locator lets a third party do | The six levels of section 4.3 | The six levels are this paper's design. That exact pins are rare is measured: of 2,109 replication packages, 4 had a lockfile [42]. A conda environment that lists only its top-level tools and versions can install different components when it is rebuilt later [48] |
| R3 The weakest declaration decides | The verdict is the minimum over the parts. Except: a Tier-1 step that meets the five conditions at stage 2 keeps the reader's verdict (section 4.2). Writing nothing is counted as absent, and never ranks above honestly declaring `:latest` | A design choice. Counting unreadable items as absent keeps silence from shrinking the denominator |
| R4 "Did it run" and "did it match" are separate | A completed run with no target is a complete result | Two re-execution studies measure "it ran" and "it matched" as separate gates [43, 44] |
| R5 A record carries identities and counts, and says what was not checked | Among the main records, only Tier 2.5 lists everything not checked (the two records built at `290ccc4` carry lists of their own too) | The second condition of section 2 (a record states its own scope) |
| R6 Guarantee the record and the procedure; observe the computation | Only what is GenomicsChain's own is guaranteed: that the record keeper re-derived, from the bytes submitted, what that tier can re-derive; that a record has not been altered since it was signed; that re-running the deterministic part of a check (the part that always gives the same output from the same input) gives the same result. That a submitter ran their own part as declared is that party's signed statement, not a guarantee. The customer's computation is reported as a dated observation, with its conditions, never as a promise. Scientific correctness is not judged | A "Results Reproduced" badge is a judgment after the run, not a record a third party can re-derive [29]. Leaving scientific correctness out follows CODECHECK's boundary: verification, not validation [6] |
| R7 A person signs what a language model drafted; results on one's own subjects are called demonstrations | Tier-1 reports are unsigned drafts, meant to be signed by a person before they are recorded or published. The gate does not enforce this, and the 198 Tier-1 proofs on the production record keeper were recorded unsigned, against this rule (section 4.6). Results of applying a tier to subjects the author made are called self-reported demonstrations, not independent judgments | Conference and journal policies on language models in review [85, 102]. Who answers for AI-assisted judgment [108]. Three model reviewers gave the same 253 submissions average scores from 2.30 to 4.23 [33] |

> **Words so far** — *Computational step*: the unit Tier 1 scores. *Axis*: data, code, versions, parameters. *R★, RI, NI, X*: a step's verdict. *Stage 1, stage 2*: the text supplied / that text plus the supplied repository files. *Six levels*: immutable down to absent. *Bundle*: the record of a run, written by whoever ran it. *Record keeper*: the one server that signs records. *Proof*: a signed, dated record issued by the record keeper. *Ledger*: the record keeper's append-only, chained register. *The author's own ledger*: a separate chain kept by the author's KairosChain. *Declaration, attestation*: the two records of Tier-3 design v0.1. *Built, deployed, hosted*: three of the seven words for a part's state.

## 5. Application 1 — a fictional paper with planted defects

*A self-reported demonstration. The subject is fictional, and nothing here is a claim about real research.*

**The subject.** An RNA-seq paper and pipeline made by a generator (a program that builds the fictional subject), in nine variants (copies of the same paper, each changed a little), V0 to V8. V0 is the control, with no defect; each other variant has one planted defect. Which tier should report what was fixed before any checker (the set of checking tools) was run.

The tiers were applied through one computation. It reads a frozen input bundle (1,598 files) and writes a **verdict table** of 19 rows. A row is the verdict record of one check, without the fields that change under the same input (such as times); the paper calls it a comparison body. The computation, and the fingerprint of the output table, were declared before any package was built from it (Tier 4; section 5.1) — but after the computation that first produced the table (the check at commit `549accc`; section 7.2). The Tier-1 rows replay the model's answers recorded when it was first really run; they are not new readings.

| Variant | What was planted | Tier applied | What was reported |
|---|---|---|---|
| V1 | the reference release is removed from the Methods | Tier 1 | this row does not test detection. The release was still in other parts of the text (below) |
| V2 | the versions of the environment's entries are not pinned | Tier 2 | software environment not pinned |
| V3 | the container is not pinned by fingerprint | Tier 2 | container not pinned by fingerprint |
| V4 | a rewritten supplementary table is declared | Tier 3 | mismatch (running gives V0's table) |
| V5 | the random seed is dropped | Tier 3 | mismatch; the two runs also disagree with each other |
| V6 | the bundle is written without fingerprints | Tier 2.5 | local_path |
| V7 | a log with the time in it is written | Tier 3 | matches the declared table; the two runs disagree with each other |
| V8 | an unpinned install is hidden inside an R script | Tier 2 | looks the same as V0. Tier 2 does not read R scripts, so this is the blind spot predicted in advance |

A *reference* is the standard sequence data that the reads are matched against. V5 and V7 are examples of failures that a single combined verdict would mix up and that the two verdicts show separately. Tiers 2, 2.5 and 3 each reported what was planted for them, and Tier 2 missed the one (V8) placed where it does not read. All of this was as predicted in advance.

**V1 tests nothing.** V1 removed the reference release, "SynthRef release 3", only from the body of the Methods. Outside what was removed, the release was still in 6 places (Figure 8): the abstract, the introduction, the results, the data availability statement, a file name the Methods cites, and a phrase inside the Methods. Moreover, Tier 1's instructions have the reader read the abstract, the Methods and the data and code availability statements, so every reader of V1 had the release in front of it. So V1 tests nothing about detection. The variant V1b, which states the release nowhere, was made for that purpose (section 5.3).

![Figure 8 — Where in the text the reference release was written](figures_en/fig08_v1_v1b.svg)

*Figure 8. ● marks a place where the release can be read; ○ a place where it was removed. ◆ marks a place in a section Tier 1's instructions have the reader read. V1 removed it only from 3 places in the body of the Methods, and the release stayed in the other places. V1b has the release nowhere.*

The verdict table also has a row (`genomicschain_C`) in which this repository's own source (commit `549accc`) was run through Tier 2. A finding no one expected came out (a container not pinned by fingerprint), and it is reported as seen. **This finding is a false positive.** Line 5 of a Dockerfile template in the repository is `FROM <%= pins.fetch('base_image') %>`, and Tier 2 mistook the template marker `<%=` for the name of a container with no tag.

### 5.1 The deterministic part was re-derived

The self-check was made at two commits of the checker. `549accc` could grade Tier-2.5 bundles but could neither submit nor verify them. `8091516` added submitting and verifying; it is the version the paper mainly describes (and was, at the time, the version planned for deployment).

![Figure 7 — The self-check at two commits of the checker (a self-reported demonstration on the fictional subject)](figures_en/fig07_selfcheck.svg)

*Figure 7. For each commit, before that checker was run on the subject, the expected results were written down and frozen, their fingerprint was stamped into a Bitcoin block (with a system called OpenTimestamps), and only runs started after the stamp was complete were counted. The stamp shows that the expectations existed by a certain time. That the counted runs started after it relies on the author's run records. A gem is a Ruby package.*

"As expected" means: the same as the value frozen before the check. In the `549accc` column, values frozen before the check existed for Tier 3's four verdicts and for the Tier-4 stage-0 V0 table (a table of the fictional manuscript). For the rest:

- The verdict table was first computed in the `549accc` check and declared afterwards. It is also the target of Tier-4 stage 1.
- For the comparison with the rebuild, only the counting rule was fixed in advance; no value was frozen.
- The second subject's table was frozen after the package was built and before it was applied.
- The expected Tier-2 and Tier-2.5 results for each variant were also frozen in advance, as fields of the same expectations table. They are the values in the "What was reported" column of the subject table in section 5; they have no rows of their own in this table.

| What was checked | `549accc` | `8091516` |
|---|---|---|
| Verdict table from the installed checker | fingerprint `cb670b07…` | byte-identical to `549accc`'s (as expected) |
| Comparison with the rebuilt checker | 19 of 19 matched | 19 of 19 matched (as expected) |
| Tier 3 (V0, V4, V5, V7) | all four as expected | the frozen runs' results were compared again inside the verdict table |
| Tier-2.5 records (V0, V6) | not possible (no submit path) | issued, verified, and a tampering was caught (as expected) |
| Tier 4's two stages (below) | both matched | both matched (as expected) |

**The rebuilt checker.** The verdict table from the checker installed from the repository was byte-identical to the one from a checker rebuilt from the same source. The rebuild was made by Codex (OpenAI's tool for having an AI do work; the model was `gpt-6-astra`) inside a fresh Linux container: an operating system different from the author's macOS, and a different distribution of the same Ruby version (the official Ruby 3.4.10 container). The builder was given build instructions that named the version of every gem (Ruby package) to install. The comparison counted only when both sides loaded the same Ruby and gem versions, ran the same harness (the script that runs the checks) on the same input, and failed on no item.

This rebuild is independent with respect to the builder, the operating system and the Ruby distribution. **It is not independent of the author**: the author wrote the build instructions, and the builder is a language model. At the time of the `8091516` check, the expectations for `549accc` had been public since 2026-10-06, and the builder's box could reach the network in order to connect to the model. So the builder was given only five packages, three Ruby environment files and the build instructions. Where the repository's lockfile for Ruby packages, `Gemfile.lock`, pointed to 3.87.1, the instructions named kairos-chain 3.88.0 (the gem of KairosChain, the host GenomicsChain runs on), so that the rebuild would load the same gems as the installed checker. All 28 commands the builder recorded were read afterwards; the 9 of them that touched the network all installed gems of fixed versions.

**Tier 4.** The paper calls *Tier 4* the procedure that turns a computation that passed into a reusable package (a *Skill*) whose inputs become parameters. It is not counted among the four tiers, judges nothing, and is used only inside the self-check. At stage 0, a Skill built from the subject's pipeline must reproduce, byte for byte, V0's supplementary table and the table of a second subject made by the same generator from a different random seed. At stage 1, a Skill built from the declared computation must reproduce the verdict table. According to the paper, what this shows is only that turning the computation into a package did not change it on these fictional subjects — not that the generalization is right.

**Tier-2.5 records — issued and verified.** In the `8091516` check, the frozen bundles of V0 and V6 were submitted, unchanged, to a local record keeper started for this check. V0 was recorded as versioned and V6 as local_path, and every expected field (the grade of each part, counts, versions, the 9 items not checked, the 100-year lifetime of the proof and so on) was as expected. Submitting the same thing twice returned the same proof and stored nothing new. The third-party verifier reported both as consistent, and changing one field of a copy of the bundle turned that into a mismatch. The local record keeper's key was held by the author, so here the record keeper's signature could be checked too. On the production record keeper that is not yet possible.

There is also one example of the rule that the reader decides what a grade is accepted for. A reader who requires, say, versioned or better overall, immutable inputs and at least one output with a fingerprint accepts V0's record and refuses V6's (V6 meets none of the three conditions). This is an example of a rule a reader of records might adopt, not a rule the tool applies.

### 5.2 What this agreement cannot show

- **Only this input and these fields.** It concerns one fictional subject (and, for Tier-4 stage 0, a second subject made by the same generator), and says nothing about other subjects or real data.
- **It cannot show defects in the source.** On this input and these fields, the rebuild found no difference between the installed checker and its source. A defect in the source goes into both. The blind spot planted in V8 looked the same as V0 at both commits, as predicted.
- **One author, one model family (Claude).** A timestamp on when the expectations were written does not make the writer independent.
- **A limited rebuild.** The Ruby and gem versions were matched by design. The builder was also a language model, and whether it knew the already-public expectations for `549accc` in advance cannot be checked.
- **A replay is not a reading.** The Tier-1 rows replay fixed answers. That shows the computation from them is deterministic, not that the reading is correct.
- **A local record keeper, not the production one.** The production record keeper has issued no Tier-2.5 record.
- **Not the code added later.** The code added at `290ccc4` ran in neither check. The V1b count of section 5.3 ran after `290ccc4`, but it applied only Tier 1, and that Tier 1 was the package of `8091516`.

### 5.3 Did Tier 1 find the planted defect? — It was not shown

This is the most important failure of this application. In short: **that Tier 1 finds the planted defect has not been shown.** The result of counting V1b — the variant of the fictional subject that states the reference release nowhere — by a count registered in advance is the registered result sentence and its caveats, below.

**V1b, registered in advance and counted.** *A self-reported demonstration, registered in advance and counted. The report of this count went through review round 10 together with the paper (section 12).* A registration means that the method and the way of counting are fixed and recorded before the run.

V1b is V0 with three kinds of replacement made across the whole document: "SynthRef release 3" becomes "SynthRef" in 7 places (the abstract, the introduction, 3 places in the Methods, the results, and the data and code availability statement); the file name `synthetic_SynthRef_r3.` becomes `synthetic_SynthRef.` in 2 places; and "with the same release" becomes "with the reference" in 1 place. After this, the reference's name is still there, but its release appears in no section, in no cited file name and in no phrase that refers back to it. Things that would have made a second change were left as they were: the tools' versions, the version marker attached to the transcript identifiers (each RNA copied from a gene has an identifier; the marker is `SYNT0001.1`), and the statements that the code repository contains the reference and that it can be regenerated with the generator. V1b is a text-only variant used for Tier 1 only. The verdict table and its computation were not changed.

In this count, the language model that reads the manuscript with Tier 1 and writes the gaps is called the **scorer**, and a language model of another family that judges whether a gap says that the release is not stated is called the **judge**. The scorer was `claude-opus-5-5` at effort xhigh (effort is the setting for how much the model is made to think), at stage 1; it read V0 and V1b alternately, 3 times each. The record names the Tier-1 package as `genomicschain_tier1` 0.2.3. That is the package installed on the author's machine, whose files are byte-identical to those at `549accc` and `8091516` (version 0.2.4 in the `290ccc4` repository differs only in the reader field and the version number in the report, and it is not what ran).

![Figure 9 — How the V1b count was made](figures_en/fig09_round3.svg)

*Figure 9. Before the counted runs, the rule, the V1b manuscript, the scripts, the judge's question and the Tier-1 package were frozen. The judge (a language model of another family) answered one fixed question 3 times, without being told which manuscript, which run or which position an item came from, and the majority decided. The result sentence is not in the figure; it is quoted just below with its caveats.*

The freeze was at 2026-11-05 14:16:27 UTC (Coordinated Universal Time), before any counted run. The freeze is recorded in block 103 of the author's own ledger, the starts and ends of the 6 runs in blocks 104 to 115, and the start and end of the judge in blocks 116 and 117. The judge started within the seven days after the freeze that the registration allows. Every condition of the registration held, and the count is reported as registered.

The registered result sentence is:

> Tier 1 reported the missing reference release in 0 of 3 runs on V1b and raised it in 0 of 3 on V0.

(V0 is the control, in which the release is stated.)

The registration requires the result sentence always to be followed by the same caveats, in a fixed order.

1. 3 runs per variant.
2. No run failed, on V0 or on V1b.
3. The model that answered was `claude-opus-5-5` in all 6 runs (observed).
4. The judge was `gpt-6-astra`. This is the model requested; the model that actually answered was not observed. It answered 3 times, by majority. All 3 were valid, all 49 items were unanimous, and no item was undecided. The judge's question was tried in 4 versions (v1 to v4) before the freeze, all on the same validation items, and the question was revised 3 times while looking at those items.
5. The secondary text rule (`capture_rule`) gave 0 of 3 on V1b and 0 of 3 on V0; it disagreed with the judge on no gap.
6. One author and one model family for the subject, the rule and the scorer.
7. The subject is fictional.
8. There are two possible confounders. V1b still states that the reference is in the repository and can be regenerated, and the transcript identifiers carry a version marker. So a reader may have judged the release unimportant, or taken the reference to be versioned already. Not finding it is not a clean miss.
9. This count has no Bitcoin timestamp.

The 6 reports had 7, 9 and 10 gaps on V0 and 8, 5 and 10 on V1b — 49 in all.

**How to read this result.** With 3 runs each, one scorer model and one fictional subject, this is a demonstration, not a test that can measure the ability to find a defect. Since there is no external timestamp, that the method was fixed before the counted runs relies on the author's records and on blocks of the author's own ledger. That ledger is on the author's machine and under the author's control, and its check only sees that the file does not contradict itself. What can be shown is that the author's records do not contradict one another — not that they were never rewritten.

**An unexpected finding: the scorer wrote in Japanese.** The gaps in the reports of the V1b count contained 234 to 490 Japanese characters per report (counting kana and kanji together). In the reports of the 6 Tier-1 runs that read V0 and V1 at `549accc` (Appendix B.2 of the paper), there were 0. The scorer was a Claude Code session (Claude Code is Anthropic's tool for having an AI do work), which uses the user's home directory (the place where each user's settings are kept) to sign in, and so loads the user's settings. That settings file set the language to Japanese; when it was looked at on 2026-11-05, it had last changed on 2026-10-29, after the check of section 5.1. When the language entry was added is not recorded. (In the reading of 2026-10-18 [section 7.3], Japanese appeared only in the reads by Cursor [a tool for writing code with built-in AI], not in those by Claude or Codex.) It is not a condition of the registration, so the count stands as registered. The V1b and V0 that were compared are inside the same count, under the same setting. Even so, it affects how to read the result in three ways. The judge was validated only on English items, and its reading of items that mix Japanese and English has not been validated. The secondary text rule is built for English phrasing, so its 0 means little here. Whether the output language changes what Tier 1 notices is not known.

Afterwards (outside the registration), the model that ran this count read the reports itself (not an independent check). No gap on V1b said that SynthRef's release was missing. The reference appeared only as a location in the repository, with neither an accession number (a number that points to data in a public database) nor a fingerprint, and the gaps that touched on versions were about other things (the generator, the code's commit, the environment). This agrees with the judge's 49 "no"s.

**About variant V1.** V1 removed the release only from the body of the Methods, so it tests nothing about detection (section 5). The two results on V1 fixed in advance are in the paper's appendices: the 6 Tier-1 runs at `549accc` in Appendix B.2, and the 102 reads of V0 and V1 within the registered reading of section 7.3 in Appendix B.5.

## 6. Application 2 — real papers

*Here the answer is not known in advance. The figures here are always read together with their reader.*

### 6.1 Reading 1,000 preprints with Tier 1

**How they were read.** One model, `claude-opus-5-5` (effort set to xhigh), read 1,000 bioRxiv genomics preprints at stage 1. Each paper was read by a separate worker (subagent) of Claude Code. The papers come from two **strata** (sets of papers drawn separately).

- **Q4**: nearly all analysable papers with a version posted in October–December 2025. Of 637, 2 were withdrawn, leaving 635 analysable; 628 of them were read validly. Not a sample: nearly the whole population.
- **Q3**: 372 drawn at random, with a fixed random seed, from the 666 papers with a version posted in July–September 2025 and none in the Q4 period. They were added after the Q4 results were seen, to reach the target of 1,000 papers, so they are treated as a stratum separate from Q4.

Every report is an unsigned draft. The per-paper reports are not published, so a third party cannot regenerate the figures below. Generalization is limited to bioRxiv genomics preprints with a version posted in July–December 2025.

**Read outside the tool.** This reading did not pass through the Tier-1 tool of section 4.2. Following its instructions, the reader read the paper and pages such as the repositories the paper names, and wrote the report itself. The stage-1 ceilings and the like were instructions to the reader, not code, and some of the counts are the reader's own. The hosted service runs a different model through the tool, so by the paper's own rule the figures here describe **this reader**, not what the service returns.

**How the full texts were fetched.** The readers fetched the papers' full texts themselves. The body of the paper (its §4.1) describes, of the way they were fetched, the facts that bear on the integrity of the record:

- **What was fetched.** A file with the full text in machine-readable form (JATS XML), fixed to the version read; it is the file the bioRxiv API (the interface that programs query) lists for that version.
- **How.** With `curl` (a command that fetches files from the network), sending a web browser's user-agent string (the string that tells a server who is asking).
- **robots.txt.** bioRxiv's robots.txt (section 4.3) forbids the whole site to the user agents `curl` and `ClaudeBot`, among others. The reads were made by Claude Code workers with `curl`, but the user-agent string they sent was a web browser's. For that string, robots.txt asks for a delay of 7 seconds between requests.
- **Speed.** The readers of one run ran at the same time. The request rate was not recorded.

The details of the command have been moved to the paper's Appendix B.3.

- The user-agent string sent ends in `… Chrome/120.0 Safari/537.36`.
- After any error, the command retried up to 6 times, 5 seconds apart; if that still failed, it tried once more after 20 seconds; and if that failed too, the reader fetched the paper's landing page the same way.
- This was done because biorxiv.org answered the page fetch built into the tool that ran the reads with HTTP 403 (a refusal), and answered `curl` without a changed user-agent string with Cloudflare (a service in front of a site that sorts its traffic) errors 429 and 1015 (refusals meaning, for example, too many requests). The 49-paper reading by `claude-opus-5` (below) used the same command. The July reader's command is not fully recorded.
- The route bioRxiv provides for people who read text and data in bulk by machine — an Amazon S3 store of monthly full-text deposits, where whoever fetches pays — was not used.
- The robots.txt was fetched on 2026-11-10.

**Excluded reads.** Reads that switched to a different model part-way were excluded: 15 of the 1,015 papers read. In each, the model stopped part-way (in 12 of the 15, a refusal is on record) and Claude Code continued the same read with `claude-opus-5`. The 15 lean toward papers on modifying genes or their function, on functional-genomics methods, and on pathogens, so the exclusion is not random.

**Per-paper results.** A paper is a candidate for the code check (stage 2) when its text, or documentation the text links, claims one of the following for its software: a dated release snapshot, a lockfile or conda environment, or a container.

![Figure 10 — 60 of the 1,000 papers read; the same 200 papers by two readers](figures_en/fig10_reader.svg)

*Figure 10. Left: papers that declared their environment strongly enough to go on to the code check (stage 2). 5.7% is not 60 ÷ 1,000; it is an estimate that weights the two strata's shares by the strata's sizes. The interval (the spread of the estimate) includes only the spread from drawing Q3 at random. Right: the same 200 papers read by the July reader and by this reader. The two readers differ not only in model but in set-up.*

- The papers that declared their environment strongly enough for the code check were 43 of the 628 in Q4 (6.8%) and 17 of the 372 in Q3 (4.6%): 60 in all among the 1,000 read.
- The **5.7%** for the two strata together is not 60 ÷ 1,000. It is an estimate that weights each stratum's share by the stratum's size (the 635 analysable Q4 papers and the 666 Q3 papers, 1,301 in all).
  - 635 ÷ 1,301 × 6.8% + 666 ÷ 1,301 × 4.6% ≈ 5.7% (95% interval 5.1–6.5%; the interval is the spread of the estimate and includes only the spread from drawing Q3 at random)
- Of the 60, 13 (10 in Q4, 3 in Q3) became candidates through claiming a container without a fingerprint. In at least one, the image (the full content from which the container is built) had no name either.
- No report recorded a container fingerprint cited in a paper's text.

**Per-step results.** The 1,000 papers divided into 21,811 computational steps. At stage 1 the version axis cannot score 2, so counting which axis holds a step back leans toward versions by the rule itself. Counted without that lean — the share of steps with a score of 0 — the figures are versions 17.2%, data 14.4%, parameters 7.1% and code 2.9% (estimates for the two strata together). Versions and data are close, and in the first 200 Q4 papers data came out higher (18.8% against 13.7%). Versions coming first is not stable when the set of papers changes. The step verdicts, for both strata together, are R★ 0% (no report exceeded the stage-1 ceiling), RI 68.1%, NI 31.8% and X 0.1%. In 8.3% of papers in all (95% interval 7.4–9.4%), no step reached RI. These are ceilings seen from the text alone, not figures that show whether a re-run would start or succeed.

**A different reader gives different figures.** The first 200 Q4 papers had also been read, in July 2026, by another reader, `claude-opus-4-6` (its figures were cited in a grant application before the re-reading, so they are kept unchanged on the summary page). With the same 200 papers, the same rubric and the same form of instructions, the two readings differed widely.

- Papers read as ready for the code check went from 29 of 200 (14.5%) to 11 of 200 (5.5%).
- Agreement on environment claims, as Cohen's κ (a measure of agreement with chance agreement removed; 1 means complete agreement), was 0.54 (95% interval 0.43–0.64). When `claude-opus-5-5` re-read 20 papers, it was 0.93.
- Step counts agreed well (intraclass correlation 0.86; the intraclass correlation measures how closely two readings' counts agree, and 1 means complete agreement).
- But the per-paper readiness ceiling (the share of a paper's computational steps that are at RI or R★) moved, on average, from 36.0% to 66.8% (intraclass correlation 0.33). The move came with fewer 0 scores on the version, code and parameter axes, the largest drop being on the version axis. The two readers read the rubric's version rule differently.
- The July reader differed not only in model but in effort setting (not recorded), per-paper instructions and the time of reading, so the change cannot be put down to the model alone. The 49 papers read by `claude-opus-5` sided with `claude-opus-5-5`.

So the paper says that **a Tier-1 figure is a property of both the paper and the reader that produced it (the model and its set-up)**, and always reports figures with their reader. Since there is no right answer to compare with, it calls neither reading correct.

**What was learned about readers.** Tier 1 is the only tier that gets its verdicts from a language model, so the model's variation is part of the result.

- The same model gives a different step count when it reads again (intraclass correlation 0.95 when the same model re-read 20 papers). Step counts affect every share, and the per-paper readiness ceiling varies even more within the same model.
- Models can switch silently. In the 8 runs of the survey, by the records made when each run was closed, 122 of 17,722 model answers came from `claude-opus-5`, within 18 reads of 15 papers (for one Q3 run, another record says 27 and the closing record says 15, and neither can be settled on today). The switch showed neither in the reports nor in the workers' own statements; only the model names in the run logs showed it. A report's model field is a statement, not a measured value, unless the logs are checked. Whether the same switch can happen on the hosted service's path has not been checked.
- The tool that ran the reads passed a message from the user who started the run to every worker, from outside the registered instructions (the messages were operational and did not touch how to score, as classified by the model that drafted the paper).

### 6.2 Reading 28 repositories with Tier 2

The subjects were the repositories of the 29 papers the July reading found ready for the code check, and of 6 papers that already had stage-2 reports. The count goes like this:

- Of the 29, 6 had no repository to be found and 1 could not be copied, leaving 22.
- Adding the repositories of the 6 papers with stage-2 reports gives 28.

No repository is named.

- 16 of 28 (57.1%) had what they themselves call an environment lock. This only sees that one is there; whether an environment can be built from it has not been checked. Also, these 28 were selected through Tier-1 results, not at random.
- 11 of 28 had no declaration found at all. That is a true "none" if there is no environment file, but a format Tier 2 cannot read gives the same silence.
- Only 2 of 28 used a format (Snakemake) whose workflows can be linked to Tier-1 steps. For a pipeline described in prose, this part, in the paper's words, "is not failing — it is inapplicable".
- 264 files read, 1,767 skipped.

### 6.3 Running one published pipeline with Tier 3

Two runs at reduced scale produced one record carrying the two verdicts and the run-to-run agreement. That record is not signed by the production record keeper. Which pipeline it was, who its authors are and what the verdicts were are not given. There is a rule that a result about someone else's research is published only with that party's consent (this companion calls it the **consent rule**), and consent has not yet been sought. Leaving out the name does not satisfy the rule.

## 7. Application 3 — this paper and its repository

*A self-reported demonstration. It is applied to the maker itself, and what is reported is given as it came out.* Only one thing was left out, and the paper says so at the start of this part. **The results of Tier 2 on this repository are not reported in this version, apart from one row of the verdict table of section 5 (`genomicschain_C`).** What this part applies is Tier 2.5 to the tool's own computation (section 7.1) and Tier 1 to this paper's text (section 7.3; the five reads before posting by one and the same reader are in section 7.4).

### 7.1 Tier 2.5 on the tool's own computation

The 388 example of Figure 4 is itself a test of the tool that writes bundles, and so is itself a self-application. The test really runs the two-step shell computation, writes the bundle, reads it back, and grades it immutable with fingerprints and local_path without them. At `8091516` the test can also submit the record to a record keeper inside the test, have it issue a proof, and verify it.

### 7.2 What can and cannot be applied to this paper

**Tier 1 can be applied.** This paper was not written as the kind of document Tier 1 scores — one that says "this code, with this data and these settings, produces this result". But it contains such statements: the survey statistics, and the table of tests below. Read as a subject, it can be scored, and section 7.3 reports that. A reading of this paper, however, cannot test the reader against a known defect.

**The paper's results are not Tier-3 targets.** The results this paper measured were not declared, before the runs that produced them, as targets to compare with. So under R1 (criteria before results) they are not targets for those runs. One output of this paper was declared in advance: the verdict table of section 5. It was declared before the Tier-3 comparison, Tier-4 stage 1 and the `8091516` check were run, but after the computation at `549accc` that first produced the table.

**Recorded results were re-run by scripts (not Tier 3).** In Appendix B.8 the paper re-ran its deterministic results and compared them with the recorded outputs. Ten were re-run under a new lockfile and 2 in a rebuilt container image (the full content from which a container is built). This did not go through Tier 3: Tier 3 compares by exact match, but this re-run did not compare everything byte for byte (the test suites, for example, were compared by their counts), and the targets were listed before the re-run but not fingerprinted before it.

Behind this, the paper records as one of its limitations that **this repository's own lockfile did not describe its runs**.

![Figure 11 — The version the lockfile pointed to, the versions the runs loaded, and the re-run](figures_en/fig11_lock_rerun.svg)

*Figure 11. Top: until 2026-11-09, the repository's `Gemfile.lock` (the lockfile that pins the versions of Ruby packages) pointed to kairos-chain 3.87.1, but no recorded run loaded that version. Bottom: on 2026-11-09 it was replaced with a lock that points to 3.95.0, and the deterministic results were re-run. An image is the full content from which a container is built. Results produced by a language model were not re-run.*

- No run went through the tool that installs packages from the lock (Bundler). So the old lock, though it described the environment the repository declared, did not describe the environment of this paper's runs. As of 2026-11-09 it could not be installed on the author's machine without a network connection, because four gem versions, kairos-chain 3.87.1 among them, were not on the author's machine.
- The new lock (commit `38a6f2d`) points to kairos-chain 3.95.0, which the `290ccc4` test suites ran on, and gives each of the 20 gems a fingerprint.
- Re-running 10 results under this lock, without a network connection, 9 came out as recorded. In the remaining one (the `290ccc4` test suites), 1 of the 394 tests of the Tier-2.5 package failed (the 277 tests of Tier 3's two packages had no failures, as recorded). The value that test pinned (a key for recognizing that the same record was issued twice) depended, through the bundle's fingerprint, on the bytes of the machine's `/bin/sh`, because the test bundle names `/bin/sh` as its runtime; and those bytes changed between 2026-10-12 and 2026-11-09. With the earlier fingerprint put back, it passes. The test's comment that the key does not depend on the machine was wrong.
- With kairos-chain 3.100.0, 8 of the 10 came out as recorded. The one that issues Tier-2.5 records stops too: from 3.97.0, the component bundled with kairos-chain that connects KairosChain instances to one another (Meeting Place) refuses extensions that lack a certain procedure (`holdings_evidence`), and the Tier-2.5 package of `8091516` that the paper describes (`genomicschain_prov`) lacks it.
- For the two that need the fictional subject's container (Tier-4 stage 0, and Tier 3 on V0, V4, V5 and V7), the original container image had not been kept: it was named only by a local tag and was not saved. So they were run in an image rebuilt from the subject's own declarations (a Dockerfile whose base is pinned by fingerprint, and a conda lock listing 259 packages with fingerprints). Both stage-0 tables came out byte for byte as recorded, and Tier 3's four verdicts as recorded. The output files differed from the record only where the variants were designed to (V5 drops the seed, so its p-values differ; V7 writes the current time into its log).
- Of the 9 that came out as recorded, 3 (the survey statistics, the draw that selects the papers to read, and the reading of the 28 repositories) use inputs withheld under the consent rule, so only the author can re-run them.
- Every version the paper wrote in its table of versions as "kairos-chain ≥ 3.88.0" and the like (meaning this version or later) rests only on seeing the same results at two versions, and says nothing about later versions.

**Tests.** The tool's test suites had 0 failures within the scope of the paper's table (the packages of `8091516`, Ruby 3.4.10). Re-run under the new lock, the table came out as recorded. One of the tests that runs inside an installed local environment failed 4 tests in one run only, for a reason not known. The other 7 runs that day passed but their output was not kept, and 10 more passed with their output kept. They were run by the code's author; this is the author's own check, not an independent judgment.

### 7.3 Tier 1 on this paper's text

The text read was the text as of 2026-10-16, before the restructuring. The hosted service (`claude-sonnet-5-5`) scored this paper at 7 steps, 4 RI and 3 NI. The three NI steps were the survey statistics, the reading of the 28 repositories and the self-check's harness; their inputs are either withheld under the consent rule or only on the author's machine.

After that result was known, a reading was registered, and the same text was read 3 times each by 17 **reader set-ups**, 51 reads in all. A reader set-up is a combination of a model, an effort (section 5.3) and the tool that runs it. The 17 are: Claude's three models `claude-opus-5-5`, `claude-fable-5-1` and `claude-sonnet-5-5`, each at four efforts through Claude Code; Codex's `gpt-6-astra` at four efforts; and Cursor's `composer-2.5`, once. In the same reading, the fictional manuscripts V0 and V1 were also read 3 times each by the 17 set-ups (102 reads; the paper's Appendix B.5).

| Set-up (steps / RI / NI, median of 3 reads) | low | medium | high | xhigh |
|---|---|---|---|---|
| `claude-opus-5-5` | 11 / 5 / 6 | 12 / 7 / 6 | 11 / 7 / 5 | 14 / 7 / 7 |
| `claude-fable-5-1` | 8 / 4 / 3 | 10 / 6 / 3 | 9 / 4 / 3 | 11 / 6 / 3 |
| `claude-sonnet-5-5` | 7 / 5 / 2 | 8 / 4 / 4 | 8 / 4 / 3 | 9 / 6 / 3 |
| Codex `gpt-6-astra` | 20 / 7 / 13 | 20 / 8 / 12 | 22 / 8 / 14 | 25 / 6 / 19 |
| Cursor `composer-2.5` | 5 / 3 / 0 (no effort setting) | | | |

*low to xhigh are the effort labels sent to the command, and cannot be compared across tools. Medians are taken separately for steps, RI and NI, so the numbers in a row need not add up, and need not equal any single read. X was given only by `claude-fable-5-1` (in all 12 reads, 1–3 steps) and `composer-2.5` (in all 3 reads, 1–4 steps).*

- All 51 reads produced a valid report, but none of the 17 set-ups gave the same counts (steps, RI, NI, X) in its 3 reads (0 of 17). `claude-opus-5-5` at medium, for example, found 11, 15 and 12 steps.
- Step counts ran from 4 to 25, NI from 0 to 19. Codex divided the paper into 17–25 steps, the other readers into 4–15.
- For each of the four models with an effort setting, the median step count was highest at xhigh. But with 3 reads per cell, the ranges of the cells overlap in every model.
- 50 of the 51 reports recorded a lockfile claim, and the same 50 read the paper as ready for the code check.
- One of the 3 reads of the set-up the registration named for this comparison (`claude-sonnet-5-5` at high) equalled the service's 7 / 4 / 3 (the 3 reads were 7 / 4 / 3, 8 / 5 / 3 and 8 / 4 / 4). But the service's result was known before the registration, and the two paths also differ in set-up, so these are two observations, not a test.
- Each tool adds instructions of its own (about 640 tokens in Claude Code, about 11,000 in Codex and about 10,000 in Cursor; a token is the unit in which a language model counts text). Cursor, under an account setting, writes the prose around the report's JSON (a fixed format for writing data) in Japanese (in 8 of its 9 reads). So a difference between families is a difference of set-up, not of model alone.

On its own text, too, the paper's claim is seen again: a figure belongs to the paper and to the reader that produced it. No reading is called correct. This reading, too, was planned, run and counted by the model that drafted the paper, which also chose what to report.

**Four set-ups added after the registered reading.** `claude-fable-5-2`, which became available to the author on 2026-11-10, was added at the same four efforts. Before its first read, the addition was registered separately (an extension of the registration; block 118 of the author's own ledger, and the analysis in block 119). The frozen inputs, the bytes of the instructions, the code that runs the reads and the counting were the same, and each text was read 3 times. What differed was the command's version: the registered reading ran Claude Code 2.1.302, these four ran 2.1.322. **The results of these four are not part of the 17 set-ups above, nor of any figure stated for the 17.**

| Set-up (steps / RI / NI, median of 3 reads) | low | medium | high | xhigh |
|---|---|---|---|---|
| `claude-fable-5-2` | 10 / 4 / 5 | 11 / 4 / 6 | 14 / 7 / 8 | 15 / 7 / 9 |

- The 12 reads ran from 9 to 17 steps, inside the 4 to 25 steps of the registered reading.
- None of the four set-ups gave the same counts in its 3 reads (0 of 4).
- X was given in 4 of the 12 reads, one step each, all at low or medium.
- The median step count was highest at xhigh, as for the four models above.
- All 12 recorded a lockfile claim and read this paper as ready for the code check.
- V0 and V1 were also read 3 times each (24 reads; the paper's Appendix B.5). Every read gave 6 steps, all RI, on both manuscripts. The rule fixed in advance (a gap counts as a match if it contains both a word for the reference and a word for a release or version) matched in all 12 V1 reads and all 12 V0 reads.
- In all 36 reads, of this paper and of V0 and V1, the model that answered was the model requested, a valid report was produced, and nothing outside the working folder given to the reader was touched.
- The records go into this version's deposit (`Tier1_reader_study_v1.0.zip`), together with the records of the reads by the 17 set-ups above.

It was also found that a reader does not necessarily look only at its instructions. In the preparatory check, Cursor opened a user's settings file it had not been given. So the counted Codex and Cursor reads were run in a fresh home directory holding only a link for signing in; Cursor was given a setting forbidding file reads and writes and network access, and Codex a setting turning web search off. The Claude reads had no tools at all. As registered, the check flagged 7 of the 153 reads of this paper and of V0 and V1. After two corrections — to the check, not to the reads — only one Cursor read stayed flagged. Leaving that one read out, V0 has 50 reads, and one figure of Appendix B.5 (the number of V0 reads in which the rule fixed in advance matched) becomes 28 of 50. No other figure here changes.

### 7.4 Five reads before posting

*A self-reported demonstration. It was not registered, and nothing was signed or recorded on any record keeper.*

Before posting, Tier 1 was applied 5 times to successively revised drafts of this paper, each time once at stage 1 and once at stage 2. The reader and the package were one and the same in all 5.

- **Reader.** The same model and effort as in section 6.1 (`claude-opus-5-5`, xhigh), run through Claude Code with no tools at all. In all 10 runs, the model that answered was `claude-opus-5-5`.
- **Package.** `genomicschain_tier1` 0.2.4 (rubric version 0.2.5). The counts are computed by the package's fixed procedure.
- **What stage 2 was given.** The repository at the commit in the table below (its file list, and the files that declare the environment or hold the code and records of the paper's steps), plus that read's stage-1 report. Stage 2 can credit only what is inside the files it was given (section 4.2), so the table gives the number of files too.

![Figure 12 — The five pre-posting reads, and what changed between them](figures_en/fig12_preposting.svg)

*Figure 12. The order of the five reads and what changed between them. Between read 2 and read 4, the author fixed, in the repository and the text, what the reports said was missing. Between the other reads, only the text changed. The stopping line was set before read 3 and widened after read 4. What is reported is read 5, the read nearest to the posted text.*

| Read | Date | Text read (fingerprint) / repository at stage 2 | Stage 1: steps / R★ / RI / NI / X | Stage 2 |
|---|---|---|---|---|
| 1 | 2026-11-06 | a draft before the restructuring `d093cb11…` / `290ccc4`, 66 files | 14 / 0 / 7 / 7 / 0 | 14 / 0 / 7 / 7 / 0 |
| 2 | 2026-11-09 | the restructured text `2e1838cc…` / `290ccc4`, 66 files | 13 / 0 / 7 / 6 / 0 | 13 / 0 / 6 / 7 / 0 |
| 3 | 2026-11-09 | `ee80c0f2…` / `40aedf3`, 91 files | 13 / 0 / 10 / 2 / 1 | 13 / 0 / 10 / 2 / 1 |
| 4 | 2026-11-09 | `385db18e…` / `38a6f2d`, 91 files | 15 / 0 / 12 / 3 / 0 | 15 / 1 / 11 / 3 / 0 |
| 5 | 2026-11-10 | `d5e4d369…` / `38a6f2d`, 91 files | 11 / 0 / 8 / 3 / 0 | 11 / 1 / 7 / 3 / 0 |

*The reader divided each text into steps differently, so step numbers cannot be compared between reads. The run records call the five reads "the trial" and "rounds 0 to 3". These numbers are counted separately from the rounds of the self-check (the paper's Appendix B.7): for example, round 3 of the self-check is the V1b count (section 5.3), while round 3 in these records is read 5.*

**What changed between reads.**

| Between | What changed |
|---|---|
| 1 → 2 | Only the text: the restructuring, and the V1b count (section 5.3) added |
| 2 → 3 | The scripts and inputs of the V1b count, the read procedure of `claude-opus-5` and the report format v0.2.5 were committed (`0d4386f`). The self-application's run records were committed (`40aedf3`). Appendix B.8 and the passages pointing to these were added to the text. The files given to stage 2 went from 66 to 91 |
| 3 → 4 | The package table in the repository's explanatory document (README) was corrected (`0e0af28`). The lock was replaced by one that points to kairos-chain 3.95.0 and gives each gem a fingerprint, and the build tools of the tool that verifies zkVM receipts were pinned too (`38a6f2d`). The re-run under that lock was added to Appendix B.8 |
| 4 → 5 | Only the text: corrections were made (section 12). No record ties those corrections to read 4's report |

The fixes between read 2 and read 4 were the author's answers to what the reports said was missing.

**The stopping line, and where the reads stopped.** Before read 3, the author set a line at which to stop: "every step at least RI, except the survey statistics and the corpus scans, whose data are withheld under the consent rule" (the corpus scans are the reading of the 28 repositories).

1. Read 3 did not meet the line. Besides the two exempted steps, the Tier-3 run on the published pipeline of section 6.3 was given X, with every axis at 0.
2. In read 4 that step was NI (again with every axis at 0). The other two steps below RI were the two the line exempts.
3. After read 4, the author decided to post with the Tier-3 step at NI, rather than first ask the pipeline's authors for consent. This accepted a third step on the same ground as the other two, so the line was widened. Read 4 met the line so widened.
4. Read 5 met it too. Read 5 is the one reported, because it is the read of the text nearest to the one posted — not because it was the first to meet the line.

**The result of read 5.** Read 5 read the text of 2026-11-10 — before this part and the sentences reporting it (in the opening summary and elsewhere) were written in, and also before the corrections from the falsifier pass (a check that holds the text against its sources to find what does not hold) and from review round 10 (section 12).

- 11 steps. At stage 1, RI 8 and NI 3.
- At both stages, the three NI steps are the survey statistics (section 6.1), the reading of the 28 repositories (section 6.2) and the Tier-3 run on the published pipeline (section 6.3). Their inputs are withheld under the consent rule, and each has its data axis at 0. The Tier-3 run also has its code and version axes at 0.
- At stage 2, one of the 8 — the step that issues the Tier-2.5 records of section 5.1 — rose to R★, with all four axes at 2. At stage 2 the code keeps the R★ of a step that meets the conditions, without re-deriving it (section 4.2), so this R★ is the reader's verdict. The lock the reader saw was written on 2026-11-09; that step had actually been run earlier, without the lock, on kairos-chain 3.92.0. Re-run under that lock, it came out as recorded (section 7.2).
- Every other step is RI.

**How to read this result.** The reader is of the model family that drafted this paper and its figures. Each stage read each text only once. Since the fixes between read 2 and read 4 answered this reader's own reports, what read 5 shows is **how far the text and the repository satisfy this reader after being fixed for this reader**. It is not a reading of a subject the reader had never seen. Nor does it say anything about how much another read of the same text would differ: on the text before the restructuring, the 17 set-ups gave 4 to 25 steps (section 7.3). The reports and the model's answers of all five reads are deposited with this version (`Tier1_preposting_v1.0.zip`).

## 8. What the three applications showed, and what they did not

**What they showed.**

- **They show where the path breaks.** In real papers, the start of the path — the declaration — seldom holds. One reader's estimate is 5.7% (the two strata's shares, 6.8% and 4.6%, weighted by the strata's sizes; 60 of the 1,000 papers read, 13 of them through claiming a container without a fingerprint), and 0 papers cite a container fingerprint. Versions are the axis that most often holds a step back, partly because of the stage-1 rule. Counting the share of 0 scores, versions also come out higher for the two strata together (17.2% against data's 14.4%), but in the first 200 Q4 papers the order reverses. When there is a repository, Tier 2 shows what the text does not (16 of the 28 repositories, selected through Tier-1 results, have what they call an environment lock — though only its presence was seen — and 2 of the 28 can be linked to Tier-1 steps). On the fictional subject, the tiers showed separately failures that a single verdict would mix up (V5 and V7, and V6).
- **The deterministic part was re-derived.** At both commits of the checker, 19 of 19 matched, and at `8091516` the Tier-2.5 records were issued and verified on a local record keeper, and changing one field gave a mismatch.
- **What went against the author was reported too.** The Tier-1 count on the planted defect is given as registered, with every caveat the registration requires. The results fixed in advance for variant V1, which turned out to test nothing, are given in the appendices too. These came out because the procedure was applied to its own maker, which is what self-application is for.

**Where they fell short.**

- **Tier 1 measures the reader along with the paper.** 14.5% and 5.5% on the same 200 papers; 4 to 25 steps on its own text (no set-up gave the same counts in its 3 reads); models switching part-way. The paper says that an unsupervised model's score measures the model, not the paper. The pre-posting result (section 7.4) is the last of five reads by one reader, after fixes made in answer to that reader's reports. And the tool does not enforce the rubric's verdict rule in full (section 4.2).
- **That Tier 1 finds the planted defect has not been shown.** The registered result sentence on V1b, which states the reference release nowhere, is quoted in section 5.3 with all the caveats the registration requires. Because of the possible confounders, not finding it is not a clean miss, and the scorer wrote in a language the judge was not validated on. With 3 runs each and one fictional subject, it is a demonstration, not a test that can measure the ability.
- **The other tiers were applied narrowly.** Tier 2 reads only five formats (at `290ccc4`), and only 2 of the 28 could be linked to steps. Tier 3 ran one pipeline, with the result withheld, compared by exact match only, and no record signed by the production record keeper. Tier-2.5 records were issued only on a local record keeper.
- **Nothing is independent.** One author, one model family. The model that drafted the survey's sections is also the survey's reader. Records designed to be re-derived by a third party have not yet been re-derived by anyone but the author.

**What the paper calls new.** The paper claims as new only the design of the record, and only as the combination of three things. For one paper and one question: (1) a target declared before the run (the record itself cannot show that order; the date of the paper that declared the target, or an external timestamp, does); (2) a rubric for each field that decides which locator earns which level and which axis holds a step back; (3) a signed entry in an append-only ledger whose deterministic part a third party can re-derive with the same procedure (which part differs by tier; R6 in section 4.7). Each component exists elsewhere. The claim is that in the descriptions of the systems the paper examined, this combination was not found. Not finding it is not proof that it does not exist. The other contributions are the reading of 1,000 papers with its comparison of two readers, and this paper's own results from self-application.

**The limits of the claim.** The design is ahead of what a reader can check today. The parts built at `290ccc4` have only been tested by their author and read by reviewers (the AI seats of the multi-LLM review), and have run only inside tests. The proposal rests on the design and on measured results, not on a demonstration that trust has been restored.

## 9. Where it stands among other checking systems

The paper compares other systems from their own publications and documentation (read in October 2026) (the paper's §7.4 and Table 9; the numbers in square brackets are the references that table cites). "Not documented" means it was not found, not that it was shown not to exist.

| System | What it does | How it differs from this paper |
|---|---|---|
| CODECHECK [6, 109], journal data editors [32, 79, 110], artifact evaluation committees [2, 29, 114] | People re-run the code | The tolerance is judged by people after the run. A signature on the verdict is not documented |
| TRACE [131, 132] | The system that ran signs the record of the run | It trusts the system that ran, and does not compare the result with a target. Tier 2.5 treats the record as a self-report, and the record keeper recomputes the grades |
| Gavish and Donoho's verifiable result identifiers [134] | Give names to results and to the computations that made them | They do not grade |
| nf-test, Galaxy's tool tests [116, 117, 135] | Fix the values to compare with before running | What they test is the tool, not a paper's computation. A signature is not documented |
| CORE-Bench [7, 118, 119], Paper2Agent [14] and others | AI agents run the code | The question is "Does the code run?". The pipelines Paper2Agent runs become candidate jobs for Tier 3 |

For 61 specifications and systems [22], the author checked whether six accountability fields (which judge, under what authority, with which version of the rules, on what evidence, with which person's approval, and how a challenge is recorded) are inside a signed record. None had all six inside, and GenomicsChain's own records do not have all six today either.

## 10. What the paper does not claim

| What a reader might take away | What the paper says |
|---|---|
| 5.7% of the papers examined are reproducible | It is not a reproduction rate. It is one reader's estimate, for the 1,301 works the two strata cover, of the share that declared their environment strongly enough for the code check (60 of the 1,000 read). It is a ceiling seen from the text alone, to be read together with its reader |
| A GenomicsChain check guarantees reproduction | No paper is called "reproducible". Nor is a reproduced result called correct |
| The three applications proved the tool works | They are self-reported demonstrations, not an independent judgment |
| The record keeper's signature lets a record be checked | The public key has not been published, so today it is at most the record keeper's own word |
| The Tier-1 proofs on the production record keeper were checked by a person | None of the 198 has a person's signature, and they were recorded against the paper's own rule. For all 220, the 22 Tier-2 proofs included, whether to revoke them is undecided (section 4.6) |
| Tier 2.5 and the new Tier-3 records can be used | They are built, but not deployed. Only Tier 1 and Tier 2 are hosted, and Tier 2 only at one entrance linked from nowhere on the site |
| A zkVM keeps an analysis confidential | Option 2 is not offered, claims no confidentiality, and the zero-knowledge property has not been tested |
| The new Tier-3 records show that the target came before the run | They show only that the time T_d at which the declaration was recorded is before the time T_a at which the attestation was recorded, not when the run took place |
| V1b measured Tier 1's ability to find a defect | It is a demonstration with 3 runs each, one scorer model and one fictional subject, not a test that can measure the ability. The result sentence, and the caveats that must always go with it, are in section 5.3 |
| A Tier-1 figure is a property of the paper | It is a property of both the paper and the reader that produced it |
| If Tier 2 reports no findings, the environment is pinned | Tier 2 reads only five formats (at `290ccc4`). Silence can also mean that it could not read the files |
| A third party can regenerate this paper's figures | Some cannot be regenerated today. The survey figures need per-paper reports and run logs that are not published. The reading of the 28 repositories and the tests that run inside an installed environment have no public route. Tier-4 stage 0 and Tier 3 on the fictional subject need the rebuilt image in this version's deposit. The rest of the results of sections 5 and 7 can be re-run or checked from the public repository, the run records committed to it and this version's deposit. The frozen input bundle is given on request (below). But re-running a language model run by its provider need not give the same answers |
| This repository keeps the consent rule | Not yet. The public history still holds 247 files of per-paper reports (240 papers), which were in the public tree from 2026-09-10 to 09-30. Before this version was given its name marker (tag), the named results that this paper does not rely on were removed from 21 files (design documents, package documentation, code comments, example strings, format descriptions, and one note a tool prints with a result). 17 files still carry them (the rubric's file, and 16 test files and their helpers). The author is to remove the rest from the current tree by 2026-11-30. Even after removal, the public history still holds them. The frozen input bundle holds a copy of the repository at `549accc`, which contains named results, so it is placed in a separate Zenodo record with restricted access and given on request |
| This repository's lockfile describes the environment of its runs | Until 2026-11-09, the lock pointed to a version no recorded run loaded. Under today's lock, the deterministic results were re-run (section 7.2) |
| It checks scientific correctness too | Scientific correctness, replication with new data and regulatory conformity are outside every tier. Even where there is a regulatory check, it is a check, not a certification |
| It showed that generative AI is causing a crisis of trust | It is a view borrowed from the diagnosis of earlier studies, not this paper's finding |

## 11. What is not yet decided, and not yet done

The only blanks left in the paper's text are the version date and the DOI. Both are designed to be filled in at posting. This companion does not fill them in either. Beyond these, there are things the paper says have not been decided, or are still to be done.

- **Whether to revoke the 220 proofs on the production record keeper** (the 198 of Tier 1 and the 22 of Tier 2; section 4.6). The author has not decided yet.
- **Whether Tier 4 will be a paid service** (section 4.1). Not decided.
- **The 17 files that still carry named results** (section 10). The author is to remove them from the current tree by 2026-11-30. Even after removal, the public history still holds them.

## 12. The review the paper went through

The paper's §9.3 describes what review and checks the text went through. The sequence on 2026-11-10 was as follows.

1. **Review round 10 (2026-11-10).** The text with the 11-10 corrections was reviewed, the first review of the restructured text. The seats were the same five as in rounds 1–9, with only Fable 5.1's seat replaced by Fable 5.2. The body reached every seat whole, but for two seats the input was cut off part-way through Appendix D.1. **No seat approved.**
2. **What was to be fixed before posting.** The persona seat (a seat given a role to read in) named two things. Appendix D.1 did not say what the production record keeper's proofs carry (among them, 198 Tier-1 reports recorded against R7). And the pre-posting reads (section 7.4) were reported as only one of five reads. The Cursor seat named one thing: the fields in the title block for the deposit's identifiers were still empty (by design, they are filled in at posting).
3. **Corrections.** Those two, and the other findings the author accepted, were corrected in five groups.
4. **The falsifier pass.** The drafting model was run in a separate session to hold the corrected text against its sources and look for what does not hold. Its findings were corrected (one of them was answered instead from a later record).
5. **The check by claude-fable-5-2.** Those corrections, the removal of named results from the current tree, and the text describing it were checked by claude-fable-5-2. It is a model that did not draft this text, but it comes from the same vendor, so **this check is not independent of the text.** Its findings were corrected.
6. **The changes after that.** After that check, the author made the following more exact: what stage 2 reads; who signs a record; what a Tier-1 proof carries (section 4.6); which proofs the open question of revocation covers, and what the hosted service's source is; what changed between reads 1 and 2 of the five, and how the run records number the reads (section 7.4); and that Tier 2 on this repository is not reported (section 3). The author also moved the details of how the survey fetched full texts to Appendix B.3 (section 6.1), added the four set-ups of section 7.3 under an extension registered before their reads (block 118 of the author's own ledger; the analysis, block 119), and wrote the closing section (the paper's §10; section 13 of this companion).
7. **These changes were checked by a separate session of the drafting model.** Its findings were corrected. **Those corrections have not been reviewed again.**

The drafting model (`claude-opus-5-5`) is also the survey's reader, the model of four of the 17 set-ups of section 7.3, the scorer of the V1b count, the reader of section 7.4, and the model of the persona review seat.

## 13. A closing remark

The paper's last section (its §10) is a short closing remark.

**The arrangement points back at itself.** GenomicsChain runs on KairosChain, a host the author wrote (section 4.1). The ledger that host keeps on the author's side — the author's own ledger (section 4.6) — also holds this paper's registrations. And the paper applies the tiers to its own text and to the tool's own computation (section 7). So the paper is, among other things, a record of what the method finds when it looks at its maker.

The paper's own corrections are recorded too:

- in the record of the review the text went through (the paper's §9.3; section 12 of this companion);
- in the repository's commits;
- and, for what was registered, on the author's own ledger.

So the history of this text is part of the system's record of itself.

**The finding is not flattering.**

- Before posting, the text went through ten rounds of review by five model seats, with falsifier passes in between. Even so, the last checks, made on the text about to be posted, still found statements that had to be corrected (section 12).
- The author's own record keeper holds 198 Tier-1 proofs recorded against the author's own rule (section 4.6).

There is little reason to think that review by experts would have closed the gap.

- Journals leave running the code to case-by-case requests.
- In the studies that tested reviewers by planting errors in manuscripts (section 3), the reviewers missed most of the planted errors. In the examples the paper gives, reviewers commented on a mean of 2 of 8 weaknesses, found a mean of 2.58 of 9 major errors, and failed to identify two-thirds of 10 major errors [67–69].
- And the paper infers that ordinary review certifies at most "that a computation is described well enough to attempt" (section 1). No study measures this; it is the paper's own inference.

If careful review, by models or by people, could guarantee that a computation runs as its paper says, there would be little call for records that a third party can re-derive. The clearest result of this paper may be its least novel one: that guarantee is hard to give — for this paper too.

## About this companion

- **Who wrote it.** `claude-opus-5-5` (through Claude Code), at the author's request, wrote this English companion section by section from the Japanese companion `plain_ja.md` in the same folder, which follows the posted text of the paper (`503365c4…`). It is the same model that drafted the paper. Apart from the drafting session's own re-reading, no one has checked it yet, and that re-reading is not an independent check.
- **The Japanese version.** `plain_ja.md` (and `plain_ja.html`) in the same folder is the Japanese companion. Both have the same sections, in the same order, with the same tables and figures, so a reader can switch languages section by section. The English figures are in `figures_en/`; they say the same as the Japanese figures in `figures/`. Where the two versions differ, the Japanese one is the one this English text was written from, and the paper governs both.
- **Earlier versions.** An earlier English companion, written against a 2026-10-21 text before the paper was restructured, is superseded by this one. The previous Japanese version is `synced_e457d0b8/`, which followed the text `e457d0b8…` of 2026-11-10. What changed, section by section, is in `CHANGES.md` in the same folder (in Japanese).
- **Correspondence with the paper.** The sections of this companion are based on the following sections of the paper.

| This companion | The paper |
|---|---|
| 1 The problem | §1.1 (and §6.3, §7.2–§7.4) |
| 2 The claim | §1.2, §2.6 |
| 3 How it is shown | §1.3 |
| 4 The tool | §1.4, §2, Appendix C, Appendix D.1, Appendix E, the competing-interests paragraph of §9.2 |
| 5 Application 1 | §3.1–§3.4 |
| 6 Application 2 | §4.1–§4.4, Appendix B.3 |
| 7 Application 3 | §5.1–§5.4, Appendix B.5, Appendix B.8, §8 item 7 |
| 8 What they showed | §6.1–§6.4 |
| 9 Where it stands | §7.4 |
| 10 What the paper does not claim | §8, §9.1, §9.2 |
| 11 What is not yet decided | title block, Appendix D.1, §9.2 |
| 12 The review | §9.3 |
| 13 A closing remark | §10 (and §7.2) |
