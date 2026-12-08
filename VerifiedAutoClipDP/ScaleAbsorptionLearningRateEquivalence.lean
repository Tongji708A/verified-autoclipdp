import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

namespace VerifiedAutoClipDP.ScaleAbsorptionLearningRateEquivalence

/-- The clipping threshold multiplies both the normalized gradient and the
noise term, so it factors as a single scale on their sum. -/
theorem clipping_scale_factors_from_gradient_and_noise
    (R g_normed sigma xi : ℝ) :
    R * g_normed + (sigma * R) * xi = R * (g_normed + sigma * xi) := by
  ring

/-- Automatic clipping scales both the normalized gradient and the noise by the
clipping threshold `R`. That common factor factors out of the update and is
absorbed into the effective step size `eta * R`. -/
theorem clipping_threshold_R_absorbs_identically_into_stepsize
    (w eta R g_normed sigma xi : ℝ) :
    w - eta * (R * g_normed + (sigma * R) * xi) =
      w - (eta * R) * (g_normed + sigma * xi) := by
  ring

/-- The two writings of the clipped noisy step differ by zero, so the
absorption into `eta * R` is an identity of real updates. -/
lemma clipped_step_matches_effective_learning_rate
    (w eta R g_normed sigma xi : ℝ) :
    (w - eta * (R * g_normed + (sigma * R) * xi)) -
        (w - (eta * R) * (g_normed + sigma * xi)) = 0 := by
  ring

end VerifiedAutoClipDP.ScaleAbsorptionLearningRateEquivalence
