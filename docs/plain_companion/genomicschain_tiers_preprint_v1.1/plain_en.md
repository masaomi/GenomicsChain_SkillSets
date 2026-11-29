---
title: "Does the code run as the paper says? — plain-language companion (English; synced to the posted text 19e36373)"
date: 2026-11-28
type: accessibility_companion
language: en
status: "Re-synced to the posted text. Reviewed, and checked by the author, before publication"
companion_of:
  title: "Does the code run as the paper says? A mechanical, contestable check for genomics papers, applied to a fictional paper, to 2,000 preprints and to itself"
  version: "1.1 (published on Zenodo on 2026-11-28)"
  file: docs/zenodo/genomicschain_tiers_preprint_v1.1/preprint.md
  synced_text_date: 2026-11-28
  synced_to_sha256: 19e363736ce8079482f09e52d6e83a3909a37b5589470696b247e9901050538f
  supplements_sha256:
    supplementary_S1_zkvm.md: b36cc045779fc0fb56669cb3d55489dede6e709b90c259ef9e641ee125a1f17d
    supplementary_S2_survey.md: 63030189a407edff072f22b6b624d0672199522fa022f7b7eb013244dffb865a
    supplementary_S3_medrxiv.md: 3deff0ffa8c522bcdf18cf27d76035378d51bdb2fe71cbe6fee9badced00fdff
  doi: "10.5281/zenodo.24635131"
author: Masaomi Hatakeyama
license: CC BY 4.0
deposited_on_zenodo: false
drafted_by: "claude-opus-5-5 through Claude Code, at the author's request. Mirrored on 2026-11-29 from plain_ja.md in this folder (version 1.1, synced to the posted text 19e36373): same sections, same order, same tables and figures. The Japanese companion was written by claude-opus-5-5 and claude-fable-5-2 from the version-1.0 companion the author had read and corrected by 2026-11-11 (CHANGES.md). Where the Japanese quotes the paper, the paper's original English is used here"
review: "On 2026-11-29 this companion went through a pre-flight check (by the drafting model in a separate context, so not an independent check) and one review round by language models from four makers (Anthropic, OpenAI, Google, Cursor). The author then checked it and approved its publication. The state of the paper's review is in 'How to read this companion' at the top and in the paper's §9.3"
sibling: plain_ja.md
replaces_order_of: docs/plain_companion/genomicschain_tiers_preprint_v1.0/synced_e791ce34/plain_en.md
sync_rule: >
  This companion follows the text with the SHA-256 above. Every claim here must be a claim that text makes,
  with the same limits. If the paper's text changes from that SHA-256, this companion must be checked again.
---

# Does the code run as the paper says? — a plain-language companion

Masaomi Hatakeyama · Genomics on Blockchain, Zurich, Switzerland  
© 2026 Masaomi Hatakeyama · License CC BY 4.0

This is a **plain-language companion**. The paper it accompanies is *Does the code run as the paper says? A mechanical, contestable check for genomics papers, applied to a fictional paper, to 2,000 preprints and to itself* (version 1.1). It was published on 2026-11-28 on Zenodo (a public archive that keeps research outputs and gives each a permanent identifier). Its DOI (a permanent identifier for a paper or a dataset) is [10.5281/zenodo.24635131](https://doi.org/10.5281/zenodo.24635131). According to the paper, the earlier version 1.0 was reviewed and then not posted. The companion retells the same argument, in the same order, in plainer words and with diagrams. It leaves the record of the review and the list of what is still undecided to the paper. **Where this companion and the paper differ, the paper governs.**

## Summary

**Background.** A published analysis can be re-run and still not be reproduced. The code may run, but whether it ran as the paper says is a different question. And nobody recorded beforehand what "as the paper says" meant. Almost all the evidence on this question is the self-report of whoever ran the analysis, and a reader has no procedure for checking it.

**Claim.** The paper argues that if checking is split into four narrow questions (tiers) and kept as mechanical records, it can show, in a form a third party can re-derive, how far a paper's computation can be reproduced and where the path from paper to result breaks.

**Tool.** GenomicsChain has four tiers, one for each place the path can break.

- **Tier 1** reads whether a paper declares, for each computational step, the data, code, versions and parameter values a re-run needs. A language model (AI that reads and writes text) drafts. The rules require a person's sign-off, but this is not yet enforced at submission, and the 198 Tier-1 records on the service's record keeper (the server that signs records) carry no person's sign-off.
- **Tier 2** grades, on six levels, how firmly the code pins its environment. It uses no language model.
- **Tier 2.5** grades the record of a run handed in by whoever ran the analysis. The signed record carries identities and counts, never the content of the record file. An identity here is not a person's identity but a set of values that points to a thing: for a record file, the fingerprint computed from its content by a named rule, the file's format, the versions of the rules applied and so on. The other three tiers can be run by a third party who has what they need; this one is done by whoever ran the analysis, on their own run. Its number is a decimal because it was added between Tier 2 and Tier 3 after Tiers 1 to 3 already existed.
- **Tier 3** re-runs the declared computation and reports separately "whether it ran" and "whether it matched a target declared in advance". The only comparison is an exact match. That the target came before the run cannot be shown from the record itself.

**Results.** The tool was run three times, each time on a different subject.

- **A fictional paper with planted defects.** Tiers 2, 2.5 and 3 reported what was planted. Tier 2 missed the one defect placed where it does not read. All of this was as expected in advance. An installed checker and a checker rebuilt from source by a different builder on a different operating system gave verdict records that were byte-identical once the fields that change under the same input were left out (19 of 19). Two Tier-2.5 records were issued on a disposable local record keeper and checked as a third party would. Whether Tier 1 notices something written nowhere in the text was also tested, but no conclusion could be drawn from this demonstration (section 5.3).
- **Real papers.** One reader read 1,000 bioRxiv genomics preprints (manuscripts made public before peer review) and estimated that, of the 1,301 works the two periods surveyed (July–September and October–December 2025) cover, 5.7% declare their environment strongly enough to go on to the code check (60 of the 1,000 papers read). On the same 200 papers, a different reader in July gave 14.5% where this reader gave 5.5%, so a Tier-1 figure is always given with its reader. The same model, in a changed set-up, read 1,000 medRxiv preprints and found 31 (3.1%). The two readings are set side by side and never pooled.
- **This paper itself.** With one fixed reader, Tier 1 was run six times on drafts. Between the second and the fourth read, the text and the repository were fixed in answer to the reader's reports. The last read (of the text as it stood on 2026-11-20) found 12 computational steps. Every step had what it needs at least partly declared, except the four whose inputs are withheld under the consent rule (the rule that results about other people's research are published only with their consent).

**Limits.** All three applications are self-reported demonstrations by the author, not independent judgments. No paper is called "reproducible". The public service is Tier 1. Tier 2 runs only at one entrance that nothing on the site links to and, with Tiers 2.5 and 3, is being prepared for release as a service (their present state is in section 4.1). The record keeper's public key has not been published, so no third party can yet check its signatures.

**Keywords.** computational reproducibility, genomics, provenance, attestation, BioCompute Object, artifact evaluation, transparency

*This summary restates the paper's Abstract, briefly and in the same order. The words that appear here (tier, mechanical, re-derivation, grade and so on) are explained in their own sections.*

> **How to read this companion**
>
> - **The text it follows**: version 1.1 of the paper's text (`preprint.md`). Its fingerprint is `19e36373…`. A fingerprint is a 64-character value computed from a file's content (SHA-256); if even one character of the content changes, the value changes. The `preprint.md` distributed on Zenodo has the same fingerprint. There are three supplements: S1 (the zkVM measurements), S2 (details of the bioRxiv survey) and S3 (details of the medRxiv reading).
> - **State of review**: the paper has been through a numbers check and through reviews by several language models (AI that reads and writes text): 10 rounds up to version 1.0, and 2 for version 1.1. Every reviewer was a language model dispatched by the drafting tool, not independent of it, and none of this is journal peer review. The corrections made after the last review, and the sentences written on 2026-11-26 and 11-28, have not been read by any reviewer. The full record is in the paper's §9.3. On 2026-11-29 this companion went through a pre-flight check and one review round by language models from four makers (Anthropic, OpenAI, Google, Cursor), and the author checked it and approved its publication.
> - Words in double quotation marks that come from the paper are quoted in its original English. A number in square brackets, such as [30], is the number of a reference in the list at the end of the paper.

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

The first, "re-derivable", is, the paper says, reproduction in the sense above (the sense used by NASEM, the US national academies) applied strictly to the record itself [1]. A record that meets both conditions can be contested with evidence rather than opinion. Not every tier, however, meets both conditions in full.

| Tier | The part a third party can redo with the same procedure | How the scope is stated |
|---|---|---|
| 1 | Only the computation after the language model's answer is fixed. The reading itself differs from run to run | In its own fields |
| 2 | The whole result (given the same files, the same interpreter version and so on). The repository's location and commit are as the submitter stated them | Only in part. Skipped files appear only as a count in the scan report; the signed record carries neither the count nor a list |
| 2.5 | The whole result (given the same record file and the same rule version) | Carries a fixed list of what was not checked |
| 3 | Computing the fingerprints of the given output files, and comparing them with the target. A re-run is a new observation each time | In its own fields |

