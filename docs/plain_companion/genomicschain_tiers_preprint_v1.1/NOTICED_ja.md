# 平易版を書きながら気づいた所 ── 論文 版 1.1（本文 95d42ff9…）

**この一覧について。** 平易版（版 1.1）を下書きした場（`claude-opus-5-5`、この論文を下書きしたモデルと同じ一族）が、
書きながら気づいた所です。独立に確かめたものではありません。誤りと断定したものもありません。論文は直していません。
直すか、そのままにするかは著者が決めます。

**2026-11-28 の追記（`claude-fable-5-2`）。** 著者の判断で、下の 1、2、4 は本文で直しました（直した本文は SHA-256 `871f9c0f…`、1,618 行）。1 は「four of the 21 set-ups; 16 of the 21 use Claude models」に、2 は数の点検と版 1.1 の 2 回の検討を足した文に、4 は「14 of the 39 reads … the `gpt-6-astra` read at xhigh of the second repetition … and the 13 reads of the third repetition」になっています。4 の中身は、拡張の登録の文（`EXTENSION_E2.md` 第 8 節）と突き合わせました（直した場自身の確かめで、独立ではありません）。3（タグの名前）も、凍結の前に `tiers-preprint-v1.1` に直しました（凍結した本文は SHA-256 `9fb50e1f…`）。5〜15 は、本文のままです。13（§9.2 の日付つきの文）と同じ段落にある「2026-11-30 までに消す」は、著者の判断を待っています。下の行番号は直す前の本文（`95d42ff9…`）のもので、直した本文では 747 行より後が 2 行ずれます（§9.3 に段落を一つ足したため）。

行番号は `docs/zenodo/genomicschain_tiers_preprint_v1.1/preprint.md`（SHA-256 `95d42ff9…`、1,616 行）の行、
S1・S3 は同じフォルダの補足資料の行です。引用は英語の原文のままです。上ほど、結果の読み方に関わると判断したものです。

