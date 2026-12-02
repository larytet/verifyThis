-- Model of my_max.py. Python's None -> Option; ints -> Int (unbounded, as in Python).
def myMax : List Int → Option Int
  | [] => none
  | x :: xs =>
    match myMax xs with
    | none => some x
    | some m => some (if x > m then x else m)

-- Intent I1: for a non-empty list the result is a member and >= every element.
-- Intent I2: result is none iff the list is empty.
theorem i2_none_iff (xs : List Int) : myMax xs = none ↔ xs = [] := by
  cases xs with
  | nil => simp [myMax]
  | cons x xs => simp only [myMax]; split <;> simp

theorem i1_upper_bound (xs : List Int) (m : Int) (h : myMax xs = some m) :
    ∀ y ∈ xs, y ≤ m := by
  induction xs generalizing m with
  | nil => simp [myMax] at h
  | cons x xs ih =>
    intro y hy
    simp only [myMax] at h
    split at h
    · rename_i hn
      have : xs = [] := (i2_none_iff xs).1 hn
      subst this
      simp at hy; cases h; omega
    · rename_i m' hm'
      cases h
      rcases List.mem_cons.1 hy with rfl | hy
      · split <;> omega
      · have := ih m' hm' y hy
        split <;> omega

theorem i1_member (xs : List Int) (m : Int) (h : myMax xs = some m) : m ∈ xs := by
  induction xs generalizing m with
  | nil => simp [myMax] at h
  | cons x xs ih =>
    simp only [myMax] at h
    split at h
    · cases h; simp
    · rename_i m' hm'
      cases h
      split
      · simp
      · exact List.mem_cons_of_mem _ (ih m' hm')