An *interpreter* is a program that runs programs (such as Ruby or Python). A *commit* is the version of a repository at one point in time; it is called by a short name such as `8091516`.

**What the paper does not claim.** It does not call any paper "reproducible". It does not say that a reproduced result is correct: a wrong analysis can be reproduced faithfully. And it claims no more of any tier than that tier does.

> **Words so far** — *Tier*: a check that answers one narrow question. *Re-derivable*: apply the same procedure to the same input, and anyone gets the same record. *Mechanical*: criteria first, re-runnable, no interpretation, and what cannot be decided is left outside and recorded. *Scope*: what was checked and what was not. *Commit*: the version of a repository at one point in time.

## 3. How it is shown — three applications

To show the claim, the paper applies the tool three times, each time to a different subject. Each application tests something the other two cannot.

| | Applied to | What it tests |
|---|---|---|
| Application 1 | A fictional RNA-seq paper and pipeline, built with planted defects | Whether the tiers find what was planted. Whether their verdicts are re-derivable |
| Application 2 | Real papers. 1,000 bioRxiv genomics preprints, and, read separately, 1,000 medRxiv preprints in genetic and genomic medicine (Tier 1); 28 repositories selected through an earlier Tier-1 reading (Tier 2); one published pipeline (Tier 3; result withheld) | What is found where the answer is not known in advance. How much the finding depends on the reader |
| Application 3 | This paper and its own repository | Whether the procedure can be applied to its own author. What it finds there (the result of Tier 2 on this repository is not reported in this version, apart from one row of the verdict table of section 5) |

*RNA-seq* is an experiment that reads and counts the RNA in a sample to measure how active each gene is. *bioRxiv* is a server for life-science preprints (manuscripts made public before peer review), and *medRxiv* is a server for preprints in medicine and health.

**Why these three.** Planting defects in a fictional paper follows studies that measured what peer reviewers find by planting errors in a manuscript [67–69]. The two readings of 1,000 preprints each have a precedent in FAIRsoft, which scored tens of thousands of software tools against indicators [4]. Applying the tool to its own author is this paper's choice. The paper calls applications 1 and 3 **self-applications**: the author applies the tool to subjects the author made — a fictional paper built for the purpose, and this paper with its repository.

All three are **self-reports**. The author built the tool, chose the subjects and ran the checks. What they can show is that the procedure runs, and what it reports. They are not an independent judgment of the procedure. This companion calls this a **self-reported demonstration**.

## 4. The tool — four tiers and their records

### 4.1 Why four

The path from a paper to its result breaks at four places. There is one tier for each place.

![Figure 3 — The path from paper to result, and the four tiers](figures_en/fig03_path.svg)

*Figure 3. Each tier looks at one place on the path and answers one question. Only Tier 3 runs code. The "state" row at the bottom is the state the text of version 1.1 describes (unchanged from version 1.0).*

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
- **The evidence comes from two sides.** One side is the record that whoever ran the analysis keeps of its own run (Tier 2.5). The other is the checks other parties make of the paper, the code and a new run (Tiers 1, 2 and 3). When a check fails, the four records together show where the path broke. But even a record from every tier does not make a paper reproducible or its result correct.
- **Only Tier 1 calls a language model.** The tools of Tiers 2, 2.5 and 3 call no language model. Even in Tier 1, a language model writes only a draft of the steps, the scores and the gaps; the verdicts and the counts are computed again by the code (section 4.2). Outside the tool, a language model may extract from the paper the target that Tier 3 compares with, and a language model may propose the plan for building the environment. In that case the record shows neither the model's name nor that a person checked it.
- **A tier is not a level a paper reaches.** Each tier answers its own question with its own record. Tier 3 does not rank above Tier 1. A cheaper tier can, however, select what a costlier one is applied to: of the 28 repositories Tier 2 read in application 2, 22 belong to papers that a Tier-1 reading found ready for the code check.
- **The number 2.5.** Tier 2.5 was added after Tiers 1–3. The labels `tier1`, `tier2` and `tier3` are part of the claim strings inside signed records; renumbering the others would change what an existing label refers to. So the others were not renumbered, and the new tier was slotted in between as 2.5.
- **The two in the middle.** As section 1 showed, existing systems cluster at the two ends of the path. The paper says that the two middle tiers are where this design differs most (section 9).

**The code the paper describes, and the state today.** The paper mainly describes the code at commit `8091516` (12 October 2026). The parts that a later commit, `290ccc4` (21 October), added to Tier 2.5 and Tier 3 were used in none of the applications this paper reports. All four tiers are built and tested. The public service is Tier 1; Tier 2 has only one entrance, which is linked from nowhere on the site (section 4.3). Tier 2.5 is not running in production. For Tier 3, the production record keeper (the server that signs the service's records; section 4.6) has not yet signed a record. GenomicsChain intends to make Tier 2.5 and Tier 3 paid services at cost-covering prices, while Tier 1 and Tier 2 stay free (the author is its founder). GenomicsChain's parts run on KairosChain, an underlying system the author wrote. The state of each part is in the paper's Appendix D.1.

### 4.2 Tier 1 — reading the paper's text

Tier 1 reads whether a paper declares, for each **computational step**, what a re-run needs. A *computational step* is each distinct rule or tool invocation of the workflow file when the repository has one; otherwise, one run of a tool named in the Methods section. Lab-bench work is noted but left out of every ratio.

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

A report comes out as an unsigned draft. The rubric requires a person to sign before anything is recorded or published. But the gate that accepts records checks only that the sign-off field **is present**; it does not enforce a person's signature (for what followed, see section 4.6). The same paper can give different results from run to run, and from reader to reader.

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

At `290ccc4`, files such as `requirements.txt`, `pyproject.toml` and `Gemfile.lock`, and files ending in `.toml`, `.cfg` or `.json`, are read but have no format that interprets them. Files ending in `.py`, `.R` or `.sh`, `Gemfile`, and Nextflow, CWL and WDL files (all workflow formats) are skipped. So a Python project pinned only with pip, or a Ruby project pinned with Bundler, comes out with zero declarations (pip and Bundler are the tools that install Python and Ruby packages). Skipped files are reported only as a count in the scan report, and the signed record carries neither the count nor a list. Tier 2 results can be linked to Tier 1 steps only for Snakemake workflows (Snakemake is one workflow format; a Snakefile is a file in that format).

**The hosted service's entrance.** The service runs Tier 2 at only one entrance, /assess/draft-with-code. It takes an unpublished manuscript and a zip (a file that bundles and compresses other files) of its code. The manuscript gets the same stage-1 reading as at /assess/draft; the code gets Tier 2's reading and a comparison with the Tier-1 report. It is linked from nowhere on the site and is excluded in the site's robots.txt (a file that tells automated crawlers which parts of a site they may read), but anyone can use it. It signs nothing on the record keeper and records nothing. For this entrance the paper relied on the operator's service code, which has not been published. According to the entrance's own description, the code is only read on the service's own server and is sent to no language model; when a check succeeds, it is discarded together with the manuscript, and only fingerprints are kept, beside the reports. The manuscript and code of a failed run are kept, to find the cause. The submitter's IP address is stored with each assessment and is not currently purged.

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

**The receipts were made again under a new version.** The zkVM receipts measured for this paper (Supplementary S1) were made with version 3.0.6 of a zkVM called RISC Zero. RISC Zero then released version 3.1.0, together with a security advisory it rated "Critical". So the 15 computations of Supplementary S1 were proved again under version 3.1.0 (Figure 13).

![Figure 13 — Making the zkVM receipts again, from version 3.0.6 to version 3.1.0](figures_en/fig13_zk_reproof.svg)

*Figure 13. Left: the 15 receipts made with version 3.0.6. After the security advisory, the paper does not rely on them as proofs (they remain as the record of a measurement). Right: the 15 receipts made again with version 3.1.0, from the same checking-program source and the same inputs. All 75 rows registered before the start passed. Bottom: the checking tool the record keeper uses has only been moved to 3.1.0 on a branch that is not yet public, and no record has yet been issued with the 3.1.0 tool.*

All 75 checking rows registered before the start passed. The paper does not rely on the receipts made with 3.0.6 as proofs. The eight proofs of the yeast RNA-seq analysis took 22.8 hours, and the proof on the result of kallisto (a tool that estimates the amount of each transcript — an RNA copied from a gene) took 13.3 hours. Both the machine and the version differ from the earlier measurements (44.5 hours and 24.0 hours), so the paper assigns the difference to none of them. Of the results of Supplementary S1 that come from running without making proofs, the judging of the checking programs written by language models, the attack by a language model on ten of them, the table of error bounds on synthetic data and the cost breakdowns were not run again. The checking tool the record keeper uses is still pinned to 3.0.6 at the published commit, so it must not be put into production. The details are in section 12 of Supplementary S1.

Three more parts were built at `290ccc4`. One of them is **option 2**, which replaces every file fingerprint in the bundle with a keyed fingerprint. The customer (a group that uses GenomicsChain for its own analysis) makes the key, and the key never reaches the record keeper. The customer may hand the key to an auditor or to a Tier-3 executor. None of the three is in any of this paper's applications, and none is offered. That option 2 keeps anything secret is neither claimed nor tested (the paper's Appendix E.3.5).

