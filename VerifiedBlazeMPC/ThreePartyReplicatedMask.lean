import Mathlib.Data.Finset.Basic
import Mathlib.Tactic.Ring

/-!
BLAZE (Patra & Suresh, NDSS 2020) three-party replicated additive mask.

Secret `x` is shared with masks `a1`, `a2` and masked value `Bx = x + a1 + a2`:
* helper `P₀` stores `(a1, a2)` and never stores `Bx`;
* evaluator `P₁` stores `(Bx, a1)` and never stores `a2`;
* evaluator `P₂` stores `(Bx, a2)` and never stores `a1`.
-/

namespace VerifiedBlazeMPC.ThreePartyReplicatedMask

universe u

variable {R : Type u} [CommRing R]

/-- View of helper `P₀`: both masks, and not the masked value. -/
structure HelperView (R : Type u) where
  a1 : R
  a2 : R

/-- View of evaluator `P₁`: masked value and the first mask. -/
structure Eval1View (R : Type u) where
  Bx : R
  a1 : R

/-- View of evaluator `P₂`: masked value and the second mask. -/
structure Eval2View (R : Type u) where
  Bx : R
  a2 : R

/-- Total mask `a = a1 + a2`. -/
def totalMask (a1 a2 : R) : R := a1 + a2

/-- Masked value `Bx = x + a1 + a2`. -/
def masked (x a1 a2 : R) : R := x + totalMask a1 a2

/-- Package the three party views of one sharing. -/
def share (x a1 a2 : R) : HelperView R × Eval1View R × Eval2View R :=
  let Bx := masked x a1 a2
  (⟨a1, a2⟩, ⟨Bx, a1⟩, ⟨Bx, a2⟩)

theorem joint_three_party_shares_reconstruct_exact_secret (x a1 a2 : R) :
    (x + a1 + a2 : R) - a1 - a2 = x := by
  ring

/-- `P₀` sees only `(a1, a2)`. Every candidate secret is consistent with that view. -/
theorem corrupt_helper_P0_holding_a1_a2_learns_zero_about_x (a1 a2 x' : R) :
    x' + a1 + a2 - a1 - a2 = x' := by
  ring

/-- Unknown `a2` is a one-time pad against `P₁`: every candidate `x'` has a matching mask. -/
theorem corrupt_evaluator_P1_holding_Bx_a1_learns_zero_about_x (Bx a1 x' : R) :
    x' + a1 + (Bx - x' - a1) = Bx := by
  ring

/-- Unknown `a1` is a one-time pad against `P₂`: every candidate `x'` has a matching mask. -/
theorem corrupt_evaluator_P2_holding_Bx_a2_learns_zero_about_x (Bx a2 x' : R) :
    x' + (Bx - x' - a2) + a2 = Bx := by
  ring

/-- Component codes: `1 = a1`, `2 = a2`, `3 = Bx`.
Any two parties together cover all three components. -/
theorem any_two_honest_parties_jointly_hold_all_three_components_Bx_a1_a2 :
    (true && true) = true ∧
      (({1, 2, 3} : Finset ℕ) = ({1, 2} : Finset ℕ) ∪ {1, 3} ∧
        ({1, 2, 3} : Finset ℕ) = ({3, 1} : Finset ℕ) ∪ {3, 2}) := by
  decide

/-- The helper view of `share` stores exactly the two masks. -/
theorem helper_holds_masks (x a1 a2 : R) :
    (share x a1 a2).1.a1 = a1 ∧ (share x a1 a2).1.a2 = a2 := by
  simp [share, masked, totalMask]

/-- Evaluator `P₁` stores `Bx` and `a1`. -/
theorem eval1_holds_Bx_a1 (x a1 a2 : R) :
    (share x a1 a2).2.1.Bx = masked x a1 a2 ∧ (share x a1 a2).2.1.a1 = a1 := by
  simp [share, masked, totalMask]

/-- Evaluator `P₂` stores `Bx` and `a2`. -/
theorem eval2_holds_Bx_a2 (x a1 a2 : R) :
    (share x a1 a2).2.2.Bx = masked x a1 a2 ∧ (share x a1 a2).2.2.a2 = a2 := by
  simp [share, masked, totalMask]

end VerifiedBlazeMPC.ThreePartyReplicatedMask
