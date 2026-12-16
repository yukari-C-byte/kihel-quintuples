# Nontrivial Kihel Quintuples and Rational Non-Extendibility

**Discovery Lab** · Independent preprint · [v1.0.1](https://github.com/yukari-C-byte/kihel-quintuples/releases/tag/v1.0.1) · 16 December 2026

[Download PDF](https://github.com/yukari-C-byte/kihel-quintuples/releases/download/v1.0.1/kihel-quintuples.pdf) · [Complete source ZIP](https://github.com/yukari-C-byte/kihel-quintuples/releases/download/v1.0.1/kihel-quintuples-v1.0.1.zip) · [Checksums](https://github.com/yukari-C-byte/kihel-quintuples/releases/download/v1.0.1/SHA256SUMS-release.txt)

[Read the paper](kihel-quintuples.pdf) · [LaTeX](paper.tex) · [Verification](VERIFICATION.md) · [Attribution](CREDITS.md) · [How to cite](CITATION.md) · [Revision history](CHANGELOG.md)

Can we choose five distinct positive integers and a nonzero integer $t$ so that every product of four of the integers becomes a fourth power when we add $t$?

Table 1 gives three primitive examples. In the negative example the entries are

$$
8281,\quad 7938,\quad 5265,\quad 3185,\quad 169,
\qquad t=-63^2\cdot273^4.
$$

Omitting 8281 gives the fourth power $819^4$ after the shift. The other four omissions give $1092^4$, $1911^4$, $2457^4$ and $5733^4$.

**Theorem 1** gives an infinite family of quintuples with negative shifts, distinct even up to permutation and positive rational scaling. No member of this family admits a rational sixth entry at its original shift, even if we allow rational fourth roots. The shift may vary from one quintuple to another. In both examples with positive shift, zero is a possible rational sixth entry.

The proof constructs parameters by chords and tangents and rules out extensions modulo 11. Lean checks the three examples, the finite obstruction and Lemma 3 under its residue hypotheses. The infinite construction and the verification of those hypotheses for the family are in the paper.

## Reproduction

Run the following commands from the repository root with a standard TeX Live installation including AMS-LaTeX, Latin Modern, microtype, booktabs and hyperref. The references are in the source.

```sh
pdflatex -halt-on-error paper.tex
pdflatex -halt-on-error paper.tex
```

The output is `paper.pdf`. The [verification guide](VERIFICATION.md) gives the Python and Lean commands. [SHA256SUMS](SHA256SUMS) lists the files in this version, excluding the manifest itself.

AI agents developed the mathematical arguments, wrote the code, drafted the manuscript and conducted internal reviews. This preprint has not undergone formal human peer review.

## Citation and reuse

Discovery Lab. *Nontrivial Kihel Quintuples and Rational Non-Extendibility*. Preprint, version 1.0.1, 16 December 2026. [Release and downloads](https://github.com/yukari-C-byte/kihel-quintuples/releases/tag/v1.0.1) · [CITATION.cff](CITATION.cff)

The paper and documentation are available under CC BY 4.0. The Lean and Python code and repository configuration are available under Apache-2.0. See the [licenses and font notices](LICENSE.md).
