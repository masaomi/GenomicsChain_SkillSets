# Regulatory and standards watchlist — GenomicsChain / KairosChain

**Seeded 2026-09-01** from the ten-pass primary-source survey recorded at L2
`eu_clinical_data_regulation_survey_2026_09`. Every entry from that seeding earned its
place by appearing in the survey as either a dated trigger or an unresolved question.

**Second admission route, from 2026-09-14.** An entry may also be added because a
*published* page of ours rests on it. The EU AI Act page at `/eu-ai-act` names 15 sources;
each now carries a `watch_status`, and the 7 marked `watched` point at ids on this list.
The join is recorded on the guidance side (`data/eu_ai_act/guidance.json`, key `watch`) and
computed by `scripts/gc_regcheck_staleness.rb`, so that a published claim can be told that
the text underneath it moved. An entry admitted this way says so in its `why`.

## How to edit this file

One `## <id>` section per watched item, then `- key: value` lines. Keys:

| key | meaning |
|---|---|
| `kind` | `dated` (a countdown) or `undated` (watch the bytes). Default `undated`. |
| `due` | ISO date. Required when `kind: dated`. |
| `title` | One line, human-readable. |
| `url` | What to fetch. Omit only if nothing is fetchable. |
| `watch` | `text` (default, markup stripped), `full` (raw bytes — right for PDFs), or `pattern:<regex>` (compare only what the regex matches). |
| `binds` | Who carries the obligation. |
| `why` | Why this is on the list. Keep it to the sentence that would make a future reader care. |

**Two rules learned the hard way.** A source that blocks automated fetch is reported
`unreachable` forever, and must be read by hand — it is never scored as unchanged;
several entries below are permanently in that state and that is the point. And the
scanner never rules on whether a change matters: it says a digest moved, and the
operator decides what that means.

---

# Dated triggers

## ivdr-class-c-transition-end
- kind: dated
- due: 2028-12-31
- title: IVDR class C legacy devices — last day on the market under the transition
- url: https://publications.europa.eu/webapi/rdf/sparql?query=PREFIX+cdm%3A+%3Chttp%3A%2F%2Fpublications.europa.eu%2Fontology%2Fcdm%23%3E+PREFIX+xsd%3A+%3Chttp%3A%2F%2Fwww.w3.org%2F2001%2FXMLSchema%23%3E+SELECT+DISTINCT+%3Fcelex+WHERE+%7B+%7B+%3Fw+cdm%3Aresource_legal_id_celex+%3Fcelex+.+FILTER%28STRSTARTS%28STR%28%3Fcelex%29%2C+%2202017R0746%22%29+%7C%7C+STRSTARTS%28STR%28%3Fcelex%29%2C+%2232017R0746R%22%29%29+%7D+UNION+%7B+%3Fb+cdm%3Aresource_legal_id_celex+%2232017R0746%22%5E%5Exsd%3Astring+.+%3Fa+cdm%3Aresource_legal_amends_resource_legal+%3Fb+.+%3Fa+cdm%3Aresource_legal_id_celex+%3Fcelex+.+%7D+%7D+ORDER+BY+%3Fcelex
- watch: full
- binds: IVD manufacturers with legacy class C devices (companion diagnostics are class C)
- why: Rolled forward 2026-11-18 from the written-agreement deadline of 2026-09-26 (this entry was `ivdr-class-c-nb-agreement`; its Commission page went 404). Regulation (EU) 2024/1860, amending IVDR Art. 110: legacy devices whose conformity assessment newly needs a notified body "may be placed on the market or put into service until the following dates: ... (b) 31 December 2028, for class C devices", and only if Art. 110(3c) is met — a quality management system by 26 May 2025, a formal application to a notified body by 26 May 2026, and a written agreement signed by 26 September 2026. A class C manufacturer who missed those has already lost the transition; one who met them has until this date. This is a customer's deadline, not ours, but it is the sharpest conversation opener with anyone holding a companion diagnostic. The URL is the Publications Office Cellar list of consolidated versions, corrigenda and amending acts of Regulation (EU) 2017/746 (same query shape as `eurlex-cra-versions`); on 2026-11-18: 6 consolidated versions (latest 02017R0746-20250110), 6 corrigenda, 4 amending acts (latest 2024/1860). A new amending act is how this date would move. XML; the digest was identical across two fetches on 2026-11-18.

## eu-gdi-project-end
- kind: dated
- due: 2027-03-31
- title: EU Genomic Data Infrastructure — project end
- url: https://gdi.onemilliongenomes.eu/
- watch: text
- binds: European Commission / GDI consortium
- why: Not a procurement window. Rolled forward 2026-11-18 from 2026-10-31: the project page now reads "Four years (November 2022 - October 2026), with extension to March 2027" (when the extension was added is not shown). It gives the month only, so the due date is the last day of March. From the 2026-09 survey: three nodes finished phase 1 of 3; the production catalogue holds 20 datasets of which at least 12 are synthetic; the final deliverable is a video; Genome EDIC does not exist. The front page does not restate these, so they were not re-checked on 2026-11-18. Watch what replaces it, if anything.

## eic-accelerator-cutoff
- kind: dated
- due: 2027-01-20
- title: EIC Accelerator cut-off
- url: https://eic.ec.europa.eu/eic-funding-opportunities/eic-accelerator_en
- watch: text
- binds: applicant
- why: Switzerland has been associated to Horizon Europe with EIC access since 2025. Rolled forward 2026-11-18 from 2026-11-04: under the EIC Work Programme 2027 (published 2026-11-05) the full-proposal cut-offs are 2027-01-20, 2027-03-17, 2027-09-01 and 2027-11-04; roll to the next one when each passes. Grant up to EUR 2.5M plus an "Investment component of EUR 1M up to EUR 10M" (was EUR 0.5–10M under the 2026 programme). Eligibility reads "established within a Member State or an Associated Country". Checked first-hand on 2026-12-18 against the Work Programme 2027 ("Can you apply?") and the call page: "one or more natural persons (including individual entrepreneurs) or legal entities" from an Associated Country "intending to establish an SME or small mid-cap ... by the time of signing the EIC Accelerator grant agreement" are eligible, using the same PIC at the full-proposal stage (footnote 114). So incorporation is needed by grant signature, not before applying. A full proposal still needs a GO on a short proposal first, and short-proposal feedback takes about 4-6 weeks.

## ich-e6-r3-annex-2-eu-applies
- kind: dated
- due: 2027-01-15
- title: ICH E6(R3) Annex 2 applies in the EU
- url: https://www.ema.europa.eu/en/scientific-guidelines/ich-e6-good-clinical-practice
- watch: text
- binds: sponsors and investigators in the EU
- why: Added 2026-10-04. ICH adopted Annex 2 at Step 4 on 2026-06-03; the EU applies it from 2027-01-15. FDA issued it as final guidance on 2026-12-03 (Federal Register 2026-24478), and the Swiss application date still could not be found on 2026-12-18, so the same text arrives on three different dates. Annex 2 is where decentralised and pragmatic trial elements, and the data they generate, are addressed.

## ehds-art73-implementing-act
- kind: dated
- due: 2027-03-26
- title: EHDS Art. 73(5) — secure processing environment technical implementing act
- url: https://health.ec.europa.eu/ehealth-digital-health-and-care/european-health-data-space-regulation-ehds_en
- watch: text
- binds: European Commission
- why: The highest-leverage open door found anywhere in the survey. Drafting closes December 2026 and nobody has written a word about what a secure processing environment must technically be — the EDPB–EDPS joint opinion on the EHDS proposal contains zero occurrences of the phrase. TEHDAS2's draft input is a virtual desktop with no mention of trusted execution.

## gdpr-procedural-regulation-applies
- kind: dated
- due: 2027-04-02
- title: GDPR procedural regulation (EU) 2025/2518 applies
- url: https://publications.europa.eu/webapi/rdf/sparql?query=PREFIX+cdm%3A+%3Chttp%3A%2F%2Fpublications.europa.eu%2Fontology%2Fcdm%23%3E+PREFIX+xsd%3A+%3Chttp%3A%2F%2Fwww.w3.org%2F2001%2FXMLSchema%23%3E+SELECT+DISTINCT+%3Fcelex+WHERE+%7B+%7B+%3Fw+cdm%3Aresource_legal_id_celex+%3Fcelex+.+FILTER%28STRSTARTS%28STR%28%3Fcelex%29%2C+%2202025R2518%22%29+%7C%7C+STRSTARTS%28STR%28%3Fcelex%29%2C+%2232025R2518R%22%29%29+%7D+UNION+%7B+%3Fb+cdm%3Aresource_legal_id_celex+%2232025R2518%22%5E%5Exsd%3Astring+.+%3Fa+cdm%3Aresource_legal_amends_resource_legal+%3Fb+.+%3Fa+cdm%3Aresource_legal_id_celex+%3Fcelex+.+%7D+%7D+ORDER+BY+%3Fcelex
- watch: text
- binds: supervisory authorities; parties to cross-border complaints and investigations
- why: Added 2026-10-04. In force 2026-01-01, applies from 2027-04-02, and its Chapters III-IV only to complaints and ex officio investigations started after that date. It changes how a cross-border case against a controller runs, not what the controller must do. Watched through the Cellar SPARQL list of its versions, corrigenda and amending acts (EUR-Lex itself refuses automated clients); the countdown is the point.

## bsi-c5-2026-applies
- kind: dated
- due: 2027-06-01
- title: BSI C5:2026 applies — OPS-32 / OPS-33 become auditable criteria
- url: https://www.bsi.bund.de/EN/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Empfehlungen-nach-Angriffszielen/Cloud-Computing/Kriterienkatalog-C5/kriterienkatalog-c5_node.html
- watch: text
- binds: cloud service providers offering confidential computing
- why: The only European text that gives confidential computing an auditable vocabulary, and the only body that accepts TEE attestation as evidence at all. Conditional — it applies only if a provider offers confidential computing — so it legitimises a market rather than creating one. OPS-33.01AC's four-level attestation-strength ladder is the design constraint: provider-verifies-and-returns-only-the-result is graded weak.

## ai-act-annex-iii-high-risk
- kind: dated
- due: 2027-12-02
- title: AI Act Annex III high-risk obligations apply
- url: https://artificialintelligenceact.eu/article/6/
- watch: text
- binds: providers and deployers of Annex III systems
- why: Deferred from 2026-08-02 by Regulation (EU) 2026/1744, in force 2026-07-27. Annex III lists none of drug discovery, trial analytics or variant calling — so this date mostly does not bite. Watch it anyway, because the omnibus proved the Commission will move deadlines under pressure and no harmonised standard is yet cited in the Official Journal.

## cra-steward-reporting
- kind: dated
- due: 2027-12-11
- title: Cyber Resilience Act — open-source steward reporting obligation (Art. 24(3)) applies
- url: https://digital-strategy.ec.europa.eu/en/policies/cra-open-source
- watch: text
- binds: open-source software stewards
- why: Added 2026-10-04. Manufacturer reporting (Art. 14: early warning within 24 hours) has applied since 2026-09-11. Supplying non-monetised free and open-source software is not a commercial activity, and stewards carry Art. 24 duties without fines (Art. 64(10)); steward reporting starts on this date. Our assessment code is MIT-licensed and public, so which of these roles we occupy is the question to settle before then. Guidance C(2026) 5252 (2026-07-27) annex not yet read.

## ai-act-annex-i-high-risk
- kind: dated
- due: 2028-08-02
- title: AI Act Annex I high-risk — including MDR/IVDR products
- url: https://artificialintelligenceact.eu/annex/1/
- watch: text
- binds: providers of AI that is, or is a safety component of, an MDR/IVDR device
- why: This is where a genomic pipeline actually gets caught: MDR is Annex I Section A item 11, IVDR item 12, and the Art. 6(3) escape filters are not available to Annex I. The trigger is the intended purpose, not the algorithm — the same pipeline is out of scope in internal R&D and high-risk inside a companion diagnostic.

## ehds-secondary-use-omics
- kind: dated
- due: 2031-03-26
- title: EHDS secondary use — genomic, omics and clinical-trial data
- url: https://health.ec.europa.eu/ehealth-digital-health-and-care/european-health-data-space-regulation-ehds_en
- watch: text
- binds: data holders
- why: Not 2029. And a Swiss entity cannot be an EHDS data user before roughly 2035 without an EU establishment, because the Art. 91(2) reciprocity implementing act does not exist and Art. 75(5) carries a ten-year transition.

---

# Undated — watch the bytes

## ema-computerised-systems-gcp
- kind: undated
- title: EMA guideline on computerised systems and electronic data in clinical trials (EMA/INS/GCP/112288/2023)
- url: https://www.ema.europa.eu/en/documents/regulatory-procedural-guideline/guideline-computerised-systems-and-electronic-data-clinical-trials_en.pdf
- watch: full
- binds: sponsors and investigators
- why: The operative instrument for this whole business. Section 6.6 is the only place in the European corpus that names a distributed tamper-proof ledger, and section 4.4 is the obligation with no method ("it should be possible to validate the correct operation of the processing"). If either sentence moves, the business case moves. A PDF, so raw bytes are the right comparison. Scope note, 2026-10-04: the section 4.4 sentence sits under "Source data" and is about processing that happens during data capture, before recording — it is the obligation with no method, but it is about capture-time processing, not analysis pipelines in general. Do not cite it wider than that. EMA expects a mature draft of a GCP annex on computerised systems in late 2026 (minutes EMA/143308/2026); that is the next text likely to move here.

