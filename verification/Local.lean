import Mathlib.Algebra.Field.ZMod
import Mathlib.Data.Rat.Cast.CharZero
import Mathlib.Tactic.Ring

/- A local obstruction over the rationals for Kihel quintuples.
   All coefficients below are allowed to be rational. -/
namespace KihelLocal

abbrev R := ZMod 11
local instance primeEleven : Fact (Nat.Prime 11) := ⟨by decide⟩

/-- A fraction with denominator a unit at 11 and given reduction. -/
def Red (x : ℚ) (r : R) : Prop :=
  ∃ m n : ℤ, (n : R) ≠ 0 ∧ x * n = m ∧ (m : R) = r * n

lemma Red.ofInt (m : ℤ) : Red (m : ℚ) (m : R) := by
  refine ⟨m, 1, ?_, ?_, ?_⟩ <;> simp

lemma Red.mul {x y : ℚ} {r s : R} (h : Red x r) (g : Red y s) :
    Red (x*y) (r*s) := by
  obtain ⟨a,b,hb,ha,ea⟩ := h
  obtain ⟨c,d,hd,hc,ec⟩ := g
  refine ⟨a*c,b*d, ?_, ?_, ?_⟩
  · rw [Int.cast_mul]
    exact mul_ne_zero hb hd
  · push_cast
    rw [← ha, ← hc]
    ring
  · push_cast
    rw [ea, ec]
    ring

lemma Red.add {x y : ℚ} {r s : R} (h : Red x r) (g : Red y s) :
    Red (x+y) (r+s) := by
  obtain ⟨a,b,hb,ha,ea⟩ := h
  obtain ⟨c,d,hd,hc,ec⟩ := g
  refine ⟨a*d+c*b,b*d, ?_, ?_, ?_⟩
  · rw [Int.cast_mul]
    exact mul_ne_zero hb hd
  · push_cast
    rw [← ha, ← hc]
    ring
  · push_cast
    rw [ea, ec]
    ring

lemma Red.unique {x : ℚ} {r s : R} (h : Red x r) (g : Red x s) : r = s := by
  obtain ⟨a,b,hb,ha,ea⟩ := h
  obtain ⟨c,d,hd,hc,ec⟩ := g
  have e : a*d = c*b := by
    apply Int.cast_injective (α := ℚ)
    push_cast
    rw [← ha, ← hc]
    ring
  have ee := congrArg (fun i : ℤ => (i : R)) e
  simp only [Int.cast_mul, ea, ec] at ee
  apply mul_right_cancel₀ (mul_ne_zero hb hd)
  calc
    _ = r * b * d := by ring
    _ = s * d * b := ee
    _ = _ := by ring

lemma Red.nonzero {x : ℚ} {r : R} (h : Red x r) (hr : r ≠ 0) : x ≠ 0 := by
  rintro rfl
  exact hr (h.unique (by simpa using Red.ofInt 0))

lemma coprime11 (q : ℚ) (h : (q.den : R) = 0) : (q.num : R) ≠ 0 := by
  intro he
  have a : 11 ∣ q.num.natAbs := by
    simpa using Int.natAbs_dvd_natAbs.mpr
      ((ZMod.intCast_zmod_eq_zero_iff_dvd q.num 11).mp he)
  have b : 11 ∣ q.den := (CharP.cast_eq_zero_iff R 11 q.den).mp h
  have d := Nat.dvd_gcd a b
  rw [q.reduced.gcd_eq_one] at d
  exact (by decide : ¬ (11 : ℕ) ∣ 1) d

