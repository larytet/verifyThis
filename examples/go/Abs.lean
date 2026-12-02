import Std.Tactic.BVDecide
-- Model of abs.go. Go int32 is two's complement and wraps -> BitVec 32.
def abs32 (x : BitVec 32) : BitVec 32 := if x.slt 0#32 then -x else x

-- Intent I1: Abs never returns a negative number.
-- Refuted: MinInt32 negates to itself (this is the counterexample).
example : (abs32 0x80000000#32).slt 0#32 = true := by decide

-- Proved once the precondition x != MinInt32 is added (or the caller excludes it).
theorem i1_nonneg (x : BitVec 32) (h : x ≠ 0x80000000#32) :
    (abs32 x).slt 0#32 = false := by
  unfold abs32; bv_decide
