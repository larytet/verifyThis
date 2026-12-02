# Examples

Each example: source file, the Lean model + proofs, checked with `lean <file>.lean` (Lean 4.36).

| Dir | Source | Intent inferred | Outcome |
|-----|--------|-----------------|---------|
| `python/` | `my_max.py` | returns a member that is >= all elements; `None` iff empty | all proved |
| `go/` | `abs.go` | `Abs(x) >= 0` | **refuted** for `MinInt32`; proved with `x != MinInt32` |
| `cpp/` | `mid.cpp` | `lo <= mid <= hi` for `0 <= lo <= hi` | `(lo+hi)/2` **refuted** (overflow, e.g. `lo=hi=2^30+1`); `lo+(hi-lo)/2` proved |

## How to use the skills

In Claude Code, from this repo (skills in `.claude/skills/`):

```
/lean-verify-code examples/go/abs.go
```
or in plain words: "Prove examples/cpp/mid.cpp correct in Lean; infer what it is meant to do."

```
/lean-from-requirement  "Return the largest element of a list of ints, or nothing if the list is empty."
```

Expected flow: Claude states the intended properties with evidence, writes the Lean model,
tests it against the real code, tries the proofs, and reports counterexamples as bugs.

Run the checks yourself:
```
export PATH=$HOME/.elan/bin:$PATH
for f in examples/*/*.lean; do lean $f; done   # no output = all proofs accepted
```
