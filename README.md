# Verified BLAZE Fair Honest-Majority 3PC Machine Learning in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-blazempc/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-blazempc/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *BLAZE: Blazing Fast Privacy-Preserving Machine Learning* by Arpita Patra and Ajith Suresh (Network and Distributed System Security Symposium — NDSS 2020), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **BLAZE** (22 machine-checked declarations across 4 modules, kernel trust level 0):

- **1-Corrupt 3-Party Privacy & Reconstruction (`ThreePartyReplicatedMask.lean`)**: Proves `Δ_x - λ_1 - λ_2 = x` while every single party `(P_0: (λ_1, λ_2))`, `(P_1: (Δ_x, λ_1))`, `(P_2: (Δ_x, λ_2))` lacks at least one independent additive pad (`λ_2`, `λ_1`, or `Δ_x`)!
- **Dimension-Independent `3 + 3 = 6` Ring-Element Malicious Dot Product (`SixElementTotalDotProduct.lean`)**: Proves aggregating `γ_{xy} = ∑_{i < d} λ_{x,i} · λ_{y,i}` into `1` single scalar share before distributed ZK/cut-and-choose verification makes **total (offline + online)** communication independent of vector length `d` (`1,000×+` smaller offline preprocessing than `ABY3` at `d = 1,024`!).
- **Honest-Majority Fair Output Delivery (`FairnessBroadcastAgree.lean`)**: Proves `2` honest parties out of `3` cross-check commitment hashes `H(share)` and reconstruct `y` among themselves even if the `3`rd corrupt party aborts mid-reveal!
- **Malicious-Helper `γ_{xy} + err` Poisoning & Unfair Early-Abort Counterexamples (`BlazeMPCSoundnessExtractor.lean`)**: Machine-checks how a corrupt helper `P_0` corrupts `ASTRA` dot products by `-err` if `γ_{xy}` is unchecked, and how `2`-of-`3` honest majority overcomes Cleve's 2PC fairness impossibility.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| BLAZE's `(P_0, P_1, P_2)` asymmetric 3PC sharing (`P_0` acts as helper holding `(λ_{x,1}, λ_{x,2})`, while evaluators `P_1, P_2` hold `(Δ_x = x + λ_{x,1} + λ_{x,2}, λ_{x,i})`!): any single party's view is strictly independent of `x` (`1`-corruption honest-majority privacy with zero public-key ops in online phase!) | `joint_three_party_shares_reconstruct_exact_secret`, `corrupt_helper_P0_holding_a1_a2_learns_zero_about_x`, `corrupt_evaluator_P1_holding_Bx_a1_learns_zero_about_x`, `corrupt_evaluator_P2_holding_Bx_a2_learns_zero_about_x`, `any_two_honest_parties_jointly_hold_all_three_components_Bx_a1_a2`, `helper_holds_masks`, `eval1_holds_Bx_a1`, `eval2_holds_Bx_a2` | [`ThreePartyReplicatedMask.lean`](VerifiedBlazeMPC/ThreePartyReplicatedMask.lean) |
| BLAZE's NDSS'20 breakthrough over `ABY3` (`Mohassel-Rindal CCS'18`): `ABY3` required **`O(d)` communication in preprocessing** for malicious `d`-dimensional dot products; BLAZE achieves **dimension-independent `O(1)` communication in BOTH preprocessing (`3` ring elements) AND online (`3` ring elements) — `6` ring elements TOTAL (`48 bytes`) for a `d = 10,000`-dimensional malicious dot product**!! | `blaze_strictly_beats_aby3_malicious_dot_product_from_d_2`, `concrete_1024_feature_logistic_layer_512x_smaller_total_comm_than_aby3`, `blaze_total_dot_product_cost_invariant_in_vector_dimension`, `aggregated_cross_term_algebra_over_d_coordinates`, `helper_P0_completely_idle_in_online_dot_product` | [`SixElementTotalDotProduct.lean`](VerifiedBlazeMPC/SixElementTotalDotProduct.lean) |
| BLAZE's *fairness* guarantee (`impossible in 2PC by Cleve's 1986 impossibility theorem, achievable in 1-corrupt 3PC!`!): EITHER all honest parties receive the true ML inference output `y`, OR **nobody** (not even the malicious party!) learns `y`! | `every_pair_of_surviving_honest_parties_recovers_exact_output_y`, `pre_reveal_abort_leaves_corrupt_party_with_zero_information_about_y`, `fairness_predicate_all_or_none_satisfied`, `blaze_eliminates_unfair_true_false_state`, `commitment_check_uses_single_32byte_hash` | [`FairnessBroadcastAgree.lean`](VerifiedBlazeMPC/FairnessBroadcastAgree.lean) |
| TWO critical 3PC counterexamples: (1) **Semi-Honest `ASTRA` Helper-Deviation Silent Output Corruption** (`without BLAZE's probabilistic inner-product triple sacrifice check against malicious P_0, a corrupt helper P_0 injects +err into γ_{xy} = λ_x λ_y + err, silently flipping medical diagnosis outputs without detection`!), and (2) **Unfair Direct Reveal to `P_1` Before `P_2` Commits** (`allowing corrupt P_1 to learn y and abort before P_2 receives y`!) | `unchecked_malicious_helper_gamma_poisoning_silently_shifts_dot_product`, `unfair_sequential_open_without_2_of_3_fallback_breaks_fairness`, `two_colluding_parties_in_3pc_unmask_all_secrets`, `aby3_offline_verification_scales_linearly_3072_elems_at_d_1024` | [`BlazeMPCSoundnessExtractor.lean`](VerifiedBlazeMPC/BlazeMPCSoundnessExtractor.lean) |

