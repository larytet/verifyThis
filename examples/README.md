# Examples

Each example: source file, the Lean model + proofs, checked with `lean <file>.lean` (Lean 4.36).

| Dir | Source | Intent inferred | Outcome |
|-----|--------|-----------------|---------|
| `python/` | `my_max.py` | returns a member that is >= all elements; `None` iff empty | all proved |
| `go/` | `abs.go` | `Abs(x) >= 0` | **refuted** for `MinInt32`; proved with `x != MinInt32` |
| `cpp/` | `mid.cpp` | `lo <= mid <= hi` for `0 <= lo <= hi` | `(lo+hi)/2` **refuted** (overflow, e.g. `lo=hi=2^30+1`); `lo+(hi-lo)/2` proved |

## Requirement -> verified code (`requirement/`)

`requirements.md` is a prose requirement (SYS-ADD-01, saturating 8-bit add, clauses R1-R6).
`SatAdd.lean` is the result of `/lean-from-requirement`: an implementation using only 8-bit wrapping ops,
plus one theorem per clause.

| Clause | Theorem | Status |
|--------|---------|--------|
| R1 exact when it fits | `r1_exact_when_fits` | proved |
| R2 saturate at 255 | `r2_saturates`, `r1_r2_saturating` (spec on unbounded `Nat`: `min (a+b) 255`) | proved |
| R3 commutative | `r3_comm` | proved |
| R4 never below an operand | `r4_ge_left`, `r4_ge_right` | proved |
| R5 zero is identity | `r5_zero_right` | proved |
| R6 constant-time | n/a | not formalizable in Lean |

The headline theorem depends only on `propext` and `Quot.sound`. The R3-R5 proofs use `bv_decide`,
which trusts the SAT solver's certificate via `ofReduceBool`.

## How to use the skills

In Claude Code, from this repo (skills in `.claude/skills/`):

```
/lean-verify-code examples/go/abs.go
```
or in plain words: "Prove examples/cpp/mid.cpp correct in Lean; infer what it is meant to do."

```
/lean-from-requirement examples/requirement/requirements.md
/lean-from-requirement "Return the largest element of a list of ints, or nothing if the list is empty."
```

Expected flow: Claude states the intended properties with evidence, writes the Lean model,
tests it against the real code, tries the proofs, and reports counterexamples as bugs.

Run the checks yourself:
```
export PATH=$HOME/.elan/bin:$PATH
for f in examples/*/*.lean; do lean $f; done   # no output = all proofs accepted
```
