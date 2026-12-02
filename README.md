# verifyThis

Claude Code skills that turn requirements or existing code into Lean 4 models
and machine-checked proofs.

| Skill | Input | Output |
|-------|-------|--------|
| `lean-from-requirement` | System requirement for a function/module | Lean implementation + spec theorems, checked with `lake build` |
| `lean-verify-code` | Code in C/C++/Rust/Go/Python/Java/JS/... | Lean model + proofs against the *intended* behavior; bugs surfaced as counterexamples |

Skills live in `.claude/skills/`. Requires Lean 4 + Lake (install via [elan](https://github.com/leanprover/elan)).

Inspiration: Kim Morrison's `lean-zip` (zlib in Lean with a proved round trip).