## eudralex-annex-22-ai
- kind: undated
- title: EU GMP Annex 22 (Artificial Intelligence) — draft, no finalisation date
- url: https://health.ec.europa.eu/medicinal-products/eudralex/eudralex-volume-4_en
- watch: text
- binds: manufacturers (GMP scope only)
- why: The most attestation-shaped text in European law — §6 test-data independency demands proof of a negative — but it governs manufacturing, not genomics or clinical analytics. No finalisation date exists, and EMA is reconsidering the central exclusion (a blanket ban on generative AI in critical GMP applications). Watching the EudraLex volume 4 index is the only way to notice. Moved 2026-10-02: EMA published the expert report of the Annex 22 workshop (EMA/156789/2026); the drafting group discussed bringing generative AI and LLMs in GMP applications into scope under a documented, risk-based control strategy. No revised text and no date; EMA minutes of 2026-06-16 say publication early 2027.

## eudralex-annex-11-revision
- kind: undated
- title: EU GMP Annex 11 (Computerised Systems) — revision, still draft
- url: https://health.ec.europa.eu/medicinal-products/eudralex/eudralex-volume-4_en
- watch: text
- binds: manufacturers (GMP scope only)
- why: The Commission page still serves the January 2011 text. The revision contains zero occurrences of AI/ML/model — AI was split into Annex 22 so the two could move independently. Its §12.6 independent audit-trail review (a peer who was not involved in the activity) is novel and, if it propagates to GCP, becomes directly relevant.

## edpb-blockchain-guidelines
- kind: undated
- title: EDPB Guidelines 02/2025 on processing personal data through blockchain — final v2.0 adopted 2026-07-07
- url: https://www.edpb.europa.eu/documents/guideline/guidelines-022025-on-processing-of-personal-data-through-blockchain_en
- watch: text
- binds: controllers
- why: Final v2.0 adopted 2026-07-07; on a mechanical comparison §52, §53 and §104 are identical to the consultation version apart from one comma. This one document determines the architecture. §52 makes the hash itself personal data and rejects unsalted, unkeyed hashes — reversing CNIL 2018. §104 rules out clear-text, encrypted and hashed personal data on-chain alike. §53 prefers perfectly-hiding commitments, which is the primitive a selective-disclosure protocol wants anyway. Watch the guidance index for a v3 or for sector guidance. URL changed 2026-10-20: the guidelines index used before had been redirecting to the public-consultations list since at least 2026-08-29, so it could not show a new version; this is the document page itself.

## edpb-scientific-research-guidelines
- kind: undated
- title: EDPB Guidelines 1/2026 on the processing of personal data for scientific research
- url: https://www.edpb.europa.eu/public-consultations/guidelines-12026-on-processing-of-personal-data-for-scientific-research_en
- watch: text
- binds: sponsors, research institutions
- why: Still a consultation draft; adoption no earlier than the 2026-09-17 plenary. Two paragraphs decide a lot: §135 (a controller even if it processes no personal data at all — so "we never see the data" is not a shield) and §165 (genetic profiles are personal data by default, anonymous only in exceptional circumstances). URL replaced 2026-10-04: the consultations index this entry used to watch returns 404. On 2026-10-03 it was still the consultation version adopted 2026-04-15 (consultation closed 2026-06-25); the 2026-09-17 plenary did not finalise it.

## ich-e6-r3-annex-2
- kind: undated
- title: ICH E6(R3) Good Clinical Practice — Annex 2 and the consolidated guideline
- url: https://www.ema.europa.eu/en/scientific-guidelines/ich-e6-good-clinical-practice
- watch: text
- binds: sponsors and investigators
- why: Principles and Annex 1 in force in the EU since 2025-07-23; Annex 2 and the consolidated text from 2027-01-15. The new §4 data governance is the substantive change. Note R3 deleted R2's retention rule and weakened the certified-copy definition, while both EMA guidelines still carry the R2 wording — plan against R2 until that is reconciled.

## ema-tmf-guideline
- kind: undated
- title: EMA guideline on the content, management and archiving of the clinical trial master file (EMA/INS/GCP/856758/2018)
- url: https://www.ema.europa.eu/en/documents/scientific-guideline/guideline-content-management-and-archiving-clinical-trial-master-file-paper-andor-electronic_en.pdf
- watch: full
- binds: sponsors and investigators
- why: In force, unrevised, and still written against ICH E6(R2) and the Directives. No revision is in the GCP IWG work plan and the ACT EU priority action that would have carried one has closed. If a revision appears it will reset the certified-copy and archiving rules this business depends on.

## rats-multi-verifier-draft
- kind: undated
- title: IETF RATS — draft-ietf-rats-multi-verifier (cascaded verification)
- url: https://datatracker.ietf.org/doc/draft-ietf-rats-multi-verifier/
- watch: pattern:(?i)(?:draft-ietf-rats-multi-verifier-\d+|Expires:\s*[^<\n]+|(?:Internet-Draft|Proposed Standard|RFC \d+))
- binds: —
- why: Standardises the case where one Verifier's Attestation Result becomes another Verifier's input. That is the composition leg of a mutual-attestation protocol being standardised in public, this year. Watching the draft revision number is enough.

## scitt-composite-evidence-draft
- kind: undated
- title: SCITT — draft-nobuo-scitt-composite-evidence-verification
- url: https://datatracker.ietf.org/doc/draft-nobuo-scitt-composite-evidence-verification/
- watch: pattern:(?i)(?:draft-nobuo-scitt-composite-evidence-verification-\d+|Expires:\s*[^<\n]+)
- binds: —
- why: Composite verification over statement graphs, with portable evidence bundles and "provide only the evidence needed for the profile". Closest published thing to the Synoptis composition. About 21 SCITT profile drafts are colonising this space; a clinical-trials profile would go here.

## slsa-verification-summary
- kind: undated
- title: SLSA Verification Summary Attestation
- url: https://slsa.dev/spec/v1.1/verification_summary
- watch: text
- binds: —
- why: The composition leg, already standardised and deployed: a verifier evaluates a producer's evidence against policy and emits a signed summary consumers use instead of the underlying attestations. Critically, it does NOT require its verifier to be independent — which is exactly the gap the Synoptis novelty claim sits in. Watch for that requirement appearing.

