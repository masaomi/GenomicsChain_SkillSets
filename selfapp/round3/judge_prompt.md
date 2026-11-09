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
