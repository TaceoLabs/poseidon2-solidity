import Lean.Elab.Tactic.Omega

/-!
# Absence of uint256 overflow in the BLS12-381 Poseidon2 Solidity implementations

This file proves the bounds used by `Poseidon2T2_BLS12_381._perm`,
`Poseidon2T3_BLS12_381._perm`, and `Poseidon2T4_BLS12_381._perm`. Arithmetic
here is `Nat` arithmetic: proving that every intermediate result is below
`uint256Limit` proves that the Yul arithmetic agrees with ordinary
(non-wrapping) arithmetic.

The BLS12-381 scalar field prime is roughly `0.45 * 2^256`, so
`2 * prime < 2^256 < 3 * prime` (`two_prime_lt_uint256`,
`uint256_lt_three_prime`). Unlike BN254, three reduced values cannot be added
with Yul `add`. The BLS12-381 implementations therefore keep one invariant:

  every state lane is `< prime` at every round boundary,

and every Yul `add` (the only wrapping operation they use; there is no `shl`,
`sub`, or `mul`) sums exactly two operands that are each `< prime`.

The invariant holds because:
- the public precondition of `_perm` is that every input lane is `< prime`;
- every S-box output is a `mulmod(_, _, prime)` result, so `< prime`;
- every output of the external and internal linear layers is an
  `addmod(_, _, prime)` result (T4's `ob := t5` and `od := t4` are `addmod`
  results too), so `< prime`. In T2 and T3 these layers are written out inline
  in each round; in T4 they are the Yul helpers `me` and `mi`;
- `_perm` returns the final lanes unchanged, so its outputs are `< prime`.

As in the BN254 proof, this assumes rather than reproves that `mulmod` and
`addmod` produce values below `prime`, and that they compute the exact
(unbounded) sum or product of their 256-bit operands before reducing, which is
their EVM semantics. Every round constant is below `prime`; the lemmas are
parametric in such a constant, so they apply to every round. The lemmas are
matched by hand to the Yul helpers in the Solidity source rather than
mechanically extracted. This proves absence of overflow only, not that the
permutation computes Poseidon2 correctly.
-/

namespace Poseidon2NoOverflowBLS12_381

def prime : Nat :=
  0x73eda753299d7d483339d80809a1d80553bda402fffe5bfeffffffff00000001

def uint256Limit : Nat := 2 ^ 256

theorem two_prime_lt_uint256 : 2 * prime < uint256Limit := by
  decide

/- Documents why the BN254 lazy-reduction scheme cannot be reused: a sum of
   three lanes that are each just below `prime` can wrap. -/
theorem uint256_lt_three_prime : uint256Limit < 3 * prime := by
  decide

/- The single addition shape: two operands that are each below the prime. -/
theorem reducedAdd_safe {x y : Nat} (hx : x < prime) (hy : y < prime) :
    x + y < uint256Limit := by
  have h2 := two_prime_lt_uint256
  omega

/- Round-constant addition, external and internal rounds alike:
     s := pow5(add(s, c), p)
   The lane is `< prime` by the round-boundary invariant. -/
theorem roundConstantAdd_safe {s c : Nat} (hs : s < prime) (hc : c < prime) :
    s + c < uint256Limit :=
  reducedAdd_safe hs hc

/- T2 external layer (inline block, `a, b` = `s0, s1`):
     sum := add(a, b); a := addmod(a, sum); b := addmod(b, sum)
   T2 internal layer (inline block):
     sum := add(a, b); a := addmod(a, sum); b := addmod(add(b, b), sum) -/
theorem t2Layers_safe {a b : Nat} (ha : a < prime) (hb : b < prime) :
    a + b < uint256Limit ∧ b + b < uint256Limit :=
  ⟨reducedAdd_safe ha hb, reducedAdd_safe hb hb⟩

/- T3 external layer (inline block, `a, b, c` = `s0, s1, s2`):
     sum := addmod(add(a, b), c); i := addmod(i, sum)
   T3 internal layer (inline block): the same, except
     c := addmod(add(c, c), sum) -/
theorem t3Layers_safe {a b c : Nat}
    (ha : a < prime) (hb : b < prime) (hc : c < prime) :
    a + b < uint256Limit ∧ c + c < uint256Limit :=
  ⟨reducedAdd_safe ha hb, reducedAdd_safe hc hc⟩

/- T4 external (M4) layer `me(a, b, c, d)`:
     t0 := addmod(a, b); t1 := addmod(c, d)
     t2 := addmod(add(b, b), t1); t3 := addmod(add(d, d), t0)
     t4 := addmod(mulmod(t1, 4), t3); t5 := addmod(mulmod(t0, 4), t2)
     oa := addmod(t3, t5); ob := t5; oc := addmod(t2, t4); od := t4
   The multiplications by 4 use `mulmod` (not `shl`, since `4 * prime`
   exceeds `2^256`), so only `b + b` and `d + d` are raw additions.
   T4 internal layer `mi(a, b, c, d)`:
     sum := addmod(add(a, b), add(c, d)); o_i := addmod(mulmod(i, D_i), sum) -/
theorem t4Layers_safe {a b c d : Nat}
    (ha : a < prime) (hb : b < prime) (hc : c < prime) (hd : d < prime) :
    b + b < uint256Limit ∧ d + d < uint256Limit ∧
    a + b < uint256Limit ∧ c + d < uint256Limit :=
  ⟨reducedAdd_safe hb hb, reducedAdd_safe hd hd,
   reducedAdd_safe ha hb, reducedAdd_safe hc hd⟩

/- `shl(2, t)` would be unsafe for a reduced `t`: this is why the T4 layer
   above multiplies by 4 with `mulmod` instead of a shift. -/
theorem shl2_can_overflow : ∃ t, t < prime ∧ uint256Limit ≤ t * 4 :=
  ⟨prime - 1, by decide, by decide⟩

/- Packages every raw Yul addition in the three BLS12-381 permutations. Each
   applies to every occurrence of its shape (the initial linear layer, all 8
   external rounds, and all 56 internal rounds), because the round-boundary
   invariant re-establishes its hypotheses after every layer. -/
theorem allUncheckedBlockShapes_safe {a b c d k : Nat}
    (ha : a < prime) (hb : b < prime) (hc : c < prime) (hd : d < prime)
    (hk : k < prime) :
    (a + k < uint256Limit) ∧
    (a + b < uint256Limit) ∧
    (b + b < uint256Limit) ∧
    (c + c < uint256Limit) ∧
    (c + d < uint256Limit) ∧
    (d + d < uint256Limit) :=
  ⟨roundConstantAdd_safe ha hk, reducedAdd_safe ha hb, reducedAdd_safe hb hb,
   reducedAdd_safe hc hc, reducedAdd_safe hc hd, reducedAdd_safe hd hd⟩

end Poseidon2NoOverflowBLS12_381