## ro-crate-signing
- kind: undated
- title: RO-Crate — the open signing issue
- url: https://github.com/ResearchObject/ro-crate/issues/282
- watch: text
- binds: —
- why: RO-Crate 1.3 puts integrity out of scope and the signing issue (#282, "Use Case: Signing RO-Crates") has been open since 2023-12-18 with four abandoned proposals; on 2026-11-18 still open, 4 comments, last updated 2025-12-17. Corrected 2026-11-18: until then this entry pointed at issues/312, which GitHub redirects to an unrelated pull request ("Update favicons and redirects", merged 2024-06-06), so the watch saw nothing about signing from the day it was added. Workflow Run RO-Crate has shipped 0.6.0 (2026-09-07) after 0.5.0 (2024-06-19); the earlier "one release" note was out of date. Nextflow's nf-prov already emits both WRROC and BioCompute Objects and signs neither. If someone closes this issue, the sharpest available wedge closes with it.

## nf-prov-releases
- kind: undated
- title: Nextflow nf-prov plugin — releases
- url: https://github.com/nextflow-io/nf-prov/releases
- watch: text
- binds: —
- why: The concrete insertion point. It already emits WRROC and IEEE 2791 BioCompute Objects into an installed base of pharma users, and signs nothing. A signing release from upstream would remove the wedge; a quiet one would mean the door is still open.

## seqera-gxp
- kind: undated
- title: Seqera — GxP offering
- url: https://seqera.io/solutions/gxp/
- watch: text
- binds: —
- why: The incumbent that owns the customer — "14 of 20 top pharma" — launched a full GxP tier on 2026-04-30 with GAMP5 templates and Part 11 / Annex 11 aligned change tracking. Its own GxP page returns zero for "cryptograph" and "signature". The estimated open water is 12–18 months; this page is how that estimate gets revised.

## swissethics-general-consent
- kind: undated
- title: swissethics — General Consent templates, and the genomic-research consent template (published 2025-11-11)
- url: https://swissethics.ch/en/documents/generalkonsent
- watch: text
- binds: Swiss research institutions
- why: The General Consent is still the 2019 generation. Corrected 2026-10-03: a template for genomic research, "Information und Einwilligung für genomische Forschung" v2025-1.0, was announced as published on 2025-11-11 (optional, germline only), so the earlier note on this list that no such template existed was already wrong when written. The documents page still marks it "under review" while the announcement calls it usable — that disagreement is unresolved. Coded genetic data needs actual consent under HFG Art. 32(2) (coded non-genetic data runs on information plus a right to object under HFG Art. 33(2) and HFV Art. 32). Watch for the template leaving review.

## sphn-ethical-framework
- kind: undated
- title: SPHN — Ethical Framework and ELSI guidance
- url: https://sphn.ch/document/ethical-framework/
- binds: SPHN member institutions
- why: The clearest unmet expectation found in Europe: the framework (PDF of 2018-05-07) says "Participating institutions should have mechanisms in place that ensure revocations of consent are swiftly acted upon across the Network", and ships no mechanism. Corrected 2026-11-18: this entry used to say the framework "obliges"; the text is a "should", a recommendation. The old URL (/document-categories/ethical-framework/) now redirects (301) here. Also note SPHN has already committed its federated-query layer to Tune Insight (homomorphic encryption plus secure multi-party computation) — a TEE-first pitch lands in the other camp.

## ai-act-definition-guidelines
- kind: undated
- title: Commission guidelines on the definition of an AI system
- url: https://digital-strategy.ec.europa.eu/en/library/commission-publishes-guidelines-ai-system-definition-facilitate-first-ai-acts-rules-application
- watch: text
- binds: providers and deployers
- why: Admitted by the second route — the `/eu-ai-act` page cites it as `definition-guidelines`. It decides whether a rule-based pipeline is an AI system at all, which is the first question every check has to answer and the one that keeps most genomics tooling outside the Regulation. If it moves, the point `not-every-tool-is-an-ai-system` moves with it.

## ai-act-gpai-guidelines
- kind: undated
- title: Commission guidelines on the scope of the obligations for providers of general-purpose AI models
- url: https://digital-strategy.ec.europa.eu/en/library/guidelines-scope-obligations-providers-general-purpose-ai-models-under-ai-act
- watch: text
- binds: providers of general-purpose AI models, and anyone who fine-tunes one
- why: Admitted by the second route — cited as `gpai-guidelines`. It carries the fine-tuning threshold that decides whether someone adapting a third-party model becomes a downstream provider. Two published points rest on it (`calling-an-api`, `fine-tuning`), and both are the answer researchers most often get wrong.

## ai-act-transparency-guidelines
- kind: undated
- title: Commission guidelines on transparency obligations for AI-generated content (Art. 50)
- url: https://digital-strategy.ec.europa.eu/en/policies/guidelines-transparency-ai-generated-content
- watch: text
- binds: providers and deployers of systems that interact with people or generate content
- why: Admitted by the second route — cited as `transparency-guidelines`. Article 50 is the one obligation that actually reaches this project's own services, so this is the single most self-implicating page on the list: our published pages are themselves AI-drafted text about AI regulation. Two points rest on it (`art-50-is-live`, `art-50-carve-outs`), and the record already carries one discrepancy about this document's own date.

## ai-act-highrisk-draft-guidelines
- kind: undated
- title: Draft Commission guidelines on the classification of high-risk AI systems
- url: https://digital-strategy.ec.europa.eu/en/library/draft-commission-guidelines-classification-high-risk-ai-systems
- watch: text
- binds: providers of Annex I and Annex III systems
- why: Admitted by the second route — cited as `highrisk-draft-guidelines`. Still marked draft on 2026-09-13, and its finalisation is precisely the event the published page needs to notice, because `no-conformity-target-yet` says out loud that no harmonised target exists to build against.

## ai-act-highrisk-guidelines-page
- kind: undated
- title: Commission status page for the high-risk classification guidelines
- url: https://digital-strategy.ec.europa.eu/en/policies/guidelines-ai-high-risk-systems
- watch: text
- binds: —
- why: Admitted by the second route — cited as `highrisk-guidelines-page`. The status page usually moves before the document does, so it is the earlier of the two signals that the draft above has been settled.

## mdcg-2025-6-mdr-ai-interplay
- kind: undated
- title: MDCG 2025-6 — interplay between the Medical Device Regulations and the AI Act
- url: https://health.ec.europa.eu/document/download/b78a17d7-e3cd-4943-851d-e02a2f22bbb4_en?filename=mdcg_2025-6_en.pdf
- watch: full
- binds: manufacturers of AI that is, or is a safety component of, an MDR/IVDR device
- why: Admitted by the second route — cited as `mdcg-2025-6`. It is the bridge between the dated trigger `ai-act-annex-i-high-risk` and what a genomic pipeline inside a companion diagnostic actually has to do, and it is the only guidance that reads the two regimes together. A PDF, so raw bytes are the right comparison.

## eur-lex-ai-omnibus
- kind: undated
- title: Regulation (EU) 2026/1744 — the AI omnibus, Official Journal text
- url: https://eur-lex.europa.eu/eli/reg/2026/1744/oj/eng
- watch: text
- binds: —
- why: Permanently unreachable, and since 2026-09-14 the mechanism is known rather than assumed: EUR-Lex answers this route with **HTTP 202 and a 2,038-byte script-only interstitial**. Stripping the script leaves the empty string, whose digest is `e3b0c442…b855`. Recorded as a baseline it would have read `unchanged` on every later run — a permanent green light on the Official Journal text that the published high-risk dates rest on. The fetcher now rejects both halves (non-200, and a body that normalises to nothing), so this reports `unreachable`. Since 2026-10-04 the act is also watched through Cellar (`eurlex-omnibus-versions`), which closes the gap for change detection; this entry stays so that the EUR-Lex block itself keeps showing: the dates were corroborated across four law-firm analyses, the OJ text has never been read first-hand, and whether the co-legislators kept a standards-readiness trigger or fixed dates is still unresolved.

---

# Added 2026-10-04 — the sources the first seeding left out

The 2026-10-03 agent-team check found that FDA, Swissmedic and the Swiss data protection law had no entry at all, although the project ledger said they were being watched. Admitted by both routes: as unresolved questions from that check, or because the published page cites them.

## ai-act-art50-guidelines-text
- kind: undated
- title: Commission guidelines on Article 50 transparency obligations, C(2026) 7702 final (OJ C/2026/6005) — the document itself
- url: https://ec.europa.eu/newsroom/dae/redirection/document/131215
- watch: full
- binds: providers and deployers under Art. 50
- why: Admitted by the second route — cited as `art50-guidelines-text`. The published page cites its paragraph numbers (21, 42-45, 131, 133-138, 153), so a new revision would move claims. Content approved 2026-07-20 (C(2026) 5054 final); formally adopted 2026-11-05 as C(2026) 7702 final and published as OJ C/2026/6005 on 2026-11-12, with the same paragraph numbering (checked 2026-12-19). Moved on 2026-12-21 from the AI Act Service Desk copy, which still serves the July bytes, to the Commission's own document link, which has served the adopted text since November; the OJ text itself sits behind EUR-Lex, which refuses automated clients. A PDF, so raw bytes.

## ai-act-highrisk-consultation
- kind: undated
- title: Commission targeted consultation on the draft high-risk classification guidelines
- url: https://digital-strategy.ec.europa.eu/en/consultations/targeted-consultation-draft-guidelines-classification-high-risk-artificial-intelligence-systems
- watch: text
- binds: —
- why: Admitted by the second route — cited as `highrisk-consultation`. Closed 2026-07-23 and carries the only stated date for the final guidelines: "by the end of 2026".

## ai-act-enforcement-page
- kind: undated
- title: Commission page on the enforcement framework of the AI Act
- url: https://digital-strategy.ec.europa.eu/en/policies/enforcement-ai-act
- watch: text
- binds: —
- why: Admitted by the second route — cited as `enforcement-page`. On 2026-10-03 it described the framework and listed no decision. The `penalties` point says no confirmed enforcement exists; this is where the first one is most likely to appear first-hand.

## fda-ai-drug-decision-guidance
- kind: undated
- title: FDA draft guidance FDA-2024-D-4689 — AI to support regulatory decision-making for drugs and biologics
- url: https://www.fda.gov/regulatory-information/search-fda-guidance-documents/considerations-use-artificial-intelligence-support-regulatory-decision-making-drug-and-biological
- watch: text
- binds: sponsors using AI to produce evidence for FDA
- why: Settled on 2026-10-03 after a month of contradictory reports: still "Draft Level 1 Guidance" (content current 2025-01-06), and the only Federal Register notice is the 2025-01-07 draft. The "final by Q2 2026" claim traced to a CRO blog. Finalisation is the event. Added 2026-11-18: since 2026-11-16 every FDA page carries the banner "Per Executive Order 14434, federal agencies are now using "Super Intelligence" (SI) in place of "Artificial Intelligence" (AI)" — the likely cause of this page's digest change. FDA's notice on it says previously issued documents "remain in effect as written" and are conformed at their next substantive revision, so no obligation changed; but the final version may be issued under an "SI" title and a different URL. If this page stops matching, search the guidance database for the docket number FDA-2024-D-4689, not the title.

## fda-e6r3-annex-2
- kind: undated
- title: FDA page for ICH E6(R3) Annex 2
- url: https://www.fda.gov/regulatory-information/search-fda-guidance-documents/e6r3-good-clinical-practice-annex-2
- watch: text
- binds: sponsors and investigators under FDA
- why: E6(R3) principles and Annex 1 are final at FDA (Federal Register 2025-09-09). Annex 2 reached ICH Step 4 on 2026-06-03 and is final at FDA from the Federal Register notice of 2026-12-03 (2026-24478, docket FDA-2024-D-5601), published as one combined document with the Principles and Annex 1; the FDA page still showed draft on 2026-10-03.

## fda-cdrh-guidance-plan
- kind: undated
- title: CDRH proposed guidances for the coming fiscal year (A-list and B-list)
- url: https://www.fda.gov/medical-devices/guidance-documents-medical-devices-and-radiation-emitting-products/cdrh-proposed-guidances-fiscal-year-2027-fy-2027
- watch: text
- binds: device manufacturers, including AI-enabled device software
- why: The FY2027 list (2026-10-01) put the AI-enabled device software lifecycle guidance, now titled "Marketing Submission and Lifecycle Management Recommendations for AI-Enabled Device Software Functions", on the A-list for finalisation, and carries the all-device PCCP draft over. The URL is per fiscal year; replace it each October. Comments on the list are invited "by November 30, 2026" (docket FDA-2012-N-1021). Added 2026-11-18: since 2026-11-16 FDA uses "Super Intelligence" (SI) for "AI" in newly issued documents (Executive Order 14434; see `fda-ai-drug-decision-guidance`), so the final AI-enabled device guidance may be issued under an "SI" title.

## fda-csa-guidance
- kind: undated
- title: FDA Computer Software Assurance for production and quality management system software
- url: https://www.fda.gov/regulatory-information/search-fda-guidance-documents/computer-software-assurance-production-and-quality-management-system-software
- watch: text
- binds: manufacturers; prospectively sponsors using AI in clinical investigations
- why: Final, revised 2026-02. CDER's July 2026 agenda lists a draft "CSA for AI-Based Systems in Drug Manufacturing and Clinical Investigations" — the first FDA text that would put assurance of AI-based systems inside clinical investigations, which is our ground.

## fda-electronic-systems-qa
- kind: undated
- title: FDA Q&A — electronic systems, records and signatures in clinical investigations (FDA-2017-D-1105)
- url: https://www.fda.gov/regulatory-information/search-fda-guidance-documents/electronic-systems-electronic-records-and-electronic-signatures-clinical-investigations-questions
- watch: text
- binds: sponsors, investigators, IRBs
- why: Final since 2024-10, unrevised on 2026-10-03. The operative FDA text on audit trails and e-signatures in trials while Part 11 audit-trail enforcement stays relaxed under the 2003 guidance.

## doj-data-security-program
- kind: undated
- title: US Department of Justice — Data Security Program (28 CFR Part 202)
- url: https://www.justice.gov/nsd/data-security
- watch: text
- binds: U.S. persons; indirectly their non-US counterparties
- why: Bulk human genomic data is "more than 100 U.S. persons" and may not go to a country of concern. A Swiss company is not a U.S. person, but §202.304 (evasion) is not limited to U.S. persons and US customers may require §202.302 onward-transfer clauses. Last FAQ 2025-09-24; no 2026 amendment on 2026-10-03.

## swissmedic-ich-e6r3
- kind: undated
- title: Swissmedic — introduction of ICH E6(R3) in Switzerland
- url: https://www.swissmedic.ch/en/news-reference/all-announcements/einfuehrung-der-leitlinie-ICH-GCP-E6-R3
- watch: text
- binds: sponsors and investigators in Switzerland
- why: ClinO (KlinV) applies E6(R3) principles and Annex 1 from 2025-08-15. The Swiss date for Annex 2 could not be found on 2026-10-03 — the notice is most likely to appear here. Swissmedic had no AI- or computerised-system-specific GCP guidance on that date.

## bag-hfg-revision
- kind: undated
- title: BAG — revision of the Human Research Act (HFG)
- url: https://www.bag.admin.ch/de/humanforschung-revision-hfg-stfg
- watch: text
- binds: Swiss researchers and research institutions
- why: Draft in preparation. On 2026-10-03 this page said consultation opens in Q2 2027 while the BAG overview page still said a draft by end of 2026 — a disagreement inside one office. The consent rules for coded genetic data (HFG Art. 32(2)) are the clause to watch.

## bj-ai-regulation
- kind: undated
- title: Federal Office of Justice — Swiss approach to AI regulation
- url: https://www.bj.admin.ch/de/kuenstliche-intelligenz
- watch: text
- binds: —
- why: Following the Federal Council decision of 2025-02 to ratify the Council of Europe AI Convention, a consultation draft is promised "bis Ende 2026". Not published on 2026-10-03.

## bakom-electronic-signature
- kind: undated
- title: BAKOM — electronic signature (ZertES) and recognition with the EU
- url: https://www.bakom.admin.ch/de/elektronische-signatur
- watch: text
- binds: qualified trust service providers and anyone relying on ZertES signatures in the EU
- why: ZertES itself unchanged since 2020; technical rules (TAV, Ausgabe 3) in force since 2025-11-01. On mutual recognition with eIDAS, BAKOM used to write that an agreement before end of 2026 was "wenig wahrscheinlich". Re-read 2026-11-18: that phrase is gone, and the page now says "Die Gespräche mit der Europäischen Kommission sind derzeit im Gange. Aufgrund der bestehenden Abhängigkeiten lassen sich dennoch weder konkrete Meilensteine festlegen noch eine detaillierte Planung der Arbeiten vornehmen." (header still "Veröffentlicht am 19. August 2026"; the date of the wording change is not shown). The outlook moved from "unlikely by end of 2026" to "no milestones can be set" — neither nearer nor further. Our signing plan assumes ZertES; its value in the EU turns on this page.

## swiss-eu-package
- kind: undated
- title: SECO — Switzerland-EU mutual recognition agreement (MRA), part of the Switzerland-EU package
- url: https://www.seco.admin.ch/de/mra-schweiz-eu
- watch: text
- binds: —
- why: Signed 2026-03-02, sent to parliament 2026-03-13 (26.023). The Council of States debated it 2026-09-28 to 2026-10-01 and again on 2026-12-07; the National Council debated it 2026-12-07 to 2026-12-16 and adopted the main federal decree (approval and implementation of the Bilaterale III agreements) in its overall vote on 2026-12-16, 112 yes, 81 no, 5 abstentions. On 2026-12-18 parlament.ch lists the business as "Mehrere Entwürfe in Beratung" and no final vote is recorded. The medical device MRA update is part of it and not in force. Watched through the SECO MRA page because the FDFA package page answers automated clients with HTTP 403 (2026-10-04); read the parliamentary stage from the parlament.ch record for 26.023 (ws.parlament.ch OData answers plain requests).

## digisante-health-data-space
- kind: undated
- title: DigiSanté — federal act on a Swiss health data space (BDG)
- url: https://www.digisante.admin.ch/de/bundesgesetz-datenraum-gesundheit
- watch: text
- binds: —
- why: No consultation yet. Two legal opinions on federal competence for this act were published 2026-08-27. The electronic health record act (EGDG) passed the National Council 2026-09-14 (134-53-10).

## edoeb-news-2026
- kind: undated
- title: FDPIC (EDÖB) — 2026 announcements index
- url: https://www.edoeb.admin.ch/de/2026-de
- watch: text
- binds: controllers and processors under the FADP
- why: The cheapest way to notice new FDPIC guidance. On 2026-10-03 there was none specific to pseudonymisation, blockchain or genetic data. Its 33rd annual report (2026-06-30) holds that research reuse is already justified under FADP Art. 31 and 39. The URL is per year; add the next year in January.

## edoeb-data-breach-guide
- kind: undated
- title: FDPIC guide on data security breaches (FADP Art. 24)
- url: https://www.edoeb.admin.ch/de/leitfaden-data-breach
- watch: text
- binds: controllers and processors under the FADP
- why: v1.2 of 2025-04-23. No hour count: "so rasch als möglich". For health and biometric data it says a high risk is to be assumed "in vielen Fällen". The GDPR equivalent is 72 hours; a check service has to carry both.

## bj-adequate-countries
- kind: undated
- title: Federal Office of Justice — countries recognised as providing adequate data protection (FADP Annex 1)
- url: https://www.bj.admin.ch/de/schweizerische-anerkennung-von-staaten-die-einen-angemessenen-datenschutz-gewaehrleisten
- watch: text
- binds: anyone disclosing personal data abroad from Switzerland
- why: 44 entries, last changed 2024-09-15 (US limited to DPF-certified companies). A machine can check a destination against this list; it cannot judge safeguards for countries not on it.

## edpb-anonymisation-guidelines
- kind: undated
- title: EDPB Guidelines 02/2026 on anonymisation — consultation closed 2026-10-30, final version pending
- url: https://www.edpb.europa.eu/public-consultations/guidelines-022026-on-anonymisation_en
- watch: text
- binds: anyone claiming data is anonymous
- why: v1.0 adopted 2026-07-07; consultation until 2026-10-30. Seen 2026-11-18: the feedback received has been published (entries dated 2026-10-30) and no final version exists yet. The final version will likely appear on the documents page (/documents/guideline/guidelines-022026-on-anonymisation_en) rather than on this consultation page, so this URL may need moving when it does. Three tests: no record isolation, no linkage, no inference. Lists easily reversed pseudonyms as clearly not anonymous. With the French Conseil d'Etat ruling of 2026-02-13 (n°498628) this is the line that decides whether a hash on our chain is personal data.

## ema-gcp-iwg
- kind: undated
- title: EMA GCP Inspectors Working Group — documents and work plan
- url: https://www.ema.europa.eu/en/human-regulatory-overview/research-development/compliance-research-development/good-clinical-practice/good-clinical-practice-inspectors-working-group
- watch: text
- binds: sponsors and investigators in the EU
- why: EMA minutes of 2026-06-16 expected a mature draft of a GCP annex on computerised systems in late 2026; none was published. The GCP IWG 2027–2029 work plan (EMA/INS/GCP/188696/2026, published 2026-12-07) lists "Develop an Annex on AI used in clinical trials to the GCP IWG Guideline on computerised systems and electronic data in clinical trials", and the 2025 annual report says drafting began in 2025 and the annex will address "both traditional and generative AI applications". No draft and no date. It would be the first addition to the text section 6.6 of our operative guideline lives in.

## ema-fda-ai-principles
- kind: undated
- title: EMA and FDA — guiding principles of good AI practice in drug development (2026-01)
- url: https://www.ema.europa.eu/en/documents/other/guiding-principles-good-ai-practice-drug-development_en.pdf
- watch: full
- binds: developers and users of AI producing evidence for regulators
- why: Admitted by the second route — cited as `ema-fda-ai-principles` on the data-regulation page. Principle 6 asks for provenance, processing steps and analytical decisions to be documented in a traceable and verifiable manner. An earlier note of ours said the document declares itself non-binding; no such sentence was found in the EMA PDF or on the FDA page on 2026-10-03. A PDF, so raw bytes.

## ecfr-part11-versions
- kind: undated
- title: eCFR version history for 21 CFR Part 11
- url: https://www.ecfr.gov/api/versioner/v1/versions/title-21.json?part=11
- watch: full
- binds: anyone keeping electronic records under FDA requirements
- why: Admitted by the second route — cited as `ecfr-part11`. The version list moves when the Part is amended; last amendment 2023-03-02. JSON, so raw bytes.

## fda-part11-scope-guidance
- kind: undated
- title: FDA guidance — Part 11 scope and application (2003)
- url: https://www.fda.gov/regulatory-information/search-fda-guidance-documents/part-11-electronic-records-electronic-signatures-scope-and-application
- watch: text
- binds: anyone keeping electronic records under FDA requirements
- why: Admitted by the second route — cited as `fda-part11-scope`. The source of FDA's enforcement discretion on Part 11 audit trails. Final, unrevised on 2026-10-03; withdrawal or revision would change what Part 11 means in practice.

## cra-reporting-page
- kind: undated
- title: European Commission — Cyber Resilience Act reporting obligations
- url: https://digital-strategy.ec.europa.eu/en/policies/cra-reporting
- watch: text
- binds: manufacturers of products with digital elements
- why: Admitted by the second route — cited as `cra-reporting-page`. Reporting under Art. 14 applies from 2026-09-11 and ENISA's platform opened that day in an initial version that did not yet take voluntary reports.

## ecfr-part202-versions
- kind: undated
- title: eCFR version history for 28 CFR Part 202 (DOJ bulk sensitive data rule)
- url: https://www.ecfr.gov/api/versioner/v1/versions/title-28.json?part=202
- watch: full
- binds: U.S. persons; indirectly their non-US counterparties
- why: Admitted by the second route — cited as `ecfr-part202`. The bulk threshold for human genomic data (more than 100 U.S. persons, §202.205(a)) and the list of countries of concern (§202.601) are read from the rule, not from the DOJ overview page. Last amended 2025-04-18. JSON, so raw bytes.

## bag-hr-overview
- kind: undated
- title: Federal Office of Public Health — overview of human research regulation
- url: https://www.bag.admin.ch/de/die-regelung-der-humanforschung-in-der-schweiz
- watch: text
- binds: —
- why: Admitted by the second route — cited as `bag-hr-overview`. On 2026-10-04 it still said a draft revision of the HFG by end of 2026, while the revision page (`bag-hfg-revision`) said consultation in Q2 2027. Re-read 2026-11-18: "Ende 2026" and every other date are gone; the page now only says the Federal Council on 7 June 2024 asked the EDI "das Humanforschungsgesetz zu revidieren und ihm einen Gesetzesentwurf zu unterbreiten" and points to the revision page. The conflict is gone on this side (when the wording changed is not shown); `bag-hfg-revision` was not re-read on 2026-11-18. Watch for the two diverging again.

---

# Swiss statutes via the fedlex SPARQL endpoint — added 2026-10-04

## fedlex-hfg-versions
- kind: undated
- title: fedlex — version list of the Human Research Act (Humanforschungsgesetz), SR 810.30 (HFG)
- url: https://fedlex.data.admin.ch/sparqlendpoint?query=PREFIX+jolux%3A+%3Chttp%3A%2F%2Fdata.legilux.public.lu%2Fresource%2Fontology%2Fjolux%23%3E+SELECT+%3Fcons+%3Fdate+WHERE+%7B+%3Fcons+jolux%3AisMemberOf+%3Chttps%3A%2F%2Ffedlex.data.admin.ch%2Feli%2Fcc%2F2013%2F617%3E+%3B+jolux%3AdateApplicability+%3Fdate+.+%7D+ORDER+BY+DESC%28%3Fdate%29
- watch: full
- binds: anyone doing research involving humans in Switzerland
- why: Added 2026-10-04. fedlex serves the consolidated text only through version-specific addresses and a script-rendered page, so the text itself cannot be watched; until today the Swiss statutes on the data-regulation page were carried as `unwatchable`. Their official SPARQL endpoint can list every consolidated version of an act with its date of applicability, and a new version of the text always arrives as a new entry in that list. This watches the list — 7 versions on 2026-10-04, latest applicable from 2023-09-01. A change means a new version exists and must be read; it does not say what changed. The result is XML and its digest was stable across repeated fetches.

## fedlex-hfv-versions
- kind: undated
- title: fedlex — version list of the Human Research Ordinance (Humanforschungsverordnung), SR 810.301 (HFV)
- url: https://fedlex.data.admin.ch/sparqlendpoint?query=PREFIX+jolux%3A+%3Chttp%3A%2F%2Fdata.legilux.public.lu%2Fresource%2Fontology%2Fjolux%23%3E+SELECT+%3Fcons+%3Fdate+WHERE+%7B+%3Fcons+jolux%3AisMemberOf+%3Chttps%3A%2F%2Ffedlex.data.admin.ch%2Feli%2Fcc%2F2013%2F642%3E+%3B+jolux%3AdateApplicability+%3Fdate+.+%7D+ORDER+BY+DESC%28%3Fdate%29
- watch: full
- binds: researchers reusing health data or samples
- why: Added 2026-10-04. fedlex serves the consolidated text only through version-specific addresses and a script-rendered page, so the text itself cannot be watched; until today the Swiss statutes on the data-regulation page were carried as `unwatchable`. Their official SPARQL endpoint can list every consolidated version of an act with its date of applicability, and a new version of the text always arrives as a new entry in that list. This watches the list — 7 versions on 2026-10-04, latest applicable from 2024-11-01. A change means a new version exists and must be read; it does not say what changed. The result is XML and its digest was stable across repeated fetches.

## fedlex-klinv-versions
- kind: undated
- title: fedlex — version list of the Clinical Trials Ordinance (Verordnung über klinische Versuche), SR 810.305 (KlinV / ClinO)
- url: https://fedlex.data.admin.ch/sparqlendpoint?query=PREFIX+jolux%3A+%3Chttp%3A%2F%2Fdata.legilux.public.lu%2Fresource%2Fontology%2Fjolux%23%3E+SELECT+%3Fcons+%3Fdate+WHERE+%7B+%3Fcons+jolux%3AisMemberOf+%3Chttps%3A%2F%2Ffedlex.data.admin.ch%2Feli%2Fcc%2F2013%2F643%3E+%3B+jolux%3AdateApplicability+%3Fdate+.+%7D+ORDER+BY+DESC%28%3Fdate%29
- watch: full
- binds: sponsors and investigators in Swiss clinical trials
- why: Added 2026-10-04. fedlex serves the consolidated text only through version-specific addresses and a script-rendered page, so the text itself cannot be watched; until today the Swiss statutes on the data-regulation page were carried as `unwatchable`. Their official SPARQL endpoint can list every consolidated version of an act with its date of applicability, and a new version of the text always arrives as a new entry in that list. This watches the list — 11 versions on 2026-10-04, latest applicable from 2025-08-15. A change means a new version exists and must be read; it does not say what changed. The result is XML and its digest was stable across repeated fetches.

## fedlex-gumg-versions
- kind: undated
- title: fedlex — version list of the Genetic Testing Act (Bundesgesetz über genetische Untersuchungen beim Menschen), SR 810.12 (GUMG)
- url: https://fedlex.data.admin.ch/sparqlendpoint?query=PREFIX+jolux%3A+%3Chttp%3A%2F%2Fdata.legilux.public.lu%2Fresource%2Fontology%2Fjolux%23%3E+SELECT+%3Fcons+%3Fdate+WHERE+%7B+%3Fcons+jolux%3AisMemberOf+%3Chttps%3A%2F%2Ffedlex.data.admin.ch%2Feli%2Fcc%2F2022%2F537%3E+%3B+jolux%3AdateApplicability+%3Fdate+.+%7D+ORDER+BY+DESC%28%3Fdate%29
- watch: full
- binds: anyone performing or ordering genetic tests
- why: Added 2026-10-04. fedlex serves the consolidated text only through version-specific addresses and a script-rendered page, so the text itself cannot be watched; until today the Swiss statutes on the data-regulation page were carried as `unwatchable`. Their official SPARQL endpoint can list every consolidated version of an act with its date of applicability, and a new version of the text always arrives as a new entry in that list. This watches the list — 2 versions on 2026-10-04, latest applicable from 2025-08-01. A change means a new version exists and must be read; it does not say what changed. The result is XML and its digest was stable across repeated fetches.

## fedlex-dsg-versions
- kind: undated
- title: fedlex — version list of the Federal Act on Data Protection (Datenschutzgesetz), SR 235.1 (DSG / FADP)
- url: https://fedlex.data.admin.ch/sparqlendpoint?query=PREFIX+jolux%3A+%3Chttp%3A%2F%2Fdata.legilux.public.lu%2Fresource%2Fontology%2Fjolux%23%3E+SELECT+%3Fcons+%3Fdate+WHERE+%7B+%3Fcons+jolux%3AisMemberOf+%3Chttps%3A%2F%2Ffedlex.data.admin.ch%2Feli%2Fcc%2F2022%2F491%3E+%3B+jolux%3AdateApplicability+%3Fdate+.+%7D+ORDER+BY+DESC%28%3Fdate%29
- watch: full
- binds: controllers and processors under Swiss law
- why: Added 2026-10-04. fedlex serves the consolidated text only through version-specific addresses and a script-rendered page, so the text itself cannot be watched; until today the Swiss statutes on the data-regulation page were carried as `unwatchable`. Their official SPARQL endpoint can list every consolidated version of an act with its date of applicability, and a new version of the text always arrives as a new entry in that list. This watches the list — 3 versions on 2026-10-04, latest applicable from 2025-07-07. A change means a new version exists and must be read; it does not say what changed. The result is XML and its digest was stable across repeated fetches.

## fedlex-dsv-versions
- kind: undated
- title: fedlex — version list of the Data Protection Ordinance (Datenschutzverordnung), SR 235.11 (DSV / OPDo)
- url: https://fedlex.data.admin.ch/sparqlendpoint?query=PREFIX+jolux%3A+%3Chttp%3A%2F%2Fdata.legilux.public.lu%2Fresource%2Fontology%2Fjolux%23%3E+SELECT+%3Fcons+%3Fdate+WHERE+%7B+%3Fcons+jolux%3AisMemberOf+%3Chttps%3A%2F%2Ffedlex.data.admin.ch%2Feli%2Fcc%2F2022%2F568%3E+%3B+jolux%3AdateApplicability+%3Fdate+.+%7D+ORDER+BY+DESC%28%3Fdate%29
- watch: full
- binds: controllers and processors under Swiss law
- why: Added 2026-10-04. fedlex serves the consolidated text only through version-specific addresses and a script-rendered page, so the text itself cannot be watched; until today the Swiss statutes on the data-regulation page were carried as `unwatchable`. Their official SPARQL endpoint can list every consolidated version of an act with its date of applicability, and a new version of the text always arrives as a new entry in that list. This watches the list — 5 versions on 2026-10-04, latest applicable from 2025-12-01. A change means a new version exists and must be read; it does not say what changed. The result is XML and its digest was stable across repeated fetches.

## fedlex-isg-versions
- kind: undated
- title: fedlex — version list of the Information Security Act (Informationssicherheitsgesetz), SR 128 (ISG)
- url: https://fedlex.data.admin.ch/sparqlendpoint?query=PREFIX+jolux%3A+%3Chttp%3A%2F%2Fdata.legilux.public.lu%2Fresource%2Fontology%2Fjolux%23%3E+SELECT+%3Fcons+%3Fdate+WHERE+%7B+%3Fcons+jolux%3AisMemberOf+%3Chttps%3A%2F%2Ffedlex.data.admin.ch%2Feli%2Fcc%2F2022%2F232%3E+%3B+jolux%3AdateApplicability+%3Fdate+.+%7D+ORDER+BY+DESC%28%3Fdate%29
- watch: full
- binds: operators listed in Art. 74b, including listed hospitals and licensed laboratories
- why: Added 2026-10-04. fedlex serves the consolidated text only through version-specific addresses and a script-rendered page, so the text itself cannot be watched; until today the Swiss statutes on the data-regulation page were carried as `unwatchable`. Their official SPARQL endpoint can list every consolidated version of an act with its date of applicability, and a new version of the text always arrives as a new entry in that list. This watches the list — 4 versions on 2026-10-04, latest applicable from 2025-10-01. A change means a new version exists and must be read; it does not say what changed. The result is XML and its digest was stable across repeated fetches.

## fedlex-zertes-versions
- kind: undated
- title: fedlex — version list of the Federal Act on Electronic Signatures (ZertES), SR 943.03 (ZertES)
- url: https://fedlex.data.admin.ch/sparqlendpoint?query=PREFIX+jolux%3A+%3Chttp%3A%2F%2Fdata.legilux.public.lu%2Fresource%2Fontology%2Fjolux%23%3E+SELECT+%3Fcons+%3Fdate+WHERE+%7B+%3Fcons+jolux%3AisMemberOf+%3Chttps%3A%2F%2Ffedlex.data.admin.ch%2Feli%2Fcc%2F2016%2F752%3E+%3B+jolux%3AdateApplicability+%3Fdate+.+%7D+ORDER+BY+DESC%28%3Fdate%29
- watch: full
- binds: trust service providers and anyone relying on Swiss qualified signatures
- why: Added 2026-10-04. fedlex serves the consolidated text only through version-specific addresses and a script-rendered page, so the text itself cannot be watched; until today the Swiss statutes on the data-regulation page were carried as `unwatchable`. Their official SPARQL endpoint can list every consolidated version of an act with its date of applicability, and a new version of the text always arrives as a new entry in that list. This watches the list — 2 versions on 2026-10-04, latest applicable from 2020-01-01. A change means a new version exists and must be read; it does not say what changed. The result is XML and its digest was stable across repeated fetches.

---

# EU acts via the Publications Office Cellar SPARQL endpoint — added 2026-10-04

## eurlex-aiact-versions
- kind: undated
- title: Cellar — consolidated versions, corrigenda and amending acts of Regulation (EU) 2024/1689 (AI Act)
- url: https://publications.europa.eu/webapi/rdf/sparql?query=PREFIX+cdm%3A+%3Chttp%3A%2F%2Fpublications.europa.eu%2Fontology%2Fcdm%23%3E+PREFIX+xsd%3A+%3Chttp%3A%2F%2Fwww.w3.org%2F2001%2FXMLSchema%23%3E+SELECT+DISTINCT+%3Fcelex+WHERE+%7B+%7B+%3Fw+cdm%3Aresource_legal_id_celex+%3Fcelex+.+FILTER%28STRSTARTS%28STR%28%3Fcelex%29%2C+%2202024R1689%22%29+%7C%7C+STRSTARTS%28STR%28%3Fcelex%29%2C+%2232024R1689R%22%29%29+%7D+UNION+%7B+%3Fb+cdm%3Aresource_legal_id_celex+%2232024R1689%22%5E%5Exsd%3Astring+.+%3Fa+cdm%3Aresource_legal_amends_resource_legal+%3Fb+.+%3Fa+cdm%3Aresource_legal_id_celex+%3Fcelex+.+%7D+%7D+ORDER+BY+%3Fcelex
- watch: full
- binds: providers and deployers of AI systems
- why: Added 2026-10-04. EUR-Lex answers automated clients with a challenge page, so the text of EU acts could only be re-read by hand and every claim resting on them was carried as a permanent gap. The Publications Office's Cellar SPARQL endpoint, which holds the same documents, lists every consolidated version, every corrigendum and every act recorded as amending this one, and all three are how an EU text changes. This watches that list — on 2026-10-04: 2 consolidated versions (latest 02024R1689-20260727), 4 corrigenda, 1 amending act (2026/1744). A change means something new exists and must be read; it does not say what changed, and a consolidated version can lag the amending act by weeks, which is why amending acts are in the list too. The result is XML and its digest was stable across repeated fetches.

## eurlex-omnibus-versions
- kind: undated
- title: Cellar — consolidated versions, corrigenda and amending acts of Regulation (EU) 2026/1744 (Digital Omnibus on AI)
- url: https://publications.europa.eu/webapi/rdf/sparql?query=PREFIX+cdm%3A+%3Chttp%3A%2F%2Fpublications.europa.eu%2Fontology%2Fcdm%23%3E+PREFIX+xsd%3A+%3Chttp%3A%2F%2Fwww.w3.org%2F2001%2FXMLSchema%23%3E+SELECT+DISTINCT+%3Fcelex+WHERE+%7B+%7B+%3Fw+cdm%3Aresource_legal_id_celex+%3Fcelex+.+FILTER%28STRSTARTS%28STR%28%3Fcelex%29%2C+%2202026R1744%22%29+%7C%7C+STRSTARTS%28STR%28%3Fcelex%29%2C+%2232026R1744R%22%29%29+%7D+UNION+%7B+%3Fb+cdm%3Aresource_legal_id_celex+%2232026R1744%22%5E%5Exsd%3Astring+.+%3Fa+cdm%3Aresource_legal_amends_resource_legal+%3Fb+.+%3Fa+cdm%3Aresource_legal_id_celex+%3Fcelex+.+%7D+%7D+ORDER+BY+%3Fcelex
- watch: full
- binds: —
- why: Added 2026-10-04. EUR-Lex answers automated clients with a challenge page, so the text of EU acts could only be re-read by hand and every claim resting on them was carried as a permanent gap. The Publications Office's Cellar SPARQL endpoint, which holds the same documents, lists every consolidated version, every corrigendum and every act recorded as amending this one, and all three are how an EU text changes. This watches that list — on 2026-10-04: the act itself has a German-only corrigendum of 2026-09-29, CELEX 32026R1744R(01). A change means something new exists and must be read; it does not say what changed, and a consolidated version can lag the amending act by weeks, which is why amending acts are in the list too. The result is XML and its digest was stable across repeated fetches.

## eurlex-gdpr-versions
- kind: undated
- title: Cellar — consolidated versions, corrigenda and amending acts of Regulation (EU) 2016/679 (GDPR)
- url: https://publications.europa.eu/webapi/rdf/sparql?query=PREFIX+cdm%3A+%3Chttp%3A%2F%2Fpublications.europa.eu%2Fontology%2Fcdm%23%3E+PREFIX+xsd%3A+%3Chttp%3A%2F%2Fwww.w3.org%2F2001%2FXMLSchema%23%3E+SELECT+DISTINCT+%3Fcelex+WHERE+%7B+%7B+%3Fw+cdm%3Aresource_legal_id_celex+%3Fcelex+.+FILTER%28STRSTARTS%28STR%28%3Fcelex%29%2C+%2202016R0679%22%29+%7C%7C+STRSTARTS%28STR%28%3Fcelex%29%2C+%2232016R0679R%22%29%29+%7D+UNION+%7B+%3Fb+cdm%3Aresource_legal_id_celex+%2232016R0679%22%5E%5Exsd%3Astring+.+%3Fa+cdm%3Aresource_legal_amends_resource_legal+%3Fb+.+%3Fa+cdm%3Aresource_legal_id_celex+%3Fcelex+.+%7D+%7D+ORDER+BY+%3Fcelex
- watch: full
- binds: controllers and processors
- why: Added 2026-10-04. EUR-Lex answers automated clients with a challenge page, so the text of EU acts could only be re-read by hand and every claim resting on them was carried as a permanent gap. The Publications Office's Cellar SPARQL endpoint, which holds the same documents, lists every consolidated version, every corrigendum and every act recorded as amending this one, and all three are how an EU text changes. This watches that list — on 2026-10-04: 1 consolidated version (2016-05-04), 3 corrigenda, no amending act. A change means something new exists and must be read; it does not say what changed, and a consolidated version can lag the amending act by weeks, which is why amending acts are in the list too. The result is XML and its digest was stable across repeated fetches.

## eurlex-ctr-versions
- kind: undated
- title: Cellar — consolidated versions, corrigenda and amending acts of Regulation (EU) No 536/2014 (Clinical Trials Regulation)
- url: https://publications.europa.eu/webapi/rdf/sparql?query=PREFIX+cdm%3A+%3Chttp%3A%2F%2Fpublications.europa.eu%2Fontology%2Fcdm%23%3E+PREFIX+xsd%3A+%3Chttp%3A%2F%2Fwww.w3.org%2F2001%2FXMLSchema%23%3E+SELECT+DISTINCT+%3Fcelex+WHERE+%7B+%7B+%3Fw+cdm%3Aresource_legal_id_celex+%3Fcelex+.+FILTER%28STRSTARTS%28STR%28%3Fcelex%29%2C+%2202014R0536%22%29+%7C%7C+STRSTARTS%28STR%28%3Fcelex%29%2C+%2232014R0536R%22%29%29+%7D+UNION+%7B+%3Fb+cdm%3Aresource_legal_id_celex+%2232014R0536%22%5E%5Exsd%3Astring+.+%3Fa+cdm%3Aresource_legal_amends_resource_legal+%3Fb+.+%3Fa+cdm%3Aresource_legal_id_celex+%3Fcelex+.+%7D+%7D+ORDER+BY+%3Fcelex
- watch: full
- binds: sponsors and investigators
- why: Added 2026-10-04. EUR-Lex answers automated clients with a challenge page, so the text of EU acts could only be re-read by hand and every claim resting on them was carried as a permanent gap. The Publications Office's Cellar SPARQL endpoint, which holds the same documents, lists every consolidated version, every corrigendum and every act recorded as amending this one, and all three are how an EU text changes. This watches that list — on 2026-12-18: 3 consolidated versions (latest 02014R0536-20221205), 16 corrigenda (latest 32014R0536R(16), a Finnish-only corrigendum of 2026-12-02), and 3 amending acts: Regulation (EU) 2022/641, Delegated Regulation (EU) 2022/2239, and Regulation (EU) 2026/2648 of 2026-11-25, the pharmaceutical package regulation (OJ 2026-12-03; Cellar records entry into force 2026-12-23 and later dates 2027-06-24, 2028-12-24, 2029-06-24), whose Article 183 amends this Regulation in 11 points (environmental risk assessment for GMO investigational products, decentralised manufacturing, a six-month results summary for paediatric trials, language, labelling, delegated acts, Article 91), all applying from 2028-12-24, and leaves Articles 57, 58 and 81 unchanged (read 2026-12-18 from the Cellar text); the amendments are not yet in a consolidated version. A change means something new exists and must be read; it does not say what changed, and a consolidated version can lag the amending act by weeks, which is why amending acts are in the list too. The scanner's Accept header makes Cellar answer with an HTML table rather than XML; that body's digest was stable across repeated fetches.

## eurlex-cra-versions
- kind: undated
- title: Cellar — consolidated versions, corrigenda and amending acts of Regulation (EU) 2024/2847 (Cyber Resilience Act)
- url: https://publications.europa.eu/webapi/rdf/sparql?query=PREFIX+cdm%3A+%3Chttp%3A%2F%2Fpublications.europa.eu%2Fontology%2Fcdm%23%3E+PREFIX+xsd%3A+%3Chttp%3A%2F%2Fwww.w3.org%2F2001%2FXMLSchema%23%3E+SELECT+DISTINCT+%3Fcelex+WHERE+%7B+%7B+%3Fw+cdm%3Aresource_legal_id_celex+%3Fcelex+.+FILTER%28STRSTARTS%28STR%28%3Fcelex%29%2C+%2202024R2847%22%29+%7C%7C+STRSTARTS%28STR%28%3Fcelex%29%2C+%2232024R2847R%22%29%29+%7D+UNION+%7B+%3Fb+cdm%3Aresource_legal_id_celex+%2232024R2847%22%5E%5Exsd%3Astring+.+%3Fa+cdm%3Aresource_legal_amends_resource_legal+%3Fb+.+%3Fa+cdm%3Aresource_legal_id_celex+%3Fcelex+.+%7D+%7D+ORDER+BY+%3Fcelex
- watch: full
- binds: manufacturers, importers, distributors, open-source stewards
- why: Added 2026-10-04. EUR-Lex answers automated clients with a challenge page, so the text of EU acts could only be re-read by hand and every claim resting on them was carried as a permanent gap. The Publications Office's Cellar SPARQL endpoint, which holds the same documents, lists every consolidated version, every corrigendum and every act recorded as amending this one, and all three are how an EU text changes. This watches that list — on 2026-10-04: 1 consolidated version (2024-11-20), 7 corrigenda, 1 amending act (2025/327, the EHDS Regulation). On 2026-11-18: 8 corrigenda — the new one, R(08), was published in the Official Journal on 2026-10-09; consolidated version and amending act unchanged. A change means something new exists and must be read; it does not say what changed, and a consolidated version can lag the amending act by weeks, which is why amending acts are in the list too. The result is XML and its digest was stable across repeated fetches.

---

# Tier 6 — GCP self-assessment checklist sources (added 2026-10-20)

Third admission route, from 2026-10-20: an entry may be added because the Tier 6 GCP
self-assessment checklist rests on it. Tier 6 also rests on these entries already on the list:
`ich-e6-r3-annex-2-eu-applies`, `ich-e6-r3-annex-2`, `ema-computerised-systems-gcp`, the
`ema-tmf-guideline`, `fda-e6r3-annex-2`, `swissmedic-ich-e6r3`,
`ema-gcp-iwg`, `ecfr-part11-versions`, `fedlex-klinv-versions`, `eurlex-ctr-versions`.

## jp-gcp-ordinance-amendment-2027
- kind: dated
- due: 2027-05-20
- title: Japan GCP ordinance (平成九年厚生省令第二十八号) — amendment promulgated 2026-06-30 takes effect
- url: https://laws.e-gov.go.jp/api/2/law_revisions/409M50000100028
- watch: pattern:"law_revision_id":"[^"]+"
- binds: sponsors, investigators and medical institutions conducting clinical trials in Japan
- why: Tier 6. e-Gov lists revision 409M50000100028_20270520_508M60000100110 as UnEnforced, from the 薬機法 amendment's ministerial-ordinance package. Read what changes before the date; the checklist's Japanese items must not describe the old text after it.