lemma fourth {x y q : ℚ} {r s : R} (h : Red x r) (g : Red y s)
    (hr : r ≠ 0) (eq : q^4 * x = y) : ∃ z : R, z^4 * r = s := by
  have hd : Red (q.den : ℚ) (q.den : R) := by
    simpa using Red.ofInt (q.den : ℤ)
  have hn := Red.ofInt q.num
  have left := (((hn.mul hn).mul (hn.mul hn)).mul h)
  have right := (((hd.mul hd).mul (hd.mul hd)).mul g)
  have e : (q.num : ℚ) * q.num * (q.num * (q.num : ℚ)) * x =
      (q.den : ℚ) * q.den * (q.den * (q.den : ℚ)) * y := by
    rw [← Rat.mul_den_eq_num, ← eq]
    ring
  rw [e] at left
  have key : (q.num : R)^4 * r = (q.den : R)^4 * s := by
    convert left.unique right using 1 <;> ring
  have nz : (q.den : R) ≠ 0 := by
    intro bad
    have ng := mul_ne_zero (pow_ne_zero 4 (coprime11 q bad)) hr
    exact ng (by simpa [bad] using key)
  refine ⟨(q.num : R) / q.den, ?_⟩
  rw [div_pow, div_mul_eq_mul_div, div_eq_iff (pow_ne_zero 4 nz), key, mul_comm]

def isFourth (s : R) : Prop := ∃ z : R, z^4 = s
instance (s : R) : Decidable (isFourth s) := by unfold isFourth; infer_instance

set_option maxRecDepth 8000 in
theorem finite : ∀ v : R, ¬ (isFourth (1*v + (-1)) ∧ isFourth (3*v + (-1)) ∧
    isFourth (4*v + (-1)) ∧ isFourth (9*v + (-1))) := by decide +kernel

theorem pole : ¬ isFourth 7 := by decide +kernel

/-- A rational u cannot give fourth powers for all five indicated
    coefficients. A common negative sign can first be absorbed in u. -/
theorem noExtension {c₁ c₃ c₄ c₇ c₉ t : ℚ}
    (h₁ : Red c₁ 1) (h₃ : Red c₃ 3) (h₄ : Red c₄ 4)
    (h₇ : Red c₇ 7) (h₉ : Red c₉ 9) (ht : Red t (-1)) :
    ¬ ∃ u : ℚ, ∀ c ∈ [c₁,c₃,c₄,c₇,c₉], ∃ y : ℚ, y^4 = c*u+t := by
  rintro ⟨u, H⟩
  let a : R := u.num
  let b : R := u.den
  let B : ℚ := u.den
  have hB : Red B b := by simpa [B,b] using Red.ofInt (u.den : ℤ)
  have coeff {c : ℚ} {r : R} (hc : Red c r) :
      Red ((c*u+t)*B) (r*a + (-1)*b) := by
    have e : (c*u+t)*B = c * u.num + t*B := by
      rw [add_mul, mul_assoc, show u*B = u.num from u.mul_den_eq_num]
    rw [e]
    exact (hc.mul (Red.ofInt _)).add (ht.mul hB)
  by_cases hb : b = 0
  · have ha : a ≠ 0 := coprime11 u hb
    have h : Red ((c₁*u+t)*B) a := by simpa [hb] using coeff h₁
    have g : Red ((c₇*u+t)*B) (7*a) := by simpa [hb] using coeff h₇
    obtain ⟨y,hy⟩ := H c₁ (by simp)
    obtain ⟨z,hz⟩ := H c₇ (by simp)
    have ne : y^4 ≠ 0 := by
      intro e
      apply h.nonzero ha
      rw [← hy, e, zero_mul]
    have eq : (z/y)^4 * ((c₁*u+t)*B) = (c₇*u+t)*B := by
      rw [← hy, ← hz, div_pow, ← mul_assoc, div_mul_cancel₀ _ ne]
    obtain ⟨w,hw⟩ := fourth h g ha eq
    exact pole ⟨w, mul_right_cancel₀ ha hw⟩
  · have aux {c : ℚ} {r : R} (hc : Red c r)
        (hm : c ∈ [c₁,c₃,c₄,c₇,c₉]) : isFourth (r*(a/b)+(-1)) := by
      obtain ⟨y,hy⟩ := H c hm
      obtain ⟨z,hz⟩ := fourth hB (coeff hc) hb (congrArg (· * B) hy)
      refine ⟨z, mul_right_cancel₀ hb ?_⟩
      rw [hz, add_mul, mul_assoc, div_mul_cancel₀ _ hb]
    exact finite (a/b) ⟨aux h₁ (by simp), aux h₃ (by simp),
                           aux h₄ (by simp), aux h₉ (by simp)⟩

#print axioms finite
#print axioms pole
#print axioms noExtension
end KihelLocal