**State today.** All the parts are built and tested, but **none is running in production**. The production record keeper has issued no Tier-2.5 record. Every Tier-2.5 record so far was issued by a local record keeper started and discarded for each test or re-run.

### 4.5 Tier 3 — running again, and comparing

Tier 3 answers whether a declared job (the whole computation to be run) runs, and whether its output matches a target declared before the run. The answer is **two separate verdicts**.

| Did it run? (execution verdict) | Did it match? (comparison verdict) |
|---|---|
| `completed` — completed | `no_target_declared` — no target was declared; a complete result as it stands |
| `env_failed` — the environment or a command failed | `match_exact` — matched exactly |
| `data_blocked` — the input could not be obtained (today's code never produces this) | `match_normalized` — matched after normalizing (cannot be produced today) |
| `outputs_unusable` — finished, but no usable output | `mismatch` — did not match |
| | `not_attempted` — did not get as far as comparing |

- A run that stops before its outputs are hashed has no result hash, which the record requires. So such `env_failed` and `outputs_unusable` verdicts cannot currently be recorded.
- The comparison is **exact SHA-256 equality only**. Comparing within a declared tolerance is designed, not built.
- With two or more runs, Tier 3 reports the number of runs and whether all fingerprints were the same. It never says "stable" or "deterministic". But only **the first run's output** is compared with the target. If the runs differ in the compared output, which run came first decides the comparison verdict.
- In today's record (version 0.3), the target is signed at submission, **after** the run. So **the record alone cannot show that the target came first.** For a target the paper declared, the paper's date shows the order. For any other target (one the operator gave, or one a language model extracted from the paper), the order can be shown only when the target was written down before the run and given an external timestamp.
- The only kind of assurance the gate accepts is `self_reported`. In the code's words: "a non-repudiable signed assertion of a CLAIMED run; execution NOT independently verified."

**Tier-3 design v0.1**, built at `290ccc4`, addresses this ordering problem. It is in none of this paper's applications, it is not running in production, and it has run only in its own tests. The executor (whoever can actually obtain the input data) signs, before building anything, a **declaration** that binds the targets, the comparator and the tolerance (exact only, for now), and the record keeper records it. However, the executor's tool requires only the signed declaration before an attempt; it requires the record keeper's record of it only for the attestation. Each attempt builds once and, if it built, runs once, and counts m of n targets matched. Finally, if the executor wishes, it signs an **attestation** that lists its attempts, including those that did not build. An attempt the executor does not list is invisible in the records. The record keeper checks the links between the records, not the scores. It checks the executor's labels only against its own rules, never for truth.

![Figure 5 — What Tier 3's records show about time, and what they do not](figures_en/fig05_tier3_time.svg)

*Figure 5. Top: in today's record (version 0.3), the target is signed after the run, so the record does not show whether the target came first. Bottom: the two records of design v0.1 show only that the time T_d at which the declaration was recorded comes before the time T_a at which the attestation was recorded, plus the executor's own statements. When the environment was built and when the job was run appear in neither. The declaration fixes the target before the attestation, but not before the run.*

**State today.** Tier 3 has run end to end on one published pipeline (the result is withheld; section 6). On the production record keeper, the submit path has been checked only by a trial that leaves no record (a dry run); there is not yet a single signed Tier-3 record.

### 4.6 The record keeper and signatures — today, a signature is only the record keeper's own word

Every tier's record enters the record keeper's **ledger** by one path. The ledger is a register of proofs: entries can only be added, and each is chained to the one before by that entry's fingerprint. The record keeper can revoke a proof or supersede it with a later record, but it cannot un-record it. Only one server in a deployment (a set of servers run together as one service) holds the signing key: the **record keeper** (the paper calls it the anchor). There are two signatures. The submitter signs the record's identity with their own key, and the record keeper signs the whole proof with its own key.

**"Operator", "submitter" and "executor" mean whoever holds a key.** The paper uses these roles in its procedures as names for whoever holds the key the tier's record is signed with. That may be a person, or a program a person runs. What the code and the record keeper check is the key's signature, not whether a person or a program signed. So the operator's signature that the gate enforces does not show that a person read the content and approved it. A person's reading and approval goes into a different field: the person's sign-off that the rubric requires.

**A Tier-1 proof carries a summary, not the report.** What goes into a proof is a summary built at submission (the paper it concerns, the fingerprint of the report's content, the rubric's version, the headline figures, the reader and so on), not the report itself. The report stays with the submitter, and is tied to the proof only through the content fingerprint.

**Not to be confused with another chain.** For its own runs and registrations, the paper cites numbers such as "the author's ledger block 103". That is not the record keeper's ledger. It is a separate chain of blocks kept by the author's KairosChain (the underlying system GenomicsChain runs on). This companion calls it **the author's own ledger**.

What a verified proof shows is, in the paper's words, "that these bytes were signed by that key and have not changed since." The key used to verify must be brought in from outside by whoever checks, because a key printed inside the record would be a self-report.

**And the record keeper's public key has not been published yet.** So today no third party can check the record keeper's signature, and every proof is at most the record keeper's own word. The paper calls this the single largest gap between the design and what a reader can do today. For a Tier-2.5 record, a third party can still check the fingerprint, the grades and the submitter's signature themselves. For the two records of section 5.1, however, it is the verifier tool at `8091516` that re-derives the grades. The later tool at `290ccc4` checks their fingerprints and signatures, but does not re-derive their grades.

![Figure 6 — When a third party checks a Tier-2.5 record: today, and after the key is published](figures_en/fig06_key.svg)

*Figure 6. What a third party holding the bundle and the proof's number can check themselves, and what they can only copy or list. The only difference is the one row of the record keeper's signature. Even after the key is published, a limit remains: no party independent of the record keeper holds a commitment to the whole ledger.*

Other points also limit a reader today. For none of the records this paper reports does a party independent of whoever runs the record keeper hold a copy of the ledger's head. There is not yet a public way to read the records. There has been no external security review (the paper's Appendix D.1).

**The 220 proofs on the production record keeper.** The production record keeper issued 220 proofs in September 2026. 198 of them concern the Tier-1 reports of the July reading (section 6.1), and 22 concern the Tier-2 reading (section 6.4). Each names its paper by DOI. The 198 Tier-1 proofs lack the person's signature that the rubric requires. So the paper writes that **these 198 were recorded against this paper's own rule.** None of the 220 can be read or checked from outside today, and whether to revoke them has not been decided. The lifetime of Tier-1 and Tier-2 proofs is, by default, 24 hours in the shipped configuration, and whether the production record keeper keeps that default has not been checked (the paper's Appendix D.1).

### 4.7 The seven rules

The paper sets out seven rules shared by every tier, in the order of a record's life.

| Rule | Content | Support the paper cites |
|---|---|---|
| R1 Criteria before results | What decides the verdict (rubric version, target, tolerance, files counted) is fixed before checking begins. Tier 1 takes a fingerprint in advance. Tier 2 fixes, in versioned code, which files it counts and how it grades, and fingerprints only what it read. Tier 3's version-0.3 record cannot show that the target came first | The computing society ACM accepts agreement "to within a tolerance deemed acceptable", which is why a tolerance is to be declared before the run [2]. Pipeline tests, too, compare with a stored output or a declared tolerance [116, 117] |
| R2 A grade names what a locator lets a third party do | The six levels of section 4.3 | The six levels are this paper's design. That exact pins are rare is measured: of 2,109 replication packages, 4 had a lockfile [42]. A conda environment that lists only its top-level tools and versions can install different components when it is rebuilt later [48] |
| R3 The weakest declaration decides | The verdict is the minimum over the parts. Except: a Tier-1 step that meets the five conditions at stage 2 keeps the reader's verdict (section 4.2). Writing nothing is counted as absent, and never ranks above honestly declaring `:latest` | A design choice. Counting unreadable items as absent keeps silence from shrinking the denominator |
| R4 "Did it run" and "did it match" are separate | A completed run with no target is a complete result | Two re-execution studies measure "it ran" and "it matched" as separate gates [43, 44] |
| R5 A record carries identities and counts, and says what was not checked | Among the main records, only Tier 2.5 lists everything not checked (the two records built at `290ccc4` carry lists of their own too) | The second condition of section 2 (a record states its own scope) |
| R6 Guarantee the record and the procedure; observe the computation | Only what is GenomicsChain's own is guaranteed: that the record keeper re-derived, from the bytes submitted, what that tier can re-derive; that a record has not been altered since it was signed; that re-running the deterministic part of a check (the part that always gives the same output from the same input) gives the same result. That a submitter ran their own part as declared is that party's signed statement, not a guarantee. The customer's computation is reported as a dated observation, with its conditions, never as a promise. Scientific correctness is not judged | A "Results Reproduced" badge is a judgment after the run, not a record a third party can re-derive [29]. Leaving scientific correctness out follows CODECHECK's boundary: "verification, not validation" [6] |
| R7 A person signs what a language model drafted; results on one's own subjects are called demonstrations | Tier-1 reports are unsigned drafts, meant to be signed by a person before they are recorded or published. The gate does not enforce this, and the 198 Tier-1 proofs on the production record keeper were recorded unsigned, against this rule (section 4.6). Results of applying a tier to subjects the author made are called self-reported demonstrations, not independent judgments | Conference and journal policies on language models in review [85, 102]. Who answers for AI-assisted judgment [108]. Three model reviewers gave the same 253 submissions average scores from 2.30 to 4.23 [33] |

> **Words so far** — *Computational step*: the unit Tier 1 scores. *Axis*: data, code, versions, parameters. *R★, RI, NI, X*: a step's verdict. *Stage 1, stage 2*: the text supplied / that text plus the supplied repository files. *Six levels*: immutable down to absent. *Bundle*: the record of a run, written by whoever ran it. *Record keeper*: the one server that signs records. *Proof*: a signed, dated record issued by the record keeper. *Ledger*: the record keeper's append-only, chained register. *The author's own ledger*: a separate chain kept by the author's KairosChain. *Declaration, attestation*: the two records of Tier-3 design v0.1. *Built, running in production, hosted as a public service*: words for how far a part has got. The paper uses seven such words (listed in its Appendix D.1).

## 5. Application 1 — a fictional paper with planted defects

*A self-reported demonstration. The subject is fictional, and nothing here is a claim about real research.*

**The subject.** An RNA-seq paper and pipeline made by a generator (a program that builds the fictional subject), in nine variants (copies of the same paper, each changed a little), V0 to V8. V0 is the control, with no defect; each other variant has one planted defect. Which tier should report what was fixed before any checker (the set of checking tools) was run.

The tiers were applied through one computation. It reads a frozen input bundle (1,598 files listed in its inventory) and writes a **verdict table** of 19 rows. A row is the verdict record of one check, without the fields that change under the same input (such as times); the paper calls it a comparison body. The computation, and the fingerprint of the output table, were declared before any package was built from it (Tier 4; section 5.1) — but after the computation that first produced the table (the check at commit `549accc`; section 7.2). The Tier-1 rows replay the model's answers recorded when it was first really run; they are not new readings.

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

### 5.3 What Tier 1 can do, and what it may miss

At stage 1, Tier 1 reads the paper's text (the V1b test was also at stage 1, and gave the reader the text only; at stage 2, Tier 1 also reads the repository files it is given). For each computational step, it scores whether the four things a re-run needs (data, code, versions and parameters) are written down, and it writes out what is missing as **gaps** (section 4.2). What the three applications found can be split into what Tier 1 can do and what it may miss, as in Figure 9.

![Figure 9 — What Tier 1 can do, and what it may miss](figures_en/fig09_tier1_can_miss.svg)

*Figure 9. Left, what it can do; right, what it may miss. The examples are taken from sections 5 to 7 of this companion. Every number is from a self-reported demonstration or is one reader's estimate.*

**Does it notice what is not written? — tried with V0 and V1b.** The first example on the right of Figure 9 is the result of having Tier 1 read two copies of the fictional paper, 3 times each.

| Copy | The reference release "SynthRef release 3" | What was counted (no fixed verdict was predicted) | Result of 3 reads |
|---|---|---|---|
| V0 (the control) | can be read in 10 places ("SynthRef release 3" in 7, the file name `synthetic_SynthRef_r3.…` in 2, and the phrase "with the same release" in 1) | saying that the release is missing would count as a false alarm | it did not say so, 3 times out of 3 |
| V1b | can be read nowhere; only the name "SynthRef" is left | reporting that the release is not stated would count as detection | it did not report it, 3 times out of 3 |

V1b is V0 with only the statements of the release removed (Figure 8). The first variant made, V1, removed the release only from the body of the Methods; the release was still in other places, so it could not test this question. V1b was made for that purpose.

Two clues that might explain not noticing it were still in V1b (neither reveals the release): the statement that the reference is in the code repository and can be regenerated with the generator, and the version marker attached to the transcript identifiers (a transcript is an RNA copied from a gene; the marker is `SYNT0001.1`). A reader may have taken the release to be unimportant, or the reference to be versioned already. So not noticing it cannot simply be called a miss.

**How much this result weighs.**

- 3 reads per copy, one model reading (`claude-opus-5-5`, at stage 1), and one fictional subject. This is a demonstration, not a test that measures the ability to find a defect.
- How to read and how to count were fixed and recorded before the reads (a **registration**), and the count was made as fixed. The time at which they were fixed is only on the author's own ledger; there is no external timestamp.
- Whether a report "reported" it was judged by a language model from another company, with one fixed question. The reading model's reports came out partly in Japanese (because of the language setting of the local environment), and the judging model had been validated on English examples only.
- The subject, the counting rule and the reading model all come from the same author and the same model family (Claude).
- Registered caveats not given above. There was no failed run, the reading model was confirmed from the records in all 6 runs, and a fixed rule reported only beside the judge (it decides nothing) also gave 0 of 3 on V1b and 0 of 3 on V0. The judge requested was `gpt-6-astra`, deciding by majority over three runs, but which model actually answered could not be confirmed, and its question was checked before counting only on the same examples it was revised against, in four versions (v1 to v4).
- The registration requires nine caveats every time this result is given. They are given in full in §3.4 of the paper.

**What the text does not show, the other tiers look at.** Tier 1 is a check of what is written in the text. The paper says that where a repository exists, "Tier 2 shows what the prose cannot" (section 8). Whether Tier 2 would find a release that is not written down, as in V1b, was not tried in this paper.

## 6. Application 2 — real papers

*Here the answer is not known in advance. The figures here are always read together with their reader.*

Tier 1 read 1,000 bioRxiv preprints (section 6.1) and 1,000 medRxiv preprints (section 6.2). The two readings are only set side by side; they are never combined. What the readings showed about the tool itself is in section 6.3, Tier 2 on 28 repositories in section 6.4, and Tier 3 on one published pipeline in section 6.5.

### 6.1 Reading 1,000 bioRxiv preprints with Tier 1

**This section in brief.** 1,000 bioRxiv papers were read, and of the 1,301 works the two periods surveyed (July–September and October–December 2025) cover, an estimated 5.7% declared their environment strongly enough to go on to the code check (60 of the 1,000 read). On the same 200 papers, a different reader in July gave 14.5% and this reader 5.5%. So a figure always comes with its reader.

**How they were read.** One model, `claude-opus-5-5` (with its effort — the setting for how much the model is made to think — set to xhigh), read 1,000 bioRxiv genomics preprints at stage 1. The papers come from two **strata** (sets of papers drawn separately).

- **Q4**: nearly all analysable papers with a version posted in October–December 2025. Of 637, 2 were withdrawn, leaving 635 analysable; 628 of them were read validly. Not a sample: nearly the whole population.
- **Q3**: 372 drawn at random, with a fixed random seed, from the 666 papers with a version posted in July–September 2025 and none in the Q4 period. They were added after the Q4 results were seen, to reach the target of 1,000 papers, so they are treated as a stratum separate from Q4.

Every report is an unsigned draft. The per-paper reports are not published, so a third party cannot regenerate the figures below. Generalization is limited to bioRxiv genomics preprints with a version posted in July–December 2025.

**The conditions of the reading.** This reading did not pass through the Tier-1 tool of section 4.2. Following its instructions, the reader read the paper and pages such as the repositories the paper names, and wrote the report itself. The hosted service runs a different model through the tool, so the figures here describe **this reader**, not what the service returns.

The readers fetched the papers' full texts with `curl` (a command that fetches files from the network), sending a web browser's user-agent string (the string that tells a server who is asking). bioRxiv's robots.txt (the rules a site asks machines that read it to follow) forbids the whole site to user agents such as `curl` and `ClaudeBot`. For the string that was sent, it asks for a delay of 7 seconds between requests. The readers of one run ran at the same time, and the request rate was not recorded.

The 15 papers whose reading switched to a different model part-way were excluded. The excluded papers lean toward papers on modifying genes and on pathogens, so the exclusion is not random. This exclusion rule was registered in advance for Q3, but for Q4 it was decided after the Q4 reads had been made and the switches seen. Had the excluded papers been read, a share of papers could move by at most 1.1 points in Q4, 2.1 points in Q3 and 1.6 points combined. The details are in §4.1 and Appendix B.3 of the paper.

**Per-paper results.** A paper is a candidate for the code check (stage 2) when its text, or documentation the text links, claims one of the following for its software: a dated release snapshot, a lockfile or conda environment, or a container.

![Figure 10 — 60 of the 1,000 bioRxiv papers; the same 200 papers by two readers](figures_en/fig10_reader.svg)

*Figure 10. Left: papers that declared their environment strongly enough to go on to the code check (stage 2). 5.7% is not 60 ÷ 1,000; it is an estimate that weights the two strata's shares by the strata's sizes. The interval (the spread of the estimate) includes only the spread from drawing Q3 at random. Right: the same 200 papers read by the July reader and by this reader. The two readers differ not only in model but in set-up.*

- The papers that declared their environment strongly enough for the code check were 43 of the 628 in Q4 (6.8%) and 17 of the 372 in Q3 (4.6%): 60 in all among the 1,000 read.
- The **5.7%** for the two strata together is not 60 ÷ 1,000. It is an estimate that weights each stratum's share by the stratum's size (the 635 Q4 papers and the 666 Q3 papers, 1,301 in all), with a 95% interval of 5.1–6.5% (the interval is the spread of the estimate and includes only the spread from drawing Q3 at random).
- Of the 60, 13 became candidates through claiming a container. No report recorded a container fingerprint cited in a paper's text.
- The list of words that sorts environment claims has no word for a container without a fingerprint, so the reader sorted papers of the same kind in two ways (besides these 13, at least 8 into a lower class).

**Per-step results.** The 1,000 papers divided into 21,811 computational steps. The shares of steps with a score of 0 are versions 17.2%, data 14.4%, parameters 7.1% and code 2.9% (estimates for the two strata together). Versions and data are close, and their order is not stable when the set of papers changes. The step verdicts are RI 68.1%, NI 31.8% and X 0.1%, and R★ is 0% (by the rules, R★ cannot be reached at stage 1). In 8.3% of papers, no step reached RI. These are ceilings seen from the text alone, not figures that show whether a re-run would succeed.

**A different reader gives different figures.** The first 200 Q4 papers had also been read, in July 2026, by another reader, `claude-opus-4-6`. These 200 papers are inside the 1,000 above. The 1,000-paper figures count this reading; the July reading is used only in the comparison below. The July figures were cited in a grant application before the re-reading, so they are kept unchanged. The paper says they are kept on the summary page (genomicschain.ch/survey/tier1). But after posting, that page was replaced with the results for the 2,000 papers, and the July figures were moved to [genomicschain.ch/survey/tier1/july-2026](https://genomicschain.ch/survey/tier1/july-2026). That sentence of the paper will be corrected in its next version. With the same 200 papers, the same rubric and the same form of instructions, the two readings differed widely.

- Papers read as ready for the code check went from 29 of 200 (14.5%) to 11 of 200 (5.5%).
- Agreement on environment claims, as Cohen's κ (a measure of agreement with chance agreement removed; 1 means complete agreement), was 0.54. When the same model re-read 20 papers, it was 0.93.
- Step counts agreed well (intraclass correlation 0.86; the intraclass correlation measures how closely two readings' counts agree, and 1 means complete agreement). But the per-paper readiness ceiling (the share of a paper's computational steps that are at RI or R★) moved, on average, from 36.0% to 66.8%.
- The July reader differed not only in model but in per-paper instructions and the time of reading, and its effort setting was not recorded, so the change cannot be put down to the model alone.

So the paper says that **a Tier-1 figure is a property of both the paper and the reader that produced it (the model and its set-up)**, and always reports figures with their reader. Since there is no right answer to compare with, it calls neither reading correct.

### 6.2 Reading 1,000 medRxiv preprints with the same model

*A reading added in version 1.1. Tier 1 only, read on 2026-11-04 and 11-05.*

**This section in brief.** Of the 1,000 medRxiv papers, 31 (3.1%) crossed the same line. They are only set beside the bioRxiv figures. The reader's set-up had changed, and no comparison in which both set-ups read the same papers was made, so the differences are not put down to the papers.

**What was read.** In medRxiv, the preprint server for medicine and health, the whole set to be read is the 1,216 papers in the category "genetic and genomic medicine" with a version posted in 2025. None of them is among the 1,000 papers of section 6.1. The papers were read in an order shuffled with a fixed random seed, and the first 1,000 read validly were counted (82.2% of the whole). The set to be read, the seed, the counting rule and the exclusion rule were registered on the author's own ledger before the draw (except the rule for the 4 exclusions described below, which was added later). The registration itself says that this reading was added after the bioRxiv results had been seen.

**The same reader, a different set-up.** The model, the effort, the rubric, the report format and the form of instructions are the same as in section 6.1. But the set-up around them changed: a different computer and different days, the version of Claude Code, the tool that runs the reads (2.1.317; the bioRxiv reading used 2.1.285, 2.1.296 and 2.1.299), three additions to the per-paper instructions, and so on. The actual reading also departed from the text of the registration in several ways (resuming stopped runs, re-reads with no rule for them, and so on; Supplementary S3).

**Excluded reads.** Of the 1,022 positions read, 22 (2.2%) were excluded. In 18, the reading switched to a different model part-way; in 4, a safety mechanism (a mechanism that stops a model's response part-way) stopped the saving of the report twice. The rule excluding these 4 was added, as an amendment to the registration, after those 4 reads had been seen. The exclusion is not random: 12 of the 22 concern modifying genes, therapies aimed at genes and similar topics.

**Beside bioRxiv.** Figure 14 draws the shares of papers from Table 8 of the paper.

![Figure 14 — The medRxiv reading set beside the bioRxiv reading](figures_en/fig14_medrxiv_biorxiv.svg)

*Figure 14. Shares of papers in the two readings, side by side. Both used the model claude-opus-5-5, but in different set-ups. No bridging comparison was made, so they are only set side by side, and the difference between the two columns is not read as a difference between the papers. The medRxiv 3.1% "eligible for the code check" would be 6.8% if the 22 excluded papers and the 16 papers that could not be assessed had all been candidates.*

Compared with the bioRxiv reading, the medRxiv reading looks like this:

- Fewer papers are in the class "exact tool versions named, environment not closed" (56.6% against 71.6%).
- More papers state no pinning at all (15.7% against 6.9%).
- Fewer papers declared enough for the code check (3.1% against 5.7%). But this difference is small enough to be closed by the excluded reads and the papers that could not be assessed. Were all 22 excluded papers and all 16 not-assessable papers candidates, the share would be (31 + 16 + 22) ÷ 1,022 = 6.8%.
- More papers are purely computational (46.1% against 18.8%).

**Even so, the differences are not put down to the papers.** The two readings differ not only in the papers read but in procedure. A **bridging comparison** (section 6.3), in which the same papers are read in both set-ups, was not made. So the figures are only set side by side: the two populations are not combined, and no share over both is given. Which differences to mention was decided after the results were known. The registration stated the aim as "read by the same reader with the same rubric, so the two populations can be compared", but the text of version 1.1 departs from that aim and treats the reading as one in a changed set-up.

**What cannot be said.**

- No paper is called reproducible. Every figure is a stage-1 ceiling seen from the declarations. One model read the papers, and every report is an unsigned draft. The reading model also drafted Supplementary S3 and wrote the analysis scripts. This is a self-evaluation by the reading model's family.
- Had the 22 excluded papers been counted, a share of papers could move by at most 2.2 points. Had the 16 not-assessable papers been assessable, it could move by at most 1.6 points. Up to 7 of the 16 may have been unassessable because of the reader's working environment, not because of the paper or the server.
- The per-paper reports and the list of papers read are not published, because of the consent rule (section 6.5). So a third party cannot regenerate the figures in this section.

The full texts were fetched with the same command as in section 6.1 (980 of the 1,000 counted reads obtained them). medRxiv's robots.txt asks for a delay of 7 seconds between requests and does not forbid the place where the full texts are kept. The details are in §4.2 and Supplementary S3 of the paper.

### 6.3 What the readings showed about the tool

Tier 1 is the only tier that gets its verdicts from a language model, so the model's variation is part of the result.

- **Even the same model gives a different step count when it reads again.** When the same model re-read 20 papers, the intraclass correlation was 0.95. Step counts affect every share, and the per-paper readiness ceiling varies even more within the same model.
- **A change in the reader's set-up is the same as a change of tool.** The paper says that changing the model, or the set-up around it, changes the measuring instrument. Before a difference between two readers' figures can be read as a difference between papers, a **bridging comparison** is needed — a comparison in which both readers read the same papers (like the comparison of the same 200 papers in section 6.1). Where there is none, the figures are only set side by side. The 8 runs of the bioRxiv reading themselves span three versions of Claude Code. The paper treats them as one set-up; that is the paper's choice, and it was not tested.
- **Models can switch silently.** In the bioRxiv reading, the model switched to `claude-opus-5` part-way through 18 reads of 15 papers. The switch showed neither in the reports nor in the own statements of the workers (separate AI runs that each read one paper); only the model names in the run logs showed it. A report's model field is a statement, not a measured value, unless the logs are checked.
- **Readers receive more than their instructions.** The tool that ran the reads passed the message of the user who started the run to the workers, from outside the registered instructions (the messages were operational and did not touch how to score, as classified by the model that drafted the paper).
- **The medRxiv reading met the same hazards**: silent switches, stopped runs that were resumed, and a mechanism that refuses part of the work (Supplementary S3).

The details are in §4.3 of the paper.

### 6.4 Reading 28 repositories with Tier 2

The subjects were the repositories of the 29 papers the July reading found ready for the code check, and of 6 papers that already had stage-2 reports. The count goes like this:

- Of the 29, 6 had no repository to be found and 1 could not be copied, leaving 22.
- Adding the repositories of the 6 papers with stage-2 reports gives 28.

No repository is named.

- 16 of 28 (57.1%) had what they themselves call an environment lock (an exact conda version or a container tag is counted as one). This only sees that one is there; whether an environment can be built from it has not been checked. Also, these 28 were selected through Tier-1 results, not at random.
- 11 of 28 had no declaration found at all. That is a true "none" if there is no environment file, but a format Tier 2 cannot read gives the same silence.
- Only 2 of 28 used a format (Snakemake) whose workflows can be linked to Tier-1 steps. For a pipeline described in prose, this part, in the paper's words, "is not failing — it is inapplicable".
- 264 files read, 1,767 skipped.

### 6.5 Running one published pipeline with Tier 3

Two runs at reduced scale produced one record carrying the two verdicts and the run-to-run agreement. That record is not signed by the production record keeper. Which pipeline it was, who its authors are and what the verdicts were are not given. There is a rule that a result about someone else's research is published only with that party's consent (this companion calls it the **consent rule**), and consent has not yet been sought. Leaving out the name does not satisfy the rule.

## 7. Application 3 — this paper and its repository

*A self-reported demonstration. It is applied to the maker itself, and what is reported is given as it came out.* Only one thing was left out, and the paper says so at the start of this part. **The results of Tier 2 on this repository are not reported in this version, apart from one row of the verdict table of section 5 (`genomicschain_C`).** What this part applies is Tier 2.5 to the tool's own computation (section 7.1) and Tier 1 to this paper's text (section 7.3; the six reads before posting by one and the same reader are in section 7.4).

### 7.1 Tier 2.5 on the tool's own computation

The 388 example of Figure 4 is itself a test of the tool that writes bundles, and so is itself a self-application. The test really runs the two-step shell computation, writes the bundle, reads it back, and grades it immutable with fingerprints and local_path without them. At `8091516` the test can also submit the record to a record keeper inside the test, have it issue a proof, and verify it.

### 7.2 What can and cannot be applied to this paper

**This section in brief.** Tier 1 can be applied to this paper, but the results it measured were not declared in advance as targets for the runs that produced them (the one output declared in advance is the verdict table of section 5). Instead, 10 recorded deterministic results were re-run under a new lockfile, and 9 came out as recorded (in the remaining one, 1 test failed).

**Tier 1 can be applied.** This paper was not written as the kind of document Tier 1 scores — one that says "this code, with this data and these settings, produces this result". But it contains such statements: the survey statistics, and the table of tests. Read as a subject, it can be scored, and section 7.3 reports that.

**The measured results were not declared as targets in advance.** The results this paper measured were not declared, before the runs that produced them, as targets to compare with. So under the rule "criteria before results" (R1 in section 4.7) they are not targets for those runs. One output was declared in advance: the verdict table of section 5. It was declared before the Tier-3 comparison, but after the computation that first produced it.

**Recorded results were re-run.** The paper records, as one of its limitations, that **this repository's own lockfile did not describe its runs** (Figure 11).

![Figure 11 — The version the lockfile pointed to, and the versions the runs loaded](figures_en/fig11_lock_rerun.svg)

*Figure 11. Top: until 2026-11-09, the repository's `Gemfile.lock` (the lockfile that pins the versions of Ruby packages) pointed to kairos-chain 3.87.1, but no recorded run loaded that version. Bottom: on 2026-11-09 it was replaced with a lock that points to 3.95.0, and the deterministic results were re-run. An image is the full content from which a container is built. Results produced by a language model were not re-run.*

Until 2026-11-09, the lock pointed to a version that no recorded run loaded. So the lock was replaced, and 10 deterministic results were re-run without a network connection.

- 9 came out as recorded. In the remaining one, 1 of the 394 tests failed. The value that test pinned depended on the bytes of the machine's `/bin/sh`.
- For the two that need the fictional subject's container, the original image (the full content from which a container is built) had not been kept. They were run in an image rebuilt from the subject's own declarations, and came out as recorded.
- Of the 9 that came out as recorded, 4 use withheld inputs or a ledger that is not published, so only the author can re-run them as recorded.
- With a newer version of the host underneath (kairos-chain 3.100.0), 8 of the 10 came out as recorded.

This was not a re-run through Tier 3: not everything was compared byte for byte, and the targets were not fingerprinted in advance. The details are in the paper's Appendix B.8.

**Tests.** The tool's test suites had 0 failures within the scope of the paper's table (one of the tests that runs inside an installed environment failed 4 tests in one run only, for a reason not known). They were run by the code's author; this is not an independent judgment.

### 7.3 Tier 1 on this paper's text

**This section in brief.** When this paper's text was read 3 times each by 17 set-ups, the step counts spread from 4 to 25, and not one set-up gave the same counts in its 3 reads. When the version 1.1 text was read by 21 set-ups, the counts ran from 9 to 20, and one set-up gave the same counts. The two readings are only set side by side; no difference between them is attributed to the text or to the readers.

**Read by 17 set-ups.** The text read was the text as of 2026-10-16, a version from before the restructuring. The hosted service (`claude-sonnet-5-5`) scored this paper at 7 steps, 4 RI and 3 NI. After that result was known, a reading was registered, and the same text was read 3 times each by 17 **reader set-ups**, 51 reads in all. A reader set-up is a combination of a model, an effort (the setting for how much the model is made to think) and the tool that runs it. The 17 are: Claude's three models at four efforts through Claude Code, `gpt-6-astra` at four efforts through Codex, and `composer-2.5` through Cursor. Codex and Cursor do not return the name of the model that answered in a form that can be checked, so for these two the names given are those of the models requested.

| Set-up (steps / RI / NI, median of 3 reads) | low | medium | high | xhigh |
|---|---|---|---|---|
| `claude-opus-5-5` | 11 / 5 / 6 | 12 / 7 / 6 | 11 / 7 / 5 | 14 / 7 / 7 |
| `claude-fable-5-1` | 8 / 4 / 3 | 10 / 6 / 3 | 9 / 4 / 3 | 11 / 6 / 3 |
| `claude-sonnet-5-5` | 7 / 5 / 2 | 8 / 4 / 4 | 8 / 4 / 3 | 9 / 6 / 3 |
| Codex `gpt-6-astra` | 20 / 7 / 13 | 20 / 8 / 12 | 22 / 8 / 14 | 25 / 6 / 19 |
| Cursor `composer-2.5` | 5 / 3 / 0 (no effort setting) | | | |

*low to xhigh are the effort labels sent to the command, and cannot be compared across tools. Medians are taken separately for steps, RI and NI, so the numbers in a row need not add up.*

- All 51 reads produced a valid report, but none of the 17 set-ups gave the same counts (steps, RI, NI, X) in its 3 reads (0 of 17).
- Step counts ran from 4 to 25. `gpt-6-astra` (through Codex) divided the paper into 17–25 steps, the other readers into 4–15.
- 50 of the 51 reports read this paper as ready for the code check.
- Each tool adds instructions of its own. So a difference between readers is a difference of set-up, not of model alone.

On its own text, too, the paper's claim is seen again: the figures belong to the paper and to the reader that produced them. No reading is called correct. This reading, too, was planned, run and counted by the model that drafted the paper, which also chose what to report.

**Four set-ups added later (extension E-1).** On 2026-11-10, `claude-fable-5-2` was added at the same four efforts (registered separately, before its first read). Its 12 reads gave 9 to 17 steps, inside the 4 to 25 above, and none of its set-ups gave the same counts in its 3 reads (0 of 4). These results are not counted among the 17 set-ups above.

**The version 1.1 text, read by the same 21 set-ups (extension E-2).** On 2026-11-25 and 11-26, the 17 set-ups above and the four added ones read the version 1.1 text (frozen on 11-24, about twice as long as the earlier text) 3 times each, 63 reads in all. The reading was registered before the first read. There were two deviations from the registration. 15 reads were refused at the provider's account level, before the model read the text, and were read again later. And 14 of the 39 reads that do not use a Fable model were made earlier than the registered order.

| Set-up (steps / RI / NI, median of 3 reads) | low | medium | high | xhigh |
|---|---|---|---|---|
| `claude-opus-5-5` | 12 / 8 / 4 | 13 / 9 / 4 | 12 / 8 / 4 | 13 / 8 / 5 |
| `claude-fable-5-1` | 12 / 8 / 4 | 13 / 9 / 4 | 13 / 9 / 4 | 13 / 9 / 4 |
| `claude-sonnet-5-5` | 12 / 8 / 3 | 10 / 8 / 2 | 13 / 10 / 1 | 12 / 7 / 5 |
| Codex `gpt-6-astra` | 16 / 9 / 7 | 16 / 9 / 7 | 18 / 11 / 7 | 16 / 9 / 6 |
| Cursor `composer-2.5` | 12 / 8 / 3 (no effort setting) | | | |
| `claude-fable-5-2` | 13 / 9 / 4 | 13 / 8 / 5 | 13 / 9 / 4 | 13 / 8 / 4 |

*The paper's Table 9a. Medians are taken as in the table above.*

- All 63 reads produced a valid report.
- Step counts ran from 9 to 20. `gpt-6-astra` (through Codex) divided the text into 14–20 steps, the other readers into 9–15.
- Only one of the 21 set-ups gave the same counts in its 3 reads (`claude-opus-5-5` at medium).
- 62 of the 63 reports read the text as ready for the code check.

![Figure 15 — Readings by up to 21 set-ups, of two texts on two dates](figures_en/fig15_e2_two_texts.svg)

*Figure 15. Left: the 51 reads, by the 17 registered set-ups, of the text before the restructuring (as of 2026-10-16). Right: the 63 reads, by 21 set-ups, of the version 1.1 text (frozen on 2026-11-24). Each horizontal bar is the range of step counts. These are two observations, of two texts read on two dates under newer commands. The text, its length and the date all differ, so no difference is attributed to the text or to the readers. gpt-6-astra in the figure is the set-up read through the tool called Codex.*

**How the two are set side by side.** The two tables are two observations: two texts read on two dates, by readers of the same set-ups under newer commands. The text, its length and the date all differ, so no difference is attributed to the text or to the readers. This extension, too, was planned, run, counted and reported by the model that drafted this paper (`claude-opus-5-5`). Four of the 21 set-ups are that model itself, and 16 set-ups use a model of the Claude family.

**A reader does not necessarily look only at its instructions.** In the preparatory check, Cursor opened a user's settings file it had not been given. So the counted reads were run with the tools unable to read the user's settings. As registered, the check flagged 7 of the 153 reads, all of them Cursor's. After two corrections to the check, not to the reads, it flags 1. The details are in the paper's §5.3 and Appendix B.5.

### 7.4 Six reads before posting

*A self-reported demonstration. It was not registered, and nothing was signed or recorded on any record keeper. Tier 1 only, read from 2026-11-06 to 11-20.*

**This section in brief.** Before posting, the text was read 6 times by one and the same reader. Read 6 (of the version 1.1 text) found 12 steps, four of them below RI. The stopping line was set before read 3, and widened twice after seeing the reads.

Before posting, Tier 1 was applied 6 times to successively revised drafts of this paper, each time once at stage 1 and once at stage 2. The reader was the same in all 6: the same model and effort as in section 6.1 (`claude-opus-5-5`, xhigh). Stage 2 was given the files of the repository as it stood at the time.

![Figure 12 — The six pre-posting reads, and what changed between them](figures_en/fig12_preposting.svg)

*Figure 12. The order of the six reads and what changed between them. Between read 2 and read 4, the author fixed, in the repository and the text, what the reports said was missing. Between read 5 and read 6, the text became version 1.1, and the repository moved on too. The stopping line was set before read 3 and widened after read 4 and after read 6. Reads 5 and 6 are described in detail; read 6 is the read of the text nearest to the one posted.*

| Read | Date | Text read | Stage 1: steps / R★ / RI / NI / X | Stage 2 |
|---|---|---|---|---|
| 1 | 2026-11-06 | a draft before the restructuring | 14 / 0 / 7 / 7 / 0 | 14 / 0 / 7 / 7 / 0 |
| 2 | 2026-11-09 | the restructured text | 13 / 0 / 7 / 6 / 0 | 13 / 0 / 6 / 7 / 0 |
| 3 | 2026-11-09 | a corrected text | 13 / 0 / 10 / 2 / 1 | 13 / 0 / 10 / 2 / 1 |
| 4 | 2026-11-09 | a corrected text | 15 / 0 / 12 / 3 / 0 | 15 / 1 / 11 / 3 / 0 |
| 5 | 2026-11-10 | the version 1.0 text | 11 / 0 / 8 / 3 / 0 | 11 / 1 / 7 / 3 / 0 |
| 6 | 2026-11-20 | the version 1.1 text (after the first review round) | 12 / 0 / 8 / 4 / 0 | 12 / 2 / 6 / 4 / 0 |

*The reader divided each text into steps differently, so step numbers cannot be compared between reads.*

Between read 2 and read 4, the author fixed, in the repository and the text, what the reports said was missing. Between read 5 and read 6, the text became version 1.1. The version of the tool that runs the reads is recorded only for read 6, so the list of what changed between reads cannot be called complete.

**The stopping line, and where the reads stopped.** Before read 3, the author set a line at which to stop: "every step at least RI, except the survey statistics and the corpus scans, whose data are withheld under the consent rule" (the corpus scans are the reading of the 28 repositories).

- Read 3 did not meet this line.
- After read 4, the author decided to post with the Tier-3 step on the published pipeline (section 6.5) still at NI, and so widened the line. Reads 4 and 5 met the line so widened.
- Read 6 found the medRxiv reading added in version 1.1 (section 6.2) as a fourth step below RI. After seeing read 6, the author widened the line to this step as well. So read 6 did not meet the line as it stood when the read was made.

**The result of read 6.** 12 steps; at stage 1, RI 8 and NI 4. The four NI steps are the survey statistics, the medRxiv reading, the reading of the 28 repositories and the Tier-3 run on the published pipeline, and each has its data axis at 0. At stage 2, two steps rose to R★. One of them has its data axis at 1, so under the rubric it is not R★: the stage-2 code kept the reader's verdict as it was (section 4.2).

**How to read this result.** The reader is of the model family that drafted this paper and its figures. Since the fixes between read 2 and read 4 answered this reader's own reports, what reads 5 and 6 show is **how far the text and the repository satisfy this reader after being fixed for this reader**. It is not a reading of a subject the reader had never seen. Nor does it say anything about how much another read of the same text would differ (section 7.3). The details are in the paper's §5.4.

## 8. What the three applications showed, and what they did not

**What they showed.**

- **They show where the path breaks.** In real papers, the start of the path — the declaration — seldom holds. For the 1,301 works the two bioRxiv strata cover, one reader's estimate is 5.7% (the two strata's shares, 6.8% and 4.6%, weighted by the strata's sizes; 60 of the 1,000 papers read, 13 of them through a container claim), and no report recorded a container fingerprint cited in a paper's text. In 1,000 medRxiv preprints in genetic and genomic medicine, read with the same model, effort and rubric but under a changed set-up, 31 (3.1%) crossed the same line, and fewer papers seemed to fall in the class "exact tool versions named, environment not closed" (56.6%, against 71.6% for bioRxiv combined). The two readings are only set side by side, never pooled. Their procedures differ too, and no bridging comparison was made, so the difference is not attributed to the papers (sections 6.2 and 6.3). Versions are the axis that most often holds a step back, partly because of the stage-1 rule. Counting the share of 0 scores, versions also come out higher for the two strata together (17.2% against data's 14.4%), but in the first 200 Q4 papers the order reverses. When there is a repository, Tier 2 shows what the text does not (16 of the 28 repositories, selected through Tier-1 results, have what they call an environment lock — though only its presence was seen — and 2 of the 28 can be linked to Tier-1 steps). On the fictional subject, the tiers showed separately failures that a single verdict would mix up (V5 and V7, and V6).
- **The deterministic part was re-derived.** At both commits of the checker, 19 of 19 matched, and at `8091516` the Tier-2.5 records were issued and verified on a local record keeper, and changing one field gave a mismatch.
- **What went against the author was reported too.** The Tier-1 count on the planted defect is given as registered, with every caveat the registration requires. The results fixed in advance for variant V1, which turned out to test nothing, are given in the appendices too. These came out because the procedure was applied to its own maker, which is what self-application is for.

**Where they fell short.**

- **Tier 1 measures the reader along with the paper.** 14.5% and 5.5% on the same 200 papers; 4 to 25 steps on its own text (no set-up gave the same counts in its 3 reads); models switching part-way. The paper says that an unsupervised model's score measures the model, not the paper. The pre-posting result (section 7.4) is the last of six reads by one reader, after fixes made in answer to that reader's reports. And the tool does not enforce the rubric's verdict rule in full (section 4.2).
- **Whether Tier 1 notices what is not written has not been shown yet.** When V1b, which states the reference release nowhere, was read 3 times, none of the 3 reports said that the release is not stated (section 5.3). Clues that could lead a reader to judge the release unimportant, or to take the reference as versioned already, were left in it (they do not reveal the release), so not noticing it cannot simply be called a miss. With 3 runs each and one fictional subject, it is a demonstration, not a test that can measure the ability.
- **The other tiers were applied narrowly.** Tier 2 reads only five formats (at `290ccc4`), and only 2 of the 28 could be linked to steps. Tier 3 ran one pipeline, with the result withheld, compared by exact match only, and no record signed by the production record keeper. Tier-2.5 records were issued only on a local record keeper.
- **Nothing is independent.** One author, one model family. The model that drafted the paper (`claude-opus-5-5`) is also the reader of the bioRxiv survey, the reader of the medRxiv preprints (it also drafted Supplementary S3), the model of four of the 17 set-ups of section 7.3, the model that read V1b, the reader of section 7.4, and the model of the persona seat in the paper's review. Records designed to be re-derived by a third party have not yet been re-derived by anyone but the author.

**What the paper calls new.** The paper claims as new only the design of the record, and only as the combination of three things. For one paper and one question: (1) a target declared before the run (the record itself cannot show that order; the date of the paper that declared the target, or an external timestamp, does); (2) a rubric for each field that decides which locator earns which level and which axis holds a step back; (3) a signed entry in an append-only ledger whose deterministic part a third party can re-derive with the same procedure (which part differs by tier; R6 in section 4.7). Each component exists elsewhere. The claim is that in the descriptions of the systems the paper examined, this combination was not found. Not finding it is not proof that it does not exist. The other contributions are the Tier-1 readings of 1,000 bioRxiv papers and 1,000 medRxiv papers (set side by side, never pooled), the comparison of two readers in the first of them, and this paper's own results from self-application.

**The limits of the claim.** The design is ahead of what a reader can check today. The parts built at `290ccc4` have only been tested by their author and read by reviewers (the AI seats of the multi-LLM review), and have run only inside tests. The proposal rests on the design and on measured results, not on a demonstration that trust has been restored.

## 9. Where it stands among other checking systems

The paper compares other systems from their own publications and documentation (read in October 2026) (the paper's §7.4 and Table 10; the numbers in square brackets are the references that table cites). "Not documented" means it was not found, not that it was shown not to exist.

| System | What it does | How it differs from this paper |
|---|---|---|
| CODECHECK [6, 109], journal data editors [32, 79, 110], artifact evaluation committees [2, 29, 114] | People re-run the code | The tolerance is judged by people after the run. A signature on the verdict is not documented |
| TRACE [131, 132] | The system that ran signs the record of the run | It trusts the system that ran, and does not compare the result with a target. Tier 2.5 treats the record as a self-report, and the record keeper recomputes the grades |
| Gavish and Donoho's verifiable result identifiers [134] | Give names to results and to the computations that made them | They do not grade |
| nf-test, Galaxy's tool tests [116, 117, 135] | Fix the values to compare with before running | What they test is the tool, not a paper's computation. A signature is not documented |
| CORE-Bench [7, 118, 119], Paper2Agent [14] and others | AI agents run the code | The question is "Does the code run?". The pipelines Paper2Agent runs become candidate jobs for Tier 3 |

For 61 specifications and systems [22], the author checked whether six accountability fields (which judge, under what authority, with which version of the rules, on what evidence, with which person's approval, and how a challenge is recorded) are inside a signed record. None of the 60 that could be read had all six inside. Not one of the 60 has the challenge field inside. The 61st (ISO/IEC 42001:2023) could not be read, because the publisher's site refused access, and none of its fields was checked. GenomicsChain's own records do not have all six today either.

## 10. What the paper does not claim

| What a reader might take away | What the paper says |
|---|---|
| 5.7% of the papers examined are reproducible | It is not a reproduction rate. It is one reader's estimate, for the 1,301 works the two bioRxiv strata cover, of the share that declared their environment strongly enough for the code check (60 of the 1,000 read). It is a ceiling seen from the text alone, to be read together with its reader |
| medRxiv papers declare their environment more weakly than bioRxiv papers | The two readings differ in procedure as well as in papers, and no bridging comparison — reading the same papers with both — was made. They are only set side by side, and the difference is not attributed to the papers. medRxiv's 3.1% would also become 6.8% if every excluded paper and every paper that could not be judged were a candidate (section 6.2) |
| A GenomicsChain check guarantees reproduction | No paper is called "reproducible". Nor is a reproduced result called correct |
| The three applications proved the tool works | They are self-reported demonstrations, not an independent judgment |
| The record keeper's signature lets a record be checked | The public key has not been published, so today it is at most the record keeper's own word |
| The Tier-1 proofs on the production record keeper were checked by a person | None of the 198 has a person's signature, and they were recorded against the paper's own rule. For all 220, the 22 Tier-2 proofs included, whether to revoke them is undecided (section 4.6) |
| Tier 2.5 and the new Tier-3 records can be used | They are built, but not deployed. Only Tier 1 and Tier 2 are hosted, and Tier 2 only at one entrance linked from nowhere on the site |
| A zkVM keeps an analysis confidential | Option 2 is not offered, claims no confidentiality, and the zero-knowledge property has not been tested |
| This paper's zkVM receipts can still be relied on as proofs | The receipts made with version 3.0.6 are not relied on as proofs, following the security advisory. They were remade with version 3.1.0, and all 75 registered rows passed (section 4.4) |
| The new Tier-3 records show that the target came before the run | They show only that the time T_d at which the declaration was recorded is before the time T_a at which the attestation was recorded, not when the run took place |
| V1b measured Tier 1's ability to find a defect | It is a demonstration with 3 runs each, one reading model and one fictional subject, not a test that can measure the ability (section 5.3; the caveats that must always go with it are given in full in the paper's §3.4) |
| A Tier-1 figure is a property of the paper | It is a property of both the paper and the reader that produced it |
| On the version 1.1 text the step counts settled at 9 to 20, so the readers now vary less | These are two observations, of two texts read on two dates under newer commands. The text, its length and the date all differ, so no difference is attributed to the text or to the readers (section 7.3) |
| If Tier 2 reports no findings, the environment is pinned | Tier 2 reads only five formats (at `290ccc4`). Silence can also mean that it could not read the files |
| A third party can regenerate this paper's figures | Some cannot be regenerated today. The figures of the bioRxiv and medRxiv surveys need per-paper reports that are not published. Many of the other results can be checked from the public repository and this version's deposit (the paper's §9.1). But re-running a language model run by its provider need not give the same answers |
| This repository keeps the consent rule | Not yet. The public history still holds per-paper reports on other people's papers, and the current tree still carries some named results (the paper's §9.2) |
| This repository's lockfile describes the environment of its runs | Until 2026-11-09, the lock pointed to a version no recorded run loaded. Under today's lock, the deterministic results were re-run (section 7.2) |
| It checks scientific correctness too | Scientific correctness, replication with new data and regulatory conformity are outside every tier. Even where there is a regulatory check, it is a check, not a certification |
| It showed that generative AI is causing a crisis of trust | It is a view borrowed from the diagnosis of earlier studies, not this paper's finding |

## 11. A closing remark

The paper's last section (its §10) is a short closing remark.

**The arrangement points back at itself.** GenomicsChain runs on KairosChain, a host the author wrote (section 4.1). The ledger that host keeps on the author's side — the author's own ledger (section 4.6) — also holds this paper's registrations, all but one (the remaining one is on the KairosChain ledger the author used before). And the paper applies the tiers to its own text and to the tool's own computation (section 7). So the paper is, among other things, a record of what the method finds when it looks at its maker.

The paper's own corrections are recorded too:

- in the record of the review the text went through (the paper's §9.3);
- in the repository's commits;
- and, for what was registered, on the author's own ledger.

So the history of this text is part of the system's record of itself.

**The finding leaves room for improvement.**

- Before posting, the text went through ten rounds of review by five model seats, with falsifier passes in between. After that it also went through a check of its numbers and, as version 1.1, two further rounds of review (by five seats and by six). Even so, the last checks, made on the text about to be posted, still found statements that had to be corrected, and they were corrected (the paper's §9.3).
- The author's own record keeper holds 198 Tier-1 proofs recorded against the author's own rule (section 4.6). This too is reported in the text, not hidden.

**The method is useful nonetheless.** What careful review alone cannot guarantee, it records in a form designed to be re-derived by a third party following the same procedure.

There is little reason to think that review by experts would have closed the gap.

- Journals leave running the code to case-by-case requests.
- In the studies that tested reviewers by planting errors in manuscripts (section 3), the reviewers missed most of the planted errors. In the examples the paper gives, reviewers commented on a mean of 2 of 8 weaknesses, found a mean of 2.58 of 9 major errors, and failed to identify two-thirds of 10 major errors [67–69].
- And the paper infers that ordinary review certifies at most "that a computation is described well enough to attempt" (section 1). No study measures this; it is the paper's own inference.

If careful review, by models or by people, could guarantee that a computation runs as its paper says, there would be little call for records that a third party can re-derive. That guarantee is hard to give, for this paper too, and that is why it is worth keeping, in its place, records designed so that anyone can re-derive them with the same procedure.

## About this companion

- **Who wrote it.** The Japanese companion `plain_ja.md` in the same folder was drafted by `claude-opus-5-5` and `claude-fable-5-2` (both through Claude Code) at the author's request, and revised after the author's reading. This English version was produced from it by `claude-opus-5-5` on 2026-11-29, with the same sections, tables and figures, in the same order. `claude-opus-5-5` is the same model that drafted the paper, and is also the medRxiv reader of section 6.2. Before publication, on 2026-11-29, it went through a pre-flight check (by the drafting model in a separate context, so not an independent check) and one review round by language models from four makers (Anthropic, OpenAI, Google, Cursor); the author then checked it and approved its publication.
- **Relation to the paper.** Every claim in this companion is a claim the paper makes, with the same limits. Detailed procedures and figures are left to the paper. Where this companion and the paper disagree, the paper governs; if the English and the Japanese versions disagree, the paper governs both. There is one exception: the location of the page that holds the July figures, in section 6.1. That page was moved after posting, so this companion gives the place it moved to. Also, "being prepared" in the summary is the author's wording. For Tiers 2.5 and 3 it restates the paper's statement that GenomicsChain intends to operate them as paid services (§9.2). A plan to make Tier 2 a service linked from the site is not in the paper.
- **Correspondence with the paper.** The sections of this companion are based on the following sections of the paper.

| This companion | The paper |
|---|---|
| Summary, opening box | Abstract, front matter, §9.3 |
| 1 The problem | §1.1 (and §6.3, §7.2–§7.4) |
| 2 The claim | §1.2, §2.6 |
| 3 How it is shown | §1.3 |
| 4 The tool | §1.4, §2, Appendix C, Appendix D.1, Appendix E (the remade zkVM receipts: E.3.5 and §12 of Supplementary S1), §8 item 4, the competing-interests paragraph of §9.2 |
| 5 Application 1 | §3.1–§3.4 |
| 6 Application 2 | §4.1–§4.5, Appendix B.3, Supplementaries S2 and S3 |
| 7 Application 3 | §5.1–§5.4, Appendix B.5, Appendix B.8, §8 item 7 |
| 8 What they showed | §6.1–§6.4 |
| 9 Where it stands | §7.4 |
| 10 What the paper does not claim | §8, §9.1, §9.2 |
| 11 A closing remark | §10 (and §7.2) |