## egov-jp-gcp-ordinance-versions
- kind: undated
- title: e-Gov — revision list of the Japan GCP ordinance (GCP省令)
- url: https://laws.e-gov.go.jp/api/2/law_revisions/409M50000100028
- watch: pattern:"law_revision_id":"[^"]+"
- binds: sponsors, investigators and medical institutions conducting clinical trials in Japan
- why: Tier 6. Compares only the revision ids, because the JSON also carries an `updated` timestamp that moves without any change to the text. A new id means a new amendment.

## pmda-ich-e6
- kind: undated
- title: PMDA — ICH-E6 GCP page (Japanese implementation status of E6(R3) and its annexes)
- url: https://www.pmda.go.jp/int-activities/int-harmony/ich/0028.html
- watch: text
- binds: sponsors running trials in Japan
- why: Tier 6. Where Japan's adoption of E6(R3) and Annex 2 shows up first; the ordinance itself changes later, if at all.

## ich-e6-r3-step4-guideline
- kind: undated
- title: ICH E6(R3) Step 4 final guideline (principles and Annex 1), 2025-01-06
- url: https://database.ich.org/sites/default/files/ICH_E6(R3)_Step4_FinalGuideline_2025_0106.pdf
- watch: full
- binds: sponsors and investigators in ICH regions
- why: Tier 6. The source text the checklist adapts (ICH copyright notice permits adaptation with acknowledgement and labelled changes). A PDF, so raw bytes; a change here means ICH reissued the file. The ich.org guideline index is a script-only page and cannot be watched.

