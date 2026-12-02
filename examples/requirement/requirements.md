# SYS-ADD-01: Saturating 8-bit addition (input to /lean-from-requirement)

The audio gain stage shall add two 8-bit unsigned sample values `a` and `b`.

- **R1** If the mathematical sum `a + b` fits in 8 bits (<= 255), the result shall equal the sum.
- **R2** If the sum exceeds 255, the result shall be 255 (saturate, never wrap around).
- **R3** The result shall not depend on operand order.
- **R4** The result shall never be smaller than either operand.
- **R5** Adding 0 shall return the other operand unchanged.
- **R6** The function shall be total and constant-time (no loops, no data-dependent branching on a platform that offers it). *Not formalized: timing is outside Lean's model.*

Ambiguities and choices: "8-bit unsigned" modeled as `BitVec 8`; "sum" is the unbounded `Nat` sum.
