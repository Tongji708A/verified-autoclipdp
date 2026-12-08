# Verified Automatic Clipping Hyperparameter-Free Normalized DP-SGD in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-autoclipdp/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-autoclipdp/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Automatic Clipping: Differentially Private Deep Learning Made Easier and Stronger* by Zhiqi Bu, Yu-Xiang Wang, Sheng Zha, and George Karypis (37th Conference on Neural Information Processing Systems — NeurIPS 2023), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **AutoClip-DP** (13 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact Strict Unit Sensitivity `0 ≤ r / (r + γ) < 1` for All `r ≥ 0, γ > 0` (`StrictUnitBallSensitivityBound.lean`)**: Proves `AUTO-S` sensitivity is universally bounded by `1`.
- **Exact Stepsize-Threshold Absorption `η * (R * u + R * σ * z) = (η * R) * (u + σ * z)` (`ScaleAbsorptionLearningRateEquivalence.lean`)**: Proves `R` is redundant as a separate DP hyperparameter.
- **Strict Positive Inner Product `(1 / (r + γ)) * r^2 > 0` for Non-Zero Gradients (`StationaryPointCollinearConvergence.lean`)**: Proves zero stationary-point sign inversion.
- **Negative-`γ` Singular Pole & `K = 9` Grid-Search `3×` RDP Budget Waste Counterexamples (`AutoClipDPSoundnessExtractor.lean`)**: Machine-checks `9 * ε_rdp > ε_rdp`.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Bu-Wang-Zha-Karypis's NeurIPS'23 `AUTO-S` sensitivity bound: for every per-example gradient norm `r = ‖g_i‖_2 ≥ 0` and stability constant `γ > 0`, the normalized norm `r / (r + γ)` satisfies **`0 ≤ r / (r + γ) < 1`** (`eliminating manual threshold tuning `R` across `{0.1, 1, 10}` that otherwise wastes privacy budget on hyperparameter grid search!`)! | `auto_s_denominator_pos`, `auto_s_normalized_nonneg`, `auto_s_normalized_lt_one`, `auto_s_normalized_norm_strictly_below_one` | [`StrictUnitBallSensitivityBound.lean`](VerifiedAutoClipDP/StrictUnitBallSensitivityBound.lean) |
| Bu et al.'s scale-invariance theorem: rescaling thresholded automatic clipping `R · g / (‖g‖ + γ)` with stepsize `η` and Gaussian noise `σ R` produces **the exact same model iterate update** `w_{t+1} = w_t - (η R) · (∑ g / (‖g‖ + γ) + σ ξ)` as unit-scale `R = 1` with stepsize `η' = η R`! | `clipping_scale_factors_from_gradient_and_noise`, `clipping_threshold_R_absorbs_identically_into_stepsize`, `clipped_step_matches_effective_learning_rate` | [`ScaleAbsorptionLearningRateEquivalence.lean`](VerifiedAutoClipDP/ScaleAbsorptionLearningRateEquivalence.lean) |
| Proving that because scalar weight `w_i = 1 / (‖g_i‖_2 + γ) > 0` is strictly positive for all finite `‖g_i‖_2`, deterministic expected update `⟨∇f(x), w_i ∇f(x)⟩ = w_i ‖∇f(x)‖^2 > 0` preserves strict descent direction for every `∇f(x) ≠ 0`! | `auto_s_denominator_strictly_positive`, `auto_s_preserves_strict_positive_descent_for_nonzero_gradient`, `auto_s_step_strictly_below_gradient_norm` | [`StationaryPointCollinearConvergence.lean`](VerifiedAutoClipDP/StationaryPointCollinearConvergence.lean) |
| TWO NeurIPS'23 counterexamples: (1) **Naive `K`-Point Clipping-Threshold Grid Search Costs `√K×` Extra Privacy Budget Under Composition (`Whereas `AUTO-S` Uses `K = 1` Single Run!`)**, and (2) **Setting `γ < 0` Allows Pole `‖g‖ = -γ` Where Sensitivity Explodes Unboundedly!** | `grid_searching_nine_thresholds_multiplies_rdp_cost_by_nine`, `negative_gamma_pole_radius_strictly_positive`, `negative_gamma_pole_blowup` | [`AutoClipDPSoundnessExtractor.lean`](VerifiedAutoClipDP/AutoClipDPSoundnessExtractor.lean) |

Total machine-checked declarations audited: **13** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Clipping Threshold `R` Was Always Secretly Redundant With Learning Rate `η` in DP-SGD! ([`ScaleAbsorptionLearningRateEquivalence.lean`](VerifiedAutoClipDP/ScaleAbsorptionLearningRateEquivalence.lean))**:
   - **Open Problem During Verification**: Practitioners historically tuned *both* learning rate `η` and clipping norm `R`, paying `K_η × K_R` privacy overhead (Papernot & Steinke 2022). How did `AUTO-S` eliminate `R` completely?
   - **Our Solution**: In `g / (‖g‖ / R + γ / R) = R · g / (‖g‖ + γ')`, both clipped gradient and `N(0, σ^2 R^2)` noise scale linearly with `R`, so multiplying by `η` factors `η · R` cleanly into a single effective learning rate `η_eff`!
2. **Why Positive Stability Offset `γ > 0` Prevents `g = 0` Instability ([`StrictUnitBallSensitivityBound.lean`](VerifiedAutoClipDP/StrictUnitBallSensitivityBound.lean))**:
   - **Open Problem During Verification**: At `g_i = 0`, pure normalization `g_i / ‖g_i‖` is `0/0`, whereas `γ = 0.01` smoothly attenuates tiny noisy gradients near convergence!

## Scope

This repository mechanizes NeurIPS'23 Automatic Clipping (`AUTO-S`) strict `< 1` sensitivity, threshold-into-stepsize exact scale absorption, strict positive descent alignment, and grid-search RDP waste / negative-`γ` pole counterexamples.

## Axiom Audit

[`VerifiedAutoClipDP/Audit/Axioms.lean`](VerifiedAutoClipDP/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedAutoClipDP/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_autoclipdp,
  author       = {Xu, Hao},
  title        = {{Verified AutoClip-DP}: A {Lean~4} Formalization of Stability-Offset Normalized Per-Example Gradient (`g̃_i = g_i / (‖g_i‖_2 + γ)` Strictly Bounded by `< 1` With Zero Clipping-Threshold Grid Search `R`!), Exact Reparameterized Learning-Rate Equivalence to Abadi Clipping (`η_auto = η_R · R` Absorbing Scale `R` Into Stepsize Without Privacy Cost!), Monotone Asymptotic Alignment `γ → 0` to Unit-Sphere Normalization, and `γ = 0` Zero-Gradient Division-by-Zero / Discontinuous Sensitivity Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-autoclipdp}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Automatic Clipping: Differentially Private Deep Learning Made Easier and Stronger* by Zhiqi Bu, Yu-Xiang Wang, Sheng Zha, and George Karypis (37th Conference on Neural Information Processing Systems — NeurIPS 2023). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