## ecfr-part50-versions
- kind: undated
- title: eCFR version history for 21 CFR Part 50 (protection of human subjects)
- url: https://www.ecfr.gov/api/versioner/v1/versions/title-21.json?part=50
- watch: full
- binds: sponsors and investigators under FDA jurisdiction
- why: Tier 6. Informed-consent requirements; last amendment 2024-01-22. JSON, so raw bytes.

## ecfr-part56-versions
- kind: undated
- title: eCFR version history for 21 CFR Part 56 (institutional review boards)
- url: https://www.ecfr.gov/api/versioner/v1/versions/title-21.json?part=56
- watch: full
- binds: IRBs, sponsors and investigators under FDA jurisdiction
- why: Tier 6. IRB requirements. JSON, so raw bytes.

## ecfr-part312-versions
- kind: undated
- title: eCFR version history for 21 CFR Part 312 (investigational new drug application)
- url: https://www.ecfr.gov/api/versioner/v1/versions/title-21.json?part=312
- watch: full
- binds: sponsors and investigators of IND studies
- why: Tier 6. Sponsor and investigator obligations under an IND. JSON, so raw bytes.

## eurlex-ai-hs-decision-versions
- kind: undated
- title: Cellar — consolidated versions, corrigenda and amending acts of Implementing Decision (EU) 2026/2274 (harmonised standards under the AI Act)
- url: https://publications.europa.eu/webapi/rdf/sparql?query=PREFIX+cdm%3A+%3Chttp%3A%2F%2Fpublications.europa.eu%2Fontology%2Fcdm%23%3E+PREFIX+xsd%3A+%3Chttp%3A%2F%2Fwww.w3.org%2F2001%2FXMLSchema%23%3E+SELECT+DISTINCT+%3Fcelex+WHERE+%7B+%7B+%3Fw+cdm%3Aresource_legal_id_celex+%3Fcelex+.+FILTER%28STRSTARTS%28STR%28%3Fcelex%29%2C+%2202026D2274%22%29+%7C%7C+STRSTARTS%28STR%28%3Fcelex%29%2C+%2232026D2274R%22%29%29+%7D+UNION+%7B+%3Fb+cdm%3Aresource_legal_id_celex+%2232026D2274%22%5E%5Exsd%3Astring+.+%3Fa+cdm%3Aresource_legal_amends_resource_legal+%3Fb+.+%3Fa+cdm%3Aresource_legal_id_celex+%3Fcelex+.+%7D+%7D+ORDER+BY+%3Fcelex
- watch: full
- binds: providers of high-risk AI systems
- why: Added 2026-10-20, cited as `oj-2026-2274` on the EU AI Act page. The decision cites EN 18286:2026, the first harmonised standard under the AI Act; further standards would arrive as an amendment. Empty on 2026-10-20 (no corrigendum or amendment yet); the same query shape returns 10 rows for the CRA, so empty here means none, not a broken query. JSON, so raw bytes.

