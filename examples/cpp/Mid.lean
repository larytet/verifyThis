import Std.Tactic.BVDecide
-- Model of mid.cpp with 32-bit two's complement (signed overflow is UB in C++;
-- the wrapped value is what real compilers typically produce, and the UB itself is a bug).
def midBuggy (lo hi : BitVec 32) : BitVec 32 := (lo + hi).sshiftRight 1
def midFixed (lo hi : BitVec 32) : BitVec 32 := lo + (hi - lo).sshiftRight 1

-- Intent I1: with 0 <= lo <= hi, lo <= mid <= hi.
-- Counterexample for the buggy version: lo = hi = 2^30 + 1 (sum overflows).
example : ¬ (BitVec.sle 0#32 (midBuggy 0x40000001#32 0x40000001#32) ∧
             BitVec.sle (midBuggy 0x40000001#32 0x40000001#32) 0x40000001#32) := by decide

theorem fixed_in_range (lo hi : BitVec 32) (h0 : BitVec.sle 0#32 lo) (h1 : BitVec.sle lo hi) :
    BitVec.sle lo (midFixed lo hi) ∧ BitVec.sle (midFixed lo hi) hi := by
  unfold midFixed; bv_decide