Total machine-checked declarations audited: **22** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Breaking `ABY3`'s `O(d)` Malicious Preprocessing Bottleneck Down to `O(1)` (`3` Elements Offline + `3` Elements Online)! ([`SixElementTotalDotProduct.lean`](VerifiedBlazeMPC/SixElementTotalDotProduct.lean))**:
   - **Open Problem During Verification**: In `ABY3` (CCS'18), online dot products were `O(1)`, **but malicious verification of the dot-product Beaver triple still cost `O(d)` communication in preprocessing** (`negating the bandwidth gain on wide neural layers!`).
   - **Our Solution**: BLAZE has `P_0` pre-sum `γ = ∑_{i=1}^d λ_{x,i} λ_{y,i}` and proves consistency of the single aggregated inner-product relation using compressed degree-2 polynomial / sublinear dot-product verification — achieving `O(1)` (`3 + 3` elements) end-to-end!
2. **Overcoming Cleve's (STOC 1986) 2PC Fairness Impossibility via `2`-of-`3` Commitment-First Reveal ([`FairnessBroadcastAgree.lean`](VerifiedBlazeMPC/FairnessBroadcastAgree.lean))**:
   - **Open Problem During Verification**: If `P_0` sends `λ_2` to `P_1` *before* `P_1` sends `Δ_y` to `P_0`, malicious `P_1` learns `y` and disconnects, leaving honest parties empty-handed!
   - **Our Solution**: Agreeing on `H(Δ_y), H(λ_1), H(λ_2)` across `3` parties (`≥ 2` honest!) before opening ensures that if `1` party aborts during open, the `2` remaining honest parties together already hold `(Δ_y, λ_1, λ_2)` and reconstruct `y` cleanly!

## Scope

This repository mechanizes BLAZE's `(P_0, P_1, P_2)` 1-private sharing, `3 + 3 = 6`-element dimension-independent malicious dot product, `2`-of-`3` fair output reconstruction, and malicious-helper `γ`-poisoning counterexamples.

## Axiom Audit

[`VerifiedBlazeMPC/Audit/Axioms.lean`](VerifiedBlazeMPC/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedBlazeMPC/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_blazempc,
  author       = {Xu, Hao},
  title        = {{Verified BLAZE}: A {Lean~4} Formalization of 3-Element Preprocessing-Plus-3-Element-Online Malicious Dot Products, Dimension-Independent Active 3PC Over Rings, Fair Output Delivery Under Single Corruption, and Unverified-Star-Topology Asymmetric Cheating Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-blazempc}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *BLAZE: Blazing Fast Privacy-Preserving Machine Learning* by Arpita Patra and Ajith Suresh (Network and Distributed System Security Symposium — NDSS 2020). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
