---
name: lean-verify-code
description: Given a piece of code in a popular language (C, C++, Rust, Go, Python, Java, JS/TS, etc.), translate it to Lean 4 and try to prove it correct with respect to its INTENDED behavior (inferred from names, comments, tests, callers), not merely what the code currently does. Reports bugs found when the intended spec cannot be proved. Use when asked to "prove this code", "find bugs formally", or "verify this function in Lean".
---

# Code -> Lean 4 model -> proof against inferred intent

Key principle: **the spec comes from intent, not from the code.** A proof that
the code equals its own translation is worthless. The value is in finding
where the code fails the behavior its author and callers expect.

## Workflow

1. **Toolchain check**: `lean --version`, `lake --version`. If absent, say so
   and offer to install elan; never claim a proof without a checker run.

2. **Read the code and its context.** Function/variable names, docstrings,
   comments, tests, call sites, commit messages, the surrounding module.
   Identify language semantics that matter: integer width and signedness,
   overflow (UB in C/C++, panic in Rust debug, wrap in release), integer
   division/modulo rounding, string encoding, null/None, aliasing, mutation,
   exceptions, floating point, concurrency.

3. **Infer the intended spec, write it down before proving.** Produce an
   "Intent" section: numbered properties (I1, I2, ...) each with its evidence
   (e.g. "name `binary_search` + test at foo_test:12 -> returns index of key
   iff present in sorted input"). Mark confidence (high/medium/low). Include
   implicit expectations: no crash, no overflow, terminates, no out-of-bounds,
   input not mutated, stable ordering, idempotence. If intent is genuinely
   ambiguous, ask the user; otherwise state the assumption and proceed.

4. **Translate to Lean** in `Model.lean`, faithfully including the language's
   pitfalls: use `UInt32`/`Int32`-style `BitVec n` or bounded checks when
   width matters; model out-of-bounds, null, division by zero as explicit
   `Option`/`Except` results rather than hiding them; model loops as
   structural/well-founded recursion with a fuel or `termination_by`;
   model mutation with state passing. Keep a line-by-line mapping comment to
   the source. Separate **faithful model** from any **simplified model**; if
   simplified, list what was abstracted away.

5. **Test the translation** against the original: `#eval` a handful of inputs
   (including edge cases) and compare with actually running the source
   program. Fix the model until they agree. Only then prove.

6. **State and prove the intent theorems** in `Spec.lean`, one per Ix, with
   preconditions taken from what callers/documentation guarantee. Run
   `lake build` iteratively. Use `omega`, `simp`, `induction`, `bv_decide`
   (for bit-vector goals), `grind`. No `sorry`/`axiom`/`native_decide`
   unless approved and listed.

7. **When a proof fails, decide why** before retrying blindly:
   - **Proof too hard** -> add lemmas, change induction, strengthen invariant.
   - **Spec wrong/too strong** -> revise Intent and say so.
   - **Code bug** -> the theorem is false. Produce a concrete counterexample
     (`#eval` it, then run the original code on it to confirm), state the
     exact failing input class, and propose a fix. Prove the fixed version.
   Typical real bugs: overflow in `(lo+hi)/2`, off-by-one, unsigned
   underflow, empty-input case, signed `%` on negatives, NaN, unchecked index.

8. **Final check.** `lake build` is clean; grep for `sorry|axiom|native_decide`;
   `#print axioms` on headline theorems.

## Report format

- Intent table: property, evidence, confidence, status (proved / refuted with
  counterexample / unproved).
- Bugs found, each with minimal failing input and verified against the real code.
- Fixed code (in the original language) if a bug was found, plus its proof.
- Trusted base and gaps: translation fidelity (tested, not proved), language
  semantics assumptions, unmodeled I/O, concurrency, floats, libraries.
- Exact build command and result.