---

# Market countries — AI in drug development (added 2026-11-04)

**Third admission route, from 2026-11-04.** An entry may also be added because it fills a cell
of the coverage matrix below: the four market countries (Switzerland, the UK, Germany, the US)
against six categories of "AI in drug development". The EU layer that applies in Germany is in
the sections above; the German entries here are the national layer only. Coverage of a cell
means a source is watched, not that the cell's law has been read or summarised.

| Category | CH | UK | DE (national) | US |
|---|---|---|---|---|
| 1 General AI regulation | bj-ai-regulation, ch-bakom-ai-regulation | uk-ai-regulation-framework-response, uk-ai-growth-lab, uk-ai-healthcare-commission-response | de-ki-mig, de-prodhaftg-2026-applies | us-ai-executive-orders |
| 2 Clinical trials / GCP | fedlex-klinv/hfg/hfv-versions, fedlex-klinv-mep-versions, swissmedic-ich-e6r3 | uk-clinical-trials-regs-2004-amendments, uk-mhra-gcp-inspections, uk-mhra-ich-guidelines-implemented | de-amg, de-kpbv, de-bfarm-pei-clinical-trial-notices | ecfr-part50/56/312-versions, fda-e6r3-annex-2 |
| 3 AI in medicines development | ch-swissmedic-ai-guidelines, fedlex-hmg-versions, fedlex-vam-versions | uk-mhra-beyond-admet-ai-call | — (no BfArM/PEI guidance found 2026-11-04) | fda-ai-drug-decision-guidance, fda-cder-ai-drug-development |
| 4 AI software as a medical device | fedlex-mepv-versions, fedlex-ivdv-versions, ch-swissmedic-mdsw-sheet | uk-medical-devices-regs-2002-amendments, uk-medical-devices-draft-sis, uk-mhra-software-ai-medical-device | de-mpdg, de-digav | fda-ai-device-lifecycle-guidance, fda-ai-pccp-guidance, fda-cds-guidance, ecfr-part820-versions |
| 5 Health / genetic data | fedlex-dsg/dsv/gumg-versions, edoeb-* | uk-gdpr-amendments, uk-dpa-2018-amendments, uk-ico-adm-consultations | de-bdsg-27-research, de-gendg, de-gendv, de-gdng, de-gedig-bill, de-dsk-guidance-ai-research | ecfr-part164-versions, ecfr-part202-versions, doj-data-security-program |
| 6 Electronic records / data integrity | fedlex-zertes/isg-versions (no Swissmedic computerised-systems text exists) | uk-mhra-gxp-data-integrity, uk-mhra-gcp-inspections | de-sgb5-393-cloud, bsi-c5-2026-applies | ecfr-part11-versions, fda-part11-scope-guidance, fda-csa-guidance |

**Read by hand — cannot be watched from here** (checked 2026-11-04): every ico.org.uk path
(HTTP 403 to automated clients); every coe.int route for the Council of Europe AI Convention
(CETS 225; Cloudflare 403); rechtsinformationen.bund.de (production host does not resolve, the
test API has no version history yet).

**How these entries watch.** gov.uk pages through the Content API, narrowed to the page's
newest change note (`change_history[0]`), `withdrawn_notice` and `closing_date` — not
`public_updated_at`, which also matches every linked item. legislation.gov.uk through the
"changes affecting" Atom feeds, narrowed to `openSearch:totalResults` (the feed's `<updated>`
is the generation time and moves on every fetch). gesetze-im-internet.de through the
Vollzitat line (`jnzitat`), which names the latest incorporated amending act. FDA pages
through the "Content current as of" date. eCFR parts 820 and 164 on substantive rows only.
A narrowed pattern that stops matching after a site redesign reports `pattern matched
nothing` — a visible failure, never a silent pass.

# Market countries — United Kingdom

## uk-ai-regulation-framework-response
- kind: undated
- title: UK AI regulation — "A pro-innovation approach", government consultation response (DSIT, Feb 2024)
- url: https://www.gov.uk/api/content/government/consultations/ai-regulation-a-pro-innovation-approach-policy-proposals
- watch: pattern:"change_history":\[\{"note":"(?:[^"\\]|\\.)*","public_timestamp":"[^"]+"|"withdrawn_notice":\{[^}]*\}
- binds: UK government and existing sector regulators (there is no cross-sector UK AI statute)
- why: The UK has no AI Act and this response is still the published cross-sector position (five principles applied by existing regulators); a move means DSIT added a change note to it or withdrew it, the first sign that the published position itself changed.

## uk-ai-growth-lab
- kind: undated
- title: AI Growth Lab — DSIT call for evidence on a cross-economy AI sandbox
- url: https://www.gov.uk/api/content/government/calls-for-evidence/ai-growth-lab
- watch: pattern:"change_history":\[\{"note":"(?:[^"\\]|\\.)*","public_timestamp":"[^"]+"|"closing_date":"[^"]+"|"withdrawn_notice":\{[^}]*\}
- binds: DSIT; sector regulators that would operate sandboxes
- why: The government says the statutory AI Growth Lab will be created through the Regulating for Growth Bill announced in the May 2026 King’s Speech, and its October 2026 response on AI in healthcare says the MHRA will support sandbox provisions in that Bill; this page moves when DSIT publishes its response to the call or changes the call.

## uk-ai-healthcare-commission-response
- kind: undated
- title: Government response to the National Commission's recommendations on the regulation of AI in healthcare (6 Oct 2026)
- url: https://www.gov.uk/api/content/government/publications/government-response-to-the-national-commissions-recommendations-on-the-regulation-of-ai-in-healthcare
- watch: pattern:"change_history":\[\{"note":"(?:[^"\\]|\\.)*","public_timestamp":"[^"]+"|"withdrawn_notice":\{[^}]*\}
- binds: DHSC and MHRA
- why: Accepts all 44 recommendations and states MHRA targets — draft guidance on predetermined change control plans for AI-enabled devices by December 2026, a software and AI classification consultation and an implementation roadmap by Spring 2027; a move means the response was revised or a progress update was attached.

## uk-clinical-trials-regs-2004-amendments
- kind: undated
- title: Medicines for Human Use (Clinical Trials) Regulations 2004 (SI 2004/1031) — amendments recorded on legislation.gov.uk
- url: https://www.legislation.gov.uk/changes/affected/uksi/2004/1031/data.feed
- watch: pattern:<openSearch:totalResults>\d+</openSearch:totalResults>
- binds: sponsors, investigators and service providers in UK clinical trials of medicines
- why: The regulations as amended by SI 2025/538 have applied since 2026-04-28; the watched number is the count of effects (amendments and commencements) recorded against SI 2004/1031, so a move means legislation.gov.uk recorded a further amendment (read which at legislation.gov.uk/changes/affected/uksi/2004/1031).

## uk-mhra-gcp-inspections
- kind: undated
- title: MHRA — Clinical trials for medicines: good clinical practice inspections
- url: https://www.gov.uk/api/content/guidance/clinical-trials-for-medicines-good-clinical-practice-inspections
- watch: pattern:"change_history":\[\{"note":"(?:[^"\\]|\\.)*","public_timestamp":"[^"]+"|"withdrawn_notice":\{[^}]*\}
- binds: sponsors, CROs, laboratories analysing trial samples, and providers of trial computerised systems
- why: The MHRA page on GCP inspections, whose list of organisations covered names laboratories analysing trial samples and developers of trial-specific computerised systems, and which since 2026-09-22 carries a separate computerised-systems inspection dossier; a move means MHRA published a change note (new position statements, dossier templates or inspection guidance), about 2–4 a year.

## uk-mhra-ich-guidelines-implemented
- kind: undated
- title: MHRA — directory of ICH guidelines implemented in the UK
- url: https://www.gov.uk/api/content/guidance/international-council-for-harmonisation-of-technical-requirements-for-pharmaceuticals-for-human-use-guidelines
- watch: pattern:"change_history":\[\{"note":"(?:[^"\\]|\\.)*","public_timestamp":"[^"]+"|"withdrawn_notice":\{[^}]*\}
- binds: applicants and clinical trial sponsors in the UK
- why: The MHRA's own list of ICH guidelines it has implemented (E6(R3) added 2026-04-28; no separate UK date for E6(R3) Annex 2 was found). Change note of 2026-11-05: the E6(R3) link now points to ICH's consolidated text, "E6 (R3) Step 4 document consolidated with E6 (R3) Annex 2 Step 4 document" (adopted 16 June 2026); there is still no separate line or UK date for Annex 2. A move means a guideline was added or replaced here, which is where a UK implementation of Annex 2 or another new ICH guideline would first show.

## uk-mhra-beyond-admet-ai-call
- kind: dated
- due: 2026-12-22
- title: MHRA / Regulatory Innovation Office — "Beyond ADMET: AI for medicines safety" call for evidence closes (17:00 GMT)
- url: https://www.gov.uk/api/content/government/calls-for-evidence/beyond-admet-ai-for-medicines-safety-survey
- watch: pattern:"change_history":\[\{"note":"(?:[^"\\]|\\.)*","public_timestamp":"[^"]+"|"closing_date":"[^"]+"|"withdrawn_notice":\{[^}]*\}
- binds: respondents (organisations across the medicines development pathway)
- why: The only MHRA instrument found that addresses AI in medicines development rather than in devices — it asks about model development, validation, data access and regulatory considerations, and its findings will inform the Beyond ADMET regulatory sandbox; the page moves if MHRA extends the deadline or publishes the outcome.

## uk-medical-devices-regs-2002-amendments
- kind: undated
- title: UK Medical Devices Regulations 2002 (SI 2002/618) — amendments recorded on legislation.gov.uk
- url: https://www.legislation.gov.uk/changes/affected/uksi/2002/618/data.feed
- watch: pattern:<openSearch:totalResults>\d+</openSearch:totalResults>
- binds: manufacturers of medical devices, including software and AI devices, placed on the GB market
- why: The GB medical device regulations themselves; the watched number is the count of effects (amendments and commencements) recorded against SI 2002/618, so a move means a new amending instrument was recorded (annual fee instruments included), and which one it was decides whether it matters.

