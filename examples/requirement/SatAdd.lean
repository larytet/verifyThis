import Std.Tactic.BVDecide

/-! Implementation: only 8-bit wrapping ops, as it would be written for the target. -/
def satAdd (a b : BitVec 8) : BitVec 8 :=
  let s := a + b
  if s < a then 0xFF#8 else s   -- wrapped sum is smaller than a iff overflow

/-! Spec: stated on unbounded Nat, independent of how satAdd is written. -/

/-- R1 + R2 in one statement: result is the true sum clamped to 255. -/
theorem r1_r2_saturating (a b : BitVec 8) :
    (satAdd a b).toNat = min (a.toNat + b.toNat) 255 := by
  unfold satAdd
  dsimp only
  have ha := a.isLt
  have hb := b.isLt
  split
  · rename_i h
    simp only [BitVec.lt_def, BitVec.toNat_add] at h
    simp only [BitVec.toNat_ofNat]
    omega
  · rename_i h
    simp only [BitVec.lt_def, BitVec.toNat_add] at h
    simp only [BitVec.toNat_add]
    omega

/-- R1 alone, for traceability. -/
theorem r1_exact_when_fits (a b : BitVec 8) (h : a.toNat + b.toNat ≤ 255) :
    (satAdd a b).toNat = a.toNat + b.toNat := by
  have := r1_r2_saturating a b
  omega

/-- R2 alone. -/
theorem r2_saturates (a b : BitVec 8) (h : 255 < a.toNat + b.toNat) :
    satAdd a b = 255#8 := by
  have := r1_r2_saturating a b
  apply BitVec.eq_of_toNat_eq
  simp
  omega

theorem r3_comm (a b : BitVec 8) : satAdd a b = satAdd b a := by
  unfold satAdd; bv_decide

theorem r4_ge_left (a b : BitVec 8) : a ≤ satAdd a b := by
  unfold satAdd; bv_decide

theorem r4_ge_right (a b : BitVec 8) : b ≤ satAdd a b := by
  unfold satAdd; bv_decide

theorem r5_zero_right (a : BitVec 8) : satAdd a 0#8 = a := by
  unfold satAdd; bv_decide

/-! Sanity: spec is not vacuous, and a wrapping implementation would be caught. -/
example : satAdd 200#8 100#8 = 255#8 := by decide
example : satAdd 100#8 27#8 = 127#8 := by decide
-- plain wrapping add violates R2:
example : (200#8 + 100#8) ≠ 255#8 := by decide

#print axioms r1_r2_saturating
