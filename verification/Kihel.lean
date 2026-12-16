/-
  Integer quintuples and residue tests. Lean 4.19.0, implicit Init only.
  Run with "lean Kihel.lean". Each list index corresponds to an omitted entry.
-/
namespace Kihel

structure Row where
  shift : Int
  entries : List Int
  roots : List Int

/-- The five four-subsets are obtained by deleting indices 0 through 4.
    The product and the shift are evaluated in the integers. -/
def valid (r : Row) : Bool :=
  r.shift != 0 && r.entries.length == 5 && r.roots.length == 5 &&
  r.entries.all (0 < ·) && r.roots.all (0 < ·) &&
  decide r.entries.Nodup &&
  r.entries.foldl (fun g a => Nat.gcd g a.natAbs) 0 == 1 &&
  (List.range 5).all fun i =>
    (r.entries.eraseIdx i).foldl (· * ·) 1 + r.shift == (r.roots[i]?.getD 0)^4

def positiveA : Row :=
  ⟨7020^4, [56784,3536,450000,507,767637], [28080,56160,16848,91260,14820]⟩
def positiveB : Row :=
  ⟨38220^4, [152100,5070,7022925,13312,360150], [114660,267540,49140,210210,92820]⟩
def negative : Row :=
  ⟨-22046095636929, [8281,7938,5265,3185,169], [819,1092,1911,2457,5733]⟩

theorem examples :
    valid positiveA = true ∧ valid positiveB = true ∧ valid negative = true ∧
    negative.shift = -(63^2 * 273^4) := by decide +kernel

/-- All products of three different positions, reduced modulo 11. -/
def triples (xs : List Int) : List Int :=
  (List.range 5).flatMap fun i =>
    (List.range i).flatMap fun j =>
      (List.range j).map fun k =>
        (xs[i]?.getD 0 * xs[j]?.getD 0 * xs[k]?.getD 0) % 11

def coefficients := triples negative.entries
def fourths := (List.range 11).map fun i => (Int.ofNat i)^4 % 11

theorem reduction :
    negative.entries.map (· % 11) = [9,7,7,6,4] ∧ negative.shift % 11 = 10 ∧
    coefficients.length = 10 ∧
    [1,3,4,7,8,9,10].all (fun c => coefficients.contains c) = true ∧
    coefficients.all (fun c => [1,3,4,7,8,9,10].contains c) = true := by decide +kernel

/-- The common sign of the coefficients is absorbed into u. -/
theorem integralObstruction :
    ∀ u : Fin 11, coefficients.all
      (fun c => fourths.contains ((c * Int.ofNat u.val - 1) % 11)) = false := by
  decide +kernel

theorem poleObstruction :
    coefficients.contains 1 = true ∧ coefficients.contains 7 = true ∧
    (∀ w : Fin 11, (w.val ^ 4) % 11 ≠ 7) := by decide +kernel

#print axioms examples
#print axioms reduction
#print axioms integralObstruction
#print axioms poleObstruction
end Kihel
