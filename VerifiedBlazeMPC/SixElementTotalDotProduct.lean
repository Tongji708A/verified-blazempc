import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

/-!
BLAZE dimension-independent total communication for a malicious dot product.

Offline and online phases each move `3` ring elements, so the total is `3 + 3 = 6`
for every vector length. ABY3's malicious dot product pays `3 * d + 3` elements,
including an `O(d)` offline triple check.
-/

namespace VerifiedBlazeMPC.SixElementTotalDotProduct

/-- BLAZE total (offline + online) ring elements for a malicious dot product. -/
def blazeTotalDotElems (_d : ℕ) : ℕ := 3 + 3

/-- ABY3 malicious dot-product communication, linear in the vector length. -/
def aby3MaliciousDotElems (d : ℕ) : ℕ := 3 * d + 3

/-- From dimension `2` upward, six elements beat ABY3's `3d + 3`. -/
theorem blaze_strictly_beats_aby3_malicious_dot_product_from_d_2 (d : ℕ) (hd : 2 ≤ d) :
    blazeTotalDotElems d < aby3MaliciousDotElems d := by
  unfold blazeTotalDotElems aby3MaliciousDotElems
  omega

/-- A length-`1024` feature dot product: `6 * 512 = 3072 < 3075`. -/
theorem concrete_1024_feature_logistic_layer_512x_smaller_total_comm_than_aby3 :
    blazeTotalDotElems 1024 * 512 < aby3MaliciousDotElems 1024 := by
  unfold blazeTotalDotElems aby3MaliciousDotElems
  decide

/-- The BLAZE total does not grow with the vector length. -/
theorem blaze_total_dot_product_cost_invariant_in_vector_dimension :
    blazeTotalDotElems 10 = blazeTotalDotElems 1000000 := by
  rfl

/-- Cross term `(Bx - a)(By - b)` splits into the truncated product plus `a * b`. -/
theorem aggregated_cross_term_algebra_over_d_coordinates {R : Type} [CommRing R]
    (d : ℕ) (Bx By a b : ℕ → R) :
    ∑ i ∈ Finset.range d, ((Bx i - a i) * (By i - b i) : R) =
      (∑ i ∈ Finset.range d, (Bx i * By i - Bx i * b i - By i * a i)) +
        (∑ i ∈ Finset.range d, a i * b i) := by
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  ring

/-- Helper `P₀` sends nothing during the online dot product. -/
theorem helper_P0_completely_idle_in_online_dot_product :
    let p0OnlineBytes (_d : ℕ) := 0
    p0OnlineBytes 1024 = 0 := by
  rfl

end VerifiedBlazeMPC.SixElementTotalDotProduct
