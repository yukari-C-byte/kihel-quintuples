# Verification of the Kihel quintuples

The [paper](paper.tex) proves the infinite family and its non-extendibility. Two Lean files verify the explicit examples and a local obstruction. A separate Python program reconstructs the examples and checks a finite part of the construction.

## Exact computation

From the repository root, use Python 3.10 or later with assertions enabled. The program uses only the standard library. It was tested with Python 3.12.7.

```sh
python -B verification/check.py
```

[check.py](verification/check.py) computes all fifteen shifted products, recovers their fourth roots by integer square roots and verifies primitivity. For the positive shifts it enumerates reduced fractions $p/q$ with $1\le q<p\le19$ for which $p^4-q^4$ has no prime factor above 17. Of the 42,504 five-subsets of the 24 fractions, three pass the fourth-power product test. The two displayed positive examples are reconstructed from those hits. The search is confined to this box.

For the negative shift the program checks the residue obstruction for both common signs. It also generates the first five terms of the construction by exact rational arithmetic, including the displayed negative example at index zero. The largest entries have bit lengths 14, 531, 738, 5284 and 16054. The last output line should read `PASS`.

## Lean statements

Both files were checked with Lean 4.19.0 (commit prefix `6caaee842e94`). Each file can be checked independently. The following command needs only the standard installation.

```sh
lean verification/Kihel.lean
```

In [Kihel.lean](verification/Kihel.lean), `Kihel.examples` checks three lists of five distinct positive integers with gcd one, their nonzero shifts and their positive integer roots. At index $i$ the root corresponds to the product omitting entry $i$. The theorem also checks the factorization of the negative shift.

For that example, `reduction` computes the entries, shift and triple-product residues modulo 11. The ten products have residue set $\{1,3,4,7,8,9,10\}$. The theorem `integralObstruction` excludes every residue of the proposed sixth entry. The theorem `poleObstruction` checks that residues 1 and 7 occur and that 7 is not a fourth power modulo 11.

[Local.lean](verification/Local.lean) uses Mathlib at revision `c44e0c8ee63ca166450922a373c7409c5d26b00b`. Run these commands in a matching Mathlib checkout with its dependencies available. The build can be skipped if the three imported modules are already built. Substitute the actual absolute path in the last command.

```sh
lake build Mathlib.Algebra.Field.ZMod Mathlib.Data.Rat.Cast.CharZero Mathlib.Tactic.Ring
lake env lean "/absolute/path/to/kihel-quintuples/verification/Local.lean"
```

Here `Red x r` means that the rational $x$ has an integer fraction representation with denominator prime to 11 and residue $r$. For **any** rational coefficients $c_1,c_3,c_4,c_7,c_9$ and shift $\tau$ satisfying

$$
c_i\equiv i\pmod{11},\qquad \tau\equiv-1\pmod{11},
$$

in this sense, `KihelLocal.noExtension` rules out a rational $u$ for which all five $c_i u+\tau$ are rational fourth powers. If the reduced denominator of $u$ is prime to 11, the coefficients indexed by $1,3,4,9$ suffice. Otherwise, the ratio of the expressions indexed by 7 and 1 gives the contradiction.

## Scope of the checks

The commands print axiom dependencies. The three residue theorems in `Kihel.lean` have none. The theorem `examples` uses `propext`. The reports for `finite`, `pole` and `noExtension` in `Local.lean` list `propext`, `Classical.choice` and `Quot.sound`. The run used the installed Lean kernel and cached imports with `Mathlib.Algebra.Field.ZMod` compiled from source. The imported library was not rebuilt in full or checked with a second kernel.

The chord and tangent recurrence, its valuation and square-class arguments, and the passage to infinitely many scaling classes remain written proofs. The paper also justifies rescaling, absorbing the common sign and selecting five coefficients satisfying the hypotheses of `noExtension` throughout the family. Checking a finite prefix cannot establish these claims.