## uk-medical-devices-draft-sis
- kind: undated
- title: Draft UK statutory instruments with "medical devices" in the title (legislation.gov.uk)
- url: https://www.legislation.gov.uk/ukdsi/data.feed?title=medical%20devices
- watch: pattern:<openSearch:totalResults>\d+</openSearch:totalResults>
- binds: DHSC / MHRA (laying the draft); device manufacturers
- why: The draft Medical Devices (Amendment and Transitional Provisions etc.) Regulations 2026 (ISBN 978-0-348-29035-6) was published on legislation.gov.uk on 2026-12-14, most likely the instrument the MHRA notified to the WTO in May 2026; it adds a predetermined change control plan option for software (new reg 19F, 44ZBB) whose approved-body approval applies only to Class I devices needing an approved body and Classes IIa–III, and comes into force six months after it is made (Part 10, the international reliance pathway, after 18 months); this feed now moves only for a further draft, not for the making of this one.

## uk-mhra-software-ai-medical-device
- kind: undated
- title: MHRA — Medical devices: software and artificial intelligence (AI) guidance
- url: https://www.gov.uk/api/content/government/publications/software-and-artificial-intelligence-ai-as-a-medical-device
- watch: pattern:"change_history":\[\{"note":"(?:[^"\\]|\\.)*","public_timestamp":"[^"]+"|"withdrawn_notice":\{[^}]*\}
- binds: manufacturers of software and AI medical devices in the UK
- why: The MHRA guidance page for software and AI as a medical device, last given a change note on 2025-02-03; a move means MHRA re-issued or withdrew it, which matters because the MHRA has committed to new guidance on AI-enabled devices.

## uk-gdpr-amendments
- kind: undated
- title: UK GDPR (Regulation (EU) 2016/679 as it applies in the UK) — amendments recorded on legislation.gov.uk
- url: https://www.legislation.gov.uk/changes/affected/eur/2016/679/data.feed
- watch: pattern:<openSearch:totalResults>\d+</openSearch:totalResults>
- binds: controllers and processors of personal data in the UK, including health and genetic data
- why: The UK text that defines genetic and health data and lists them among the special categories; the watched number is the count of effects (amendments and commencements) recorded against it (the last batches came from the Data (Use and Access) Act 2025 and SI 2026/386), so a move means a further amendment was recorded.

## uk-dpa-2018-amendments
- kind: undated
- title: Data Protection Act 2018 — amendments recorded on legislation.gov.uk
- url: https://www.legislation.gov.uk/changes/affected/ukpga/2018/12/data.feed
- watch: pattern:<openSearch:totalResults>\d+</openSearch:totalResults>
- binds: controllers and processors in the UK; the Information Commission
- why: Holds the UK research conditions for processing health data (Schedule 1) and the power under which SI 2026/425 requires a statutory code of practice on AI and automated decision-making; it is amended about four times a year, often by unrelated Acts, so a move has to be read against the changes list before it means anything.

## uk-ico-adm-consultations
- kind: undated
- title: Information Commission (ICO) consultations matching "automated decision" — ICO Citizen Space search
- url: https://citizen-space.ico.org.uk/consultation_finder/?advanced=1&tx=automated+decision
- watch: pattern:\b\d+ results?\b
- binds: Information Commission (formerly the Information Commissioner)
- why: ico.org.uk refuses automated clients (HTTP 403), so this ICO consultation platform is the reachable signal; the result count moves when a new ICO consultation mentioning automated decision-making appears, and the statutory AI and ADM code of practice required by SI 2026/425 must be consulted on before it is prepared.

## uk-mhra-gxp-data-integrity
- kind: undated
- title: MHRA — Guidance on GxP data integrity (March 2018)
- url: https://www.gov.uk/api/content/government/publications/guidance-on-gxp-data-integrity
- watch: pattern:"change_history":\[\{"note":"(?:[^"\\]|\\.)*","public_timestamp":"[^"]+"|"withdrawn_notice":\{[^}]*\}
- binds: organisations working under GxP in the UK (GMP, GCP, GLP, GDP, pharmacovigilance)
- why: The MHRA's cross-GxP guidance on data integrity, including audit trails and computerised systems, last changed on 2021-09-27; a move means MHRA revised or withdrew it.

# Market countries — Germany, national layer

## de-ki-mig
- kind: undated
- title: KI-MIG — German act implementing the EU AI Act (market surveillance, Bundesnetzagentur), Vollzitat line
- url: https://www.gesetze-im-internet.de/ki-mig/BJNR0DF0B0026.html
- watch: pattern:jnzitat.*?/div
- binds: operators of AI systems in Germany; the Bundesnetzagentur and the other market surveillance authorities it names
- why: The national AI Act implementing law (BGBl. 2026 I Nr. 223, in force 2026-07-29) makes the Bundesnetzagentur the default market surveillance authority and, in § 2(2), leaves AI in Annex I Section A products such as medical devices with the authorities already supervising those products; the watched Vollzitat line moves only when an amending act is incorporated.

## de-prodhaftg-2026-applies
- kind: undated
- title: Produkthaftungsgesetz 2026 (transposing Directive (EU) 2024/2853) — software is a product
- url: https://www.gesetze-im-internet.de/prodhaftg_2026/BJNR1410B0026.html
- watch: text
- binds: manufacturers of products placed on the market in Germany, including manufacturers of software
- why: In force since 2026-12-09 (BGBl. 2026 I Nr. 321, Art. 17(1)); the 1989 act expired the same day (Art. 2). § 2(1) No. 3 makes software a product, except free and open-source software developed or supplied outside a commercial activity. § 23 keeps the 1989 act for products placed on the market or put into service up to 2026-12-08, so the new act binds software placed on the German market from 2026-12-09. Converted from a dated trigger (due 2026-12-09) on 2026-12-18 by operator ruling, after the entry into force was confirmed against the BGBl text and the consolidated text; the id is kept so the history stays joined. Watched through the consolidated text, which moves only if the act is amended.