| # | 場所 | 原文 | なぜ気になったか |
|---|---|---|---|
| 1 | L522（§5.3、拡張 E-2 の結果の段落） | "planned, run, counted and reported by the model that drafted this paper, which is the model of 16 of the 21 set-ups" | 下書きしたモデル `claude-opus-5-5` は 21 の設定のうち 4 つ。§9.3（L747）は同じ拡張について "the model of four of its set-ups" と書く。16 は Claude の一族の設定の数で、文の主語と合わない。平易版は「四つはそのモデル自身、Claude の一族の設定は 16」と書き分けた |
| 2 | L753（§10 の二段目） | "Before posting, the text went through ten rounds of review by five model seats" | 版 1.1 では、§9.3 が版 1.1 の検討を 2 回（五つと六つの席）と数の点検を足している。「10 回・五つの席」は版 1.0 までの経緯で、版 1.1 の本文については古い。平易版の第 11 節は、論文の文のまま残した |
| 3 | L712（§9.1）、L910（付録 B.5） | "before the tag `tiers-preprint-v1.0` that holds this paper's source"／"In a clone at the tag `tiers-preprint-v1.0`" | 題の下の出どころ（L12）は `tiers-preprint-v1.1`。版 1.0 は投稿されなかったと §9.3 は書く。版 1.0 のタグが作られたのか、この二か所が版 1.1 のタグを指すべきなのかが、本文からは分からない |
| 4 | L509（§5.3、E-2 の登録からの外れ） | "the 14 reads that do not use a Fable model were made before the 24 that do" | Fable を使わない読みは全部で 39 回（opus・sonnet・Codex 各 12、Cursor 3）。「14」がどの 14 回か（残っていた分か）が書いていないので、14 回しかないように読める。平易版は原文どおり「Fable を使わない 14 回」と書いた |
| 5 | L423（§4.2）、L689（§8 の 2 項）、S3 L146 | "relayed to every bioRxiv reader"／"every bioRxiv survey reader ... received the launch message" | §4.3（L435）は "The July and Opus 5 readings were not checked for it" と書く。確かめたのは `claude-opus-5-5` の 8 回の実行だけなので、「すべての bioRxiv の読み手」は確かめた範囲より広く読める |
| 6 | L1327（付録 E.3.5）と L745（§9.3） | "4 of Case 2, three on its synthetic instances and one on kallisto's real table"／"one count in the table of Supplementary S1 §12.4 (three synthetic instances, where there are two) was corrected" | S1 §12.4 は「二つの合成の例に三つの証明書」。E.3.5 の "three on its synthetic instances" は三回の実行の意味だろうが、§9.3 が直したと書く「三つの例」と同じ読み違いを誘う |
| 7 | L739（§9.3、数の点検） | "compared 12,950 with their sources and found 12,775 to match; each of their 158 findings" | 合わなかった数は 175 で、指摘は 158。差の 17 がどう扱われたか（一つの指摘に複数の数、など）が書いていないので、平易に言うと数が合わないように見える。平易版は数だけを並べた |
| 8 | L417（表 8、工程の行） | "Computational steps (median per paper; range) \| 14,499 (14; 0–58) \| 21,811 read (19 in each stratum; 0–74)" | 列の見出しは「中央値と幅」だが、最初の数 14,499 は合計で、そのことが書いていない（bioRxiv の側は "read" と付いている）。平易版は「合わせて 14,499」と補った |
| 9 | L399／L688（§4.2・§8）、L524（§5.3）、L924（付録 B.5） | "Amendment 1's decision D-1"／"deviation D-1, found during the first reads"／"lists two deviations named D-1 and D-2" | 「D-1」が三つの別のもの（medRxiv の登録の追加の決定、登録した読みの確かめの直し、E-2 の分析ファイルに残った名前）を指す。L924 は自分で断っているが、平易に説明するには混ざりやすい。平易版は medRxiv の D-1 だけを名前で出した |
| 10 | L528（§5.4）ほか | "and the sixth round 4" | 「round」が、投稿前の読みの記録の番号、自己点検の回、検討の第 1〜10 回、版 1.1 の検討の 1・2 回目の四つに使われている。本文は断っているが、読み手には負担が大きい |
| 11 | L438（§4.3、主張の言葉の隙間） | "and lower, mostly at `exact_pins_partial`, in at least 8 others of the same kind" | `exact_pins_partial` の意味が本文にない（表 8 の行の名前とどう対応するかも書いていない）。平易版はコードの言葉のまま残した |
| 12 | L1（題）と L23・L63・L401 ほか | "to 2,000 preprints"／"never pooled" | 題は二つの 1,000 本を足して 2,000 と言い、本文は二つを決して合わせないと言う。読んだ本数の合計で、割合を合わせたのではないが、題だけ読むと一つの 2,000 本の標本と受け取られうる |
| 13 | L724（§9.2、AI の使い方） | "the re-check due on 2026-11-03 had not been published by 2026-11-19" | 日付つきの状態の文で、投稿の日にはもう古いかもしれない。投稿の前に確かめが要りそう |
| 14 | L565（§6.2）、L689（§8 の 2 項） | "on this paper's own text, 17 set-ups gave 4 to 25 computational steps, and none gave the same counts in all three of its reads (§5.3)" | E-2（版 1.1 の本文で 9〜20 工程、21 中 1 がそろった）は、まとめの節に出てこない。違いを何のせいにもしないという方針とは合っているが、§6.2 と §8 だけを読む人は E-2 を知らないままになる |
| 15 | S1 L615（§12.4 の表） | "13.3 h (11.1 h of proving, 2.1 h to lift and join)" | 内訳の和は 13.2 時間。丸めの違いだと思われるが、その断りはない（同じ表の Case 1 は 12.0 + 2.4 = 14.4 で合う） |

## 平易に言いにくかった所（誤りではない）

- **「設定の変わった読み」の線引き。** bioRxiv の 8 回の実行は Claude Code の三つの版にまたがっても「一つの設定」、medRxiv は 2.1.317 で「設定が変わった」と扱う。§4.3 は、前者はこの論文の選択で試していないと書いている。平易版の第 6.3 節はそのまま書いたが、読み手は「では何が設定の変化か」を本文から決められない。
- **medRxiv の読みの目的が、登録の後で変わったこと**（L401）。登録の目的は「二つの母集団を比べられる」、版 1.1 は「違いを母集団のせいにしない」。どちらも本文が書いていることで、平易版も両方を書いたが、一つの節の中で向きが逆になるので、読み手は戸惑いうる。
- **「許可の仕組み」と「安全の仕組み」。** 本文の permission classifier と safety classifier を、平易版はこの二つの言葉に分けた。どちらも Claude Code やモデルの側の仕組みで、論文の道具の一部ではないことを、本文は一か所ずつでしか言っていない。
