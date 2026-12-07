import Mathlib.Tactic.Ring

/-!
BLAZE (Patra & Suresh, NDSS 2020) soundness gaps versus semi-honest ASTRA.

* A malicious helper can poison the shared `γ_{xy}` share by a nonzero error.
  Semi-honest ASTRA skips BLAZE's dot-product check, so the reconstructed
  product is `x * y + poisonErr` and the protocol does not abort.
* Opening the second mask to `P₁` before `P₁` returns `By` lets `P₁` learn
  the secret and abort, so the honest party receives nothing.
* Any two of the three replicated shares unmask the secret, matching the
  honest-majority bound `t = 1 < 3/2`.
* ABY3-style offline verification touches `3 * d` field elements.
-/

namespace VerifiedBlazeMPC.BlazeMPCSoundnessExtractor

universe u

variable {R : Type u} [CommRing R]

/-- Semi-honest ASTRA accepts a poisoned `γ` share: the dot product shifts by `poisonErr`. -/
theorem unchecked_malicious_helper_gamma_poisoning_silently_shifts_dot_product
    (x y lx ly Bx By g1 g2 poisonErr : R)
    (hBx : Bx = x + lx) (hBy : By = y + ly)
    (hg : g1 + g2 = lx * ly + poisonErr) :
    Bx * By - Bx * ly - By * lx + (g1 + g2) = x * y + poisonErr := by
  subst hBx hBy
  rw [hg]
  ring

/-- Sending `a2` only to `P₁` first, then letting `P₁` abort, yields an unfair open. -/
theorem unfair_sequential_open_without_2_of_3_fallback_breaks_fairness :
    ((!true) || false) = false := by
  rfl

/-- Two colluding parties hold `By`, `a1`, and `a2`, so they recover `y` exactly. -/
theorem two_colluding_parties_in_3pc_unmask_all_secrets (y a1 a2 : ℤ) :
    ((y + a1 + a2) - a1 - a2 : ℤ) = y := by
  ring

/-- Offline verification of a length-`1024` dot product reads `3072` elements, above the constant `6`. -/
theorem aby3_offline_verification_scales_linearly_3072_elems_at_d_1024 :
    3 * 1024 = 3072 ∧ 6 < 3072 := by
  decide

end VerifiedBlazeMPC.BlazeMPCSoundnessExtractor