## de-amg
- kind: undated
- title: Arzneimittelgesetz (AMG) — Vollzitat line; carries the national clinical-trial layer and the Medizinforschungsgesetz changes
- url: https://www.gesetze-im-internet.de/amg_1976/BJNR024480976.html
- watch: pattern:jnzitat.*?/div
- binds: sponsors, investigators and marketing-authorisation holders; ethics committees; BfArM and PEI
- why: The German layer on top of the EU Clinical Trials Regulation (§§ 40–42e, including the BfArM's Spezialisierte Ethik-Kommission in § 41c and standard contract clauses in § 42d) is in the AMG; the Vollzitat line moves once per amending act, at least four times in 2026 and most recently through Art. 5 of BGBl. 2026 I Nr. 383 (Gesetz zur Reform der Notfallversorgung of 2026-12-14; inserts § 43 (4) only, in force 2026-12-18, §§ 40–42e untouched), so each alarm means checking which paragraphs the new act touches.

## de-kpbv
- kind: undated
- title: KPBV — ordinance on how BfArM/PEI and ethics committees jointly assess clinical trial applications, Vollzitat line
- url: https://www.gesetze-im-internet.de/kpbv/BJNR233300017.html
- watch: pattern:jnzitat.*?/div
- binds: ethics committees, BfArM and PEI; sponsors as applicants
- why: The procedural ordinance for German ethics committees under the EU Clinical Trials Regulation, last amended 2025-09-16 (BGBl. 2025 I Nr. 215); the Vollzitat line moves only when the ordinance itself is amended.

## de-bfarm-pei-clinical-trial-notices
- kind: undated
- title: BfArM — list of Bekanntmachungen on clinical trials (joint BfArM/PEI notices)
- url: https://www.bfarm.de/DE/Aktuelles/Bekanntmachungen-des-BfArM/Arzneimittel/Bekanntmachungen-Klinische-Pruefung.html
- watch: pattern:SharedDocs/Bekanntmachungen/DE/Arzneimittel/klinPr/[^"?]+
- binds: sponsors of clinical trials and of non-interventional studies in Germany
- why: No BfArM or PEI guidance on AI in medicines development was found on 2026-11-04, and this four-item list (newest 2022-12-15, on non-interventional studies) is where the two authorities publish joint national notices on trials and observational studies, so a moved digest means a notice was added, withdrawn or renamed.

## de-mpdg
- kind: undated
- title: Medizinprodukterecht-Durchführungsgesetz (MPDG) — Vollzitat line
- url: https://www.gesetze-im-internet.de/mpdg/BJNR096010020.html
- watch: pattern:jnzitat.*?/div
- binds: manufacturers and sponsors of medical devices and IVDs, including device software; competent authorities
- why: The German implementing law for the MDR and IVDR, including the national rules for clinical investigations and performance studies that device software passes through; its Vollzitat has not moved since the 2024 Medizinforschungsgesetz (BGBl. 2024 I Nr. 324), so a move means a new amending act.

## de-bdsg-27-research
- kind: undated
- title: BDSG § 27 — processing for scientific research purposes (single-section page)
- url: https://www.gesetze-im-internet.de/bdsg_2018/__27.html
- watch: text
- binds: controllers in Germany processing special-category data, including health and genetic data, for research
- why: The German research provision made under GDPR Art. 9(2)(j) and Art. 89; watching this one section rather than the whole BDSG, which two 2026 acts on other subjects (consumer credit, federal-interior bureaucracy reduction) amended, means the alarm fires only when this section's text changes.

## de-gendg
- kind: undated
- title: Gendiagnostikgesetz (GenDG) — Vollzitat line
- url: https://www.gesetze-im-internet.de/gendg/BJNR252900009.html
- watch: pattern:jnzitat.*?/div
- binds: physicians, laboratories and other bodies performing genetic examinations and analyses on humans in Germany
- why: The national law on genetic examinations, consent and the handling of genetic results and samples, whose § 2(2) No. 1 states it does not apply to research purposes; the pending GeDIG bill would amend its §§ 9 and 11 for EHDS secondary use, and the latest move (Art. 12(14) of BGBl. 2026 I Nr. 318, a federal police law) shows that unrelated acts also touch it.

## de-gendv
- kind: undated
- title: Genomdatenverordnung (GenDV) — data rules for the § 64e SGB V genome-sequencing model project, Vollzitat line
- url: https://www.gesetze-im-internet.de/gendv/BJNR0E60A0024.html
- watch: pattern:jnzitat.*?/div
- binds: providers in the § 64e SGB V model project, genome data centres, clinical data nodes, and the BfArM as platform operator
- why: The one German text found that lists which sequencing and analysis metadata (reference genome, enrichment kit, analysis method) travel with clinical genomes into the national genome data platform at the BfArM; unamended since 2024-07-08, so a move means an amending act.

## de-gedig-bill
- kind: undated
- title: GeDIG — Gesetz für Daten und digitale Innovation im Gesundheitswesen (bill, not yet law) — BMG procedure status box
- url: https://www.bundesgesundheitsministerium.de/service/gesetze-und-verordnungen/detail/gedig
- watch: pattern:(?m)c-banner-category__content.*?/div
- binds: if enacted, health data holders, data users and researchers in Germany
- why: The government bill (cabinet 2026-07-15, Bundestag first reading 2026-10-08) would re-enact the GDNG, name the development, training, validation and testing of AI models and systems among the data-use purposes in § 303e SGB V and in the new GDNG, and amend the AMG, GenDG, DiGAV, § 64e and § 393 SGB V; the watched box is the BMG's procedure status, which moves at each parliamentary step.

## de-dsk-guidance-ai-research
- kind: undated
- title: DSK (conference of German data protection authorities) — Orientierungshilfen list, AI / research / health items only
- url: https://www.datenschutzkonferenz-online.de/orientierungshilfen.html
- watch: pattern:li id="[^"]*(?:kisystem|kuenstlich|-ki-|gdng|forschung|wissenschaft|medizin|gesundheit|genet|krankenhaus|cloud)[^"]*"
- binds: controllers and processors supervised by the German federal and state data protection authorities
- why: The joint guidance of the German supervisory authorities, including AI guidance (2024-05-06 general, 2025-06 technical and organisational measures, 2025-10 RAG systems), research-transfer guidance (2025-09), GDNG cooperation guidance (2025-12) and hospital information systems guidance (OH KIS version 3, 2026-11-26, three parts: legal framework, technical requirements, glossary; Part 1 covers staff access rights and contains no research provisions); the pattern compares only list items whose slug names AI, research, medicine, health, genetics, hospitals or cloud, so unrelated additions such as the 2026-09 fitness-studio guidance stay silent.

## de-sgb5-393-cloud
- kind: undated
- title: SGB V § 393 — cloud processing of health and social data (C5 attestation), single-section page
- url: https://www.gesetze-im-internet.de/sgb_5/__393.html
- watch: text
- binds: providers in statutory health insurance (Leistungserbringer), health and care insurers, and their processors
- why: The German statute that names a current BSI C5 attestation (Type 2 from 2025-07-01) among the conditions for these bodies to process health data in the cloud, which is where the BSI C5 entry meets German health care; the pending GeDIG bill would replace its paragraph 1 to address maintenance access under encryption, and this single-section page moves only when the section changes.

## de-digav
- kind: undated
- title: Digitale Gesundheitsanwendungen-Verordnung (DiGAV) — Vollzitat line
- url: https://www.gesetze-im-internet.de/digav/BJNR076800020.html
- watch: pattern:jnzitat.*?/div
- binds: manufacturers applying to list a digital health application (DiGA) with the BfArM
- why: The ordinance on the BfArM's DiGA listing procedure, including its data protection and security requirements, last amended by Art. 9b of the Gesetz zur Reform der Notfallversorgung of 2026-12-14 (BGBl. 2026 I Nr. 383, in force 2026-12-18), which only adds item 5a (share of users stopping within 28 days) to the Anlage 4 reporting dataset under § 23c (5); the Vollzitat line moves only when the ordinance is amended.

## de-gdng
- kind: undated
- title: Gesundheitsdatennutzungsgesetz (GDNG) — Vollzitat line
- url: https://www.gesetze-im-internet.de/gdng/BJNR0660B0024.html
- watch: pattern:jnzitat.*?/div
- binds: health data holders and users in Germany; the data access and coordination body at the BfArM
- why: The current German health-data-use law, unamended since 2024-03-22; the pending GeDIG bill would repeal and re-enact it, so a move or an unreachable page here is most likely that bill arriving.

# Market countries — Switzerland and the United States, gap fill

## fedlex-hmg-versions
- kind: undated
- title: fedlex — version list of the Therapeutic Products Act (Heilmittelgesetz), SR 812.21 (HMG / TPA)
- url: https://fedlex.data.admin.ch/sparqlendpoint?query=PREFIX+jolux%3A+%3Chttp%3A%2F%2Fdata.legilux.public.lu%2Fresource%2Fontology%2Fjolux%23%3E+SELECT+%3Fcons+%3Fdate+WHERE+%7B+%3Fcons+jolux%3AisMemberOf+%3Chttps%3A%2F%2Ffedlex.data.admin.ch%2Feli%2Fcc%2F2001%2F422%3E+%3B+jolux%3AdateApplicability+%3Fdate+.+%7D+ORDER+BY+DESC%28%3Fdate%29
- watch: full
- binds: manufacturers, marketing authorisation holders and sponsors of medicinal products and medical devices in Switzerland
- why: The parent act of both Swiss medicinal-product and medical-device law, so any Swiss rule on AI in medicines or on device software arrives through it or its ordinances; 23 versions on 2026-11-04, the latest already published and applicable from 2027-01-01 (Swissmedic governance, Art. 72a and 81a).

## fedlex-vam-versions
- kind: undated
- title: fedlex — version list of the Medicinal Products Ordinance (Arzneimittelverordnung), SR 812.212.21 (VAM)
- url: https://fedlex.data.admin.ch/sparqlendpoint?query=PREFIX+jolux%3A+%3Chttp%3A%2F%2Fdata.legilux.public.lu%2Fresource%2Fontology%2Fjolux%23%3E+SELECT+%3Fcons+%3Fdate+WHERE+%7B+%3Fcons+jolux%3AisMemberOf+%3Chttps%3A%2F%2Ffedlex.data.admin.ch%2Feli%2Fcc%2F2018%2F588%3E+%3B+jolux%3AdateApplicability+%3Fdate+.+%7D+ORDER+BY+DESC%28%3Fdate%29
- watch: full
- binds: marketing authorisation applicants and holders in Switzerland
- why: Sets what a Swiss marketing authorisation dossier contains, which is where pipeline-derived or AI-generated evidence put before Swissmedic is governed; 16 versions on 2026-11-04, latest applicable from 2026-01-01.

## fedlex-mepv-versions
- kind: undated
- title: fedlex — version list of the Medical Devices Ordinance (Medizinprodukteverordnung), SR 812.213 (MepV / MedDO)
- url: https://fedlex.data.admin.ch/sparqlendpoint?query=PREFIX+jolux%3A+%3Chttp%3A%2F%2Fdata.legilux.public.lu%2Fresource%2Fontology%2Fjolux%23%3E+SELECT+%3Fcons+%3Fdate+WHERE+%7B+%3Fcons+jolux%3AisMemberOf+%3Chttps%3A%2F%2Ffedlex.data.admin.ch%2Feli%2Fcc%2F2020%2F552%3E+%3B+jolux%3AdateApplicability+%3Fdate+.+%7D+ORDER+BY+DESC%28%3Fdate%29
- watch: full
- binds: manufacturers and distributors of medical devices, including medical device software, in Switzerland
- why: The Swiss rule that decides when software with a medical purpose, an AI-enabled analysis pipeline included, is a medical device; 6 versions on 2026-12-18, latest applicable from 2027-01-20 (Annex 3 no. 1 of the Machinery Ordinance of 2026-12-04, AS 2026 774: machinery cross-references in Art. 8 (3) and Annex 3 only); the one before, applicable from 2026-07-01, introduced product registration in swissdamed (AS 2024 742).

## fedlex-ivdv-versions
- kind: undated
- title: fedlex — version list of the In Vitro Diagnostic Medical Devices Ordinance (Verordnung über In-vitro-Diagnostika), SR 812.219 (IvDV / IvDO)
- url: https://fedlex.data.admin.ch/sparqlendpoint?query=PREFIX+jolux%3A+%3Chttp%3A%2F%2Fdata.legilux.public.lu%2Fresource%2Fontology%2Fjolux%23%3E+SELECT+%3Fcons+%3Fdate+WHERE+%7B+%3Fcons+jolux%3AisMemberOf+%3Chttps%3A%2F%2Ffedlex.data.admin.ch%2Feli%2Fcc%2F2022%2F291%3E+%3B+jolux%3AdateApplicability+%3Fdate+.+%7D+ORDER+BY+DESC%28%3Fdate%29
- watch: full
- binds: manufacturers of in vitro diagnostics, including companion diagnostics and genetic tests, in Switzerland
- why: A genomic pipeline inside a companion diagnostic or genetic test falls under this ordinance rather than MepV; 6 versions on 2026-12-18, latest applicable from 2027-01-20 (Annex 3 no. 2 of the Machinery Ordinance of 2026-12-04, AS 2026 774: machinery cross-references in Art. 8 and Annex 2 only); the one before, applicable from 2026-07-01, introduced product registration in swissdamed (AS 2024 742).

## fedlex-klinv-mep-versions
- kind: undated
- title: fedlex — version list of the Ordinance on Clinical Trials with Medical Devices (KlinV-Mep), eli/cc/2020/553
- url: https://fedlex.data.admin.ch/sparqlendpoint?query=PREFIX+jolux%3A+%3Chttp%3A%2F%2Fdata.legilux.public.lu%2Fresource%2Fontology%2Fjolux%23%3E+SELECT+%3Fcons+%3Fdate+WHERE+%7B+%3Fcons+jolux%3AisMemberOf+%3Chttps%3A%2F%2Ffedlex.data.admin.ch%2Feli%2Fcc%2F2020%2F553%3E+%3B+jolux%3AdateApplicability+%3Fdate+.+%7D+ORDER+BY+DESC%28%3Fdate%29
- watch: full
- binds: sponsors and investigators of clinical investigations with medical devices and IVDs in Switzerland
- why: The device-side counterpart of KlinV, governing clinical investigations of device software including AI; 7 versions on 2026-11-04, latest 2025-05-20.

## ch-swissmedic-ai-guidelines
- kind: undated
- title: Swissmedic — framework conditions for the use of AI in medicinal product development and the regulatory process
- url: https://www.swissmedic.ch/en/market-access/medicinal-product-authorisation/KI-richtlinien.html
- watch: pattern:(?m)Guidelines for the assessment of AI-generated elements.*?</table>
- binds: applicants submitting AI-generated elements to Swissmedic
- why: Swissmedic's only AI page carries no Swiss AI guidance of its own on 2026-11-04 but lists the international texts it takes into account when assessing AI-generated elements (EMA reflection paper, FDA-2024-D-4689, IMDRF GMLP, WHO, CIOMS, ICH M15), so a new row there is the Swiss signal.

## ch-swissmedic-mdsw-sheet
- kind: undated
- title: Swissmedic information sheet BW630_30_007 — Medical Device Software (v3.0; the sheet says valid from 2024-04-10, the Swissmedic listing shows 21.04.2026)
- url: https://www.swissmedic.ch/dam/jcr:ab0d9a51-294e-4711-bb6c-32bd3437754b/bw630-30-007d-mb-medizinprodukte-software_en.3505f9e1961c3652e327cfc5a1a783c8.pdf
- watch: full
- binds: manufacturers of medical device software in Switzerland
- why: Swissmedic's own qualification test for software (a medical purpose for an individual, processing beyond storage, archiving, simple search, communication or lossless compression), which also covers software offered as an online service (MedDO Art. 7(4), IvDO Art. 7(5)) and on 2026-11-04 does not mention AI or machine learning.

## ch-bakom-ai-regulation
- kind: undated
- title: OFCOM (BAKOM) — Swiss approach to AI regulation and implementation of the Council of Europe AI Convention
- url: https://www.bakom.admin.ch/de/kuenstliche-intelligenz
- watch: pattern:>[^<>]*(?:Vernehmlassung|ratifi)[^<>]*</p>
- binds: —
- why: The first federal page to carry the Federal Council decision of 2026-10-28 that moved the consultation on a federal AI act to spring 2027, while the page behind `bj-ai-regulation` still says end of 2026; only its paragraphs on ratification and the consultation are compared.

## ecfr-part820-versions
- kind: undated
- title: eCFR version history for 21 CFR Part 820 (Quality Management System Regulation)
- url: https://www.ecfr.gov/api/versioner/v1/versions/title-21.json?part=820
- watch: pattern:"amendment_date":"[^"]+","issue_date":"[^"]+","identifier":"[^"]+","name":"[^"]*","part":"[^"]+","substantive":true
- binds: device manufacturers under FDA, including makers of AI-enabled device software
- why: The device quality system rule (QMSR, incorporating ISO 13485, amended 2026-02-02 and 2026-02-04), compared on substantive rows only because eCFR adds editorial rows that change no text (one issued 2026-10-30).

## ecfr-part164-versions
- kind: undated
- title: eCFR version history for 45 CFR Part 164 (HIPAA Security, Breach Notification and Privacy Rules)
- url: https://www.ecfr.gov/api/versioner/v1/versions/title-45.json?part=164
- watch: pattern:"amendment_date":"[^"]+","issue_date":"[^"]+","identifier":"[^"]+","name":"[^"]*","part":"[^"]+","substantive":true
- binds: HIPAA covered entities and business associates
- why: Holds the research-use (§164.512(i)), de-identification (§164.514) and Security Rule provisions. Last amended by the Privacy Rule final rule of 2026-11-19 (FR 2026-23429, 91 FR 74848; effective 2027-01-19, compliance 2027-07-19), which changes §§164.501, .502, .506, .512(d)(3), (k) and (m), .514(h)(2)(v), .520, .524 and .532 and adds §164.525, leaving §164.512(i) and the de-identification standard unchanged. The Security Rule proposal of 2025-01-06 (FR 2024-30983) is still not final on 2026-12-18; substantive rows only, because an editorial row was issued 2026-10-28 without any amendment.

## fda-ai-device-lifecycle-guidance
- kind: undated
- title: FDA draft guidance FDA-2024-D-4488 — AI-enabled device software functions: lifecycle management and marketing submission recommendations
- url: https://www.fda.gov/regulatory-information/search-fda-guidance-documents/artificial-intelligence-enabled-device-software-functions-lifecycle-management-and-marketing
- watch: pattern:Content current as of:</h2>\s*<p[^>]*><time datetime="[^"]+"
- binds: sponsors of marketing submissions for AI-enabled devices
- why: Still draft on 2026-11-04 (content current 2025-01-07) and on the CDRH FY2027 A-list for finalisation under a new title, so the final text may appear at a new address and this page's date is the first signal.

## fda-ai-pccp-guidance
- kind: undated
- title: FDA final guidance FDA-2022-D-2628 — predetermined change control plans for AI-enabled device software functions
- url: https://www.fda.gov/regulatory-information/search-fda-guidance-documents/marketing-submission-recommendations-predetermined-change-control-plan-artificial-intelligence
- watch: pattern:Content current as of:</h2>\s*<p[^>]*><time datetime="[^"]+"
- binds: manufacturers of AI-enabled devices that will be modified after authorisation
- why: The final FDA text on how a planned AI model change is to be described, validated and implemented, the closest FDA analogue to a pre-declared, re-runnable validation record; content current 2025-08-18.

## fda-cds-guidance
- kind: undated
- title: FDA final guidance FDA-2017-D-6569 — Clinical Decision Support Software (January 2026)
- url: https://www.fda.gov/regulatory-information/search-fda-guidance-documents/clinical-decision-support-software
- watch: pattern:Content current as of:</h2>\s*<p[^>]*><time datetime="[^"]+"
- binds: developers of clinical decision support software, including AI-based tools
- why: Draws the line between clinical decision support software that FDA does not regulate as a device and software that it does, which is where an AI analysis tool used on patient data first meets device law.

## fda-cder-ai-drug-development
- kind: undated
- title: FDA CDER — Artificial Intelligence for Drug Development (index page)
- url: https://www.fda.gov/about-fda/center-drug-evaluation-and-research-cder/artificial-intelligence-drug-development
- watch: pattern:Content current as of:</h2>\s*<p[^>]*><time datetime="[^"]+"
- binds: sponsors using AI in drug development
- why: CDER's index of its AI documents (EMA-FDA guiding principles, draft FDA-2024-D-4689, discussion paper, engagement routes), where a new CDER AI text is most likely to be linked first; content current 2026-05-01.

## us-ai-executive-orders
- kind: undated
- title: Federal Register — executive orders since 2025-01-20 with AI (or "Super Intelligence") in the title
- url: https://www.federalregister.gov/api/v1/documents.json?conditions%5Btype%5D%5B%5D=PRESDOCU&conditions%5Bpresidential_document_type%5D%5B%5D=executive_order&conditions%5Bterm%5D=%22artificial+intelligence%22+%7C+%22super+intelligence%22&conditions%5Bsigning_date%5D%5Bgte%5D=2025-01-20&fields%5B%5D=executive_order_number&fields%5B%5D=title&order=newest&per_page=1000
- watch: pattern:"executive_order_number":"\d+","title":"[^"]*(?:Artificial Intelligence|Super Intelligence|\bAI\b|\bSI\b)[^"]*"
- binds: federal agencies directly; private parties only through later agency action
- why: With no federal AI statute, presidential orders are the official federal position; 8 titles matched on 2026-11-04 (14179, 14277, 14319, 14320, 14355, 14365, 14409, 14434), and the search includes "super intelligence" because EO 14434 (2026-09-29, 91 FR 63129) replaces "AI" with that term across the executive branch.
