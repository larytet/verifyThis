---
name: lean-from-requirement
description: Given a system requirement (prose, ticket, spec) for a function or module, write a Lean 4 implementation plus formal specification theorems, and verify them with the Lean checker (`lake build`). Use when the user asks to "formalize", "verify", or "prove" a requirement, or wants a Lean version of something described only in words.
---

# Requirement -> Lean 4 implementation + machine-checked proof

Input: a requirement for a function/module. Output: a Lean project where the
requirement is stated as theorems and the checker accepts them.

## Workflow

1. **Toolchain check.** Run `lean --version` and `lake --version`. If missing,
   tell the user and offer `curl https://elan.lean-lang.org/elan-init.sh -sSf | sh`
   (do not run it without approval). Never claim verification without a
   successful checker run.

2. **Extract the requirement into a checklist.** Split into numbered atomic
   clauses (R1, R2, ...). Classify each: functional (input/output), safety
   (never crashes / no overflow / bounds), liveness-ish (terminates), or
   non-functional (timing, memory; usually out of scope for Lean, say so).
   List ambiguities and the interpretation you chose. Ask the user only if an
   ambiguity changes the theorem statements materially.

3. **Scaffold** (if no project exists): `lake new <name>` (or `lake init`),
   pin the toolchain in `lean-toolchain`. Add Mathlib only if needed; prefer
   core Lean + `omega`, `simp`, `decide`, `grind` for speed.

4. **Write the model** in `<Name>/Impl.lean`: a clear, total, executable Lean
   function. Prefer structural recursion and `Nat`/`Int`/`List`/`Array`
   unless the requirement demands fixed-width (`UInt8..UInt64`, `BitVec`);
   then model wraparound explicitly. Keep it readable; do not golf.

5. **Write the spec** in `<Name>/Spec.lean`: one theorem per requirement
   clause, named after it (`r1_...`). Specs must be stated independently of
   the implementation's structure (properties, not a restatement of the code).
   Typical shapes: postcondition, round trip, idempotence, monotonicity,
   permutation/sortedness, refinement against a simple reference model,
   absence of error results under preconditions.
   Preconditions go in hypotheses and must be justified by the requirement.
   Never add a hypothesis only to make a proof go through; if one is forced,
   flag it as a proof artifact in the report.

6. **Prove.** Run `lake build` after each change. Loop: read the error, fix.
   Strategy: induction following the function's recursion, `simp`/`omega`,
   helper lemmas in a separate section. If stuck after reasonable attempts,
   state what is blocking. Do not leave `sorry`, `axiom`, `native_decide`
   unless the user agrees; if used, list them explicitly.

7. **Validate the spec is not vacuous.** Add `example`s / `#eval` checks on
   concrete inputs, and sanity-check that preconditions are satisfiable and
   that a deliberately wrong implementation would fail a theorem.

8. **Final check.** `lake build` clean, then
   `grep -rn "sorry\|axiom\|native_decide" <Name>/` must be empty (or listed).
   Optionally `#print axioms <thm>` for the headline theorems; expect only
   `propext`, `Classical.choice`, `Quot.sound`.

## Report format

- Requirement clause -> theorem name -> status (proved / partial / not formalizable).
- Assumptions and interpretations chosen.
- Exact command run and its result.
- What the proof does NOT cover (I/O, performance, FFI, concurrency).
