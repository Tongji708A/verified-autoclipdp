import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith

namespace VerifiedAutoClipDP.StationaryPointCollinearConvergence

/-- The Automatic Clipping denominator `r + gamma` is strictly positive
whenever the gradient norm and the shift are. -/
theorem auto_s_denominator_strictly_positive
    (r gamma : ℝ) (hr : 0 < r) (hg : 0 < gamma) :
    0 < r + gamma := by
  linarith

/-- For a nonzero gradient norm `r` and a positive Automatic Clipping
denominator shift `gamma`, the collinear step scale `r ^ 2 / (r + gamma)`
stays strictly positive, so a positive inner product with the gradient is
preserved as a descent direction. -/
theorem auto_s_preserves_strict_positive_descent_for_nonzero_gradient
    (r gamma : ℝ) (hr : 0 < r) (hg : 0 < gamma) :
    0 < r ^ 2 / (r + gamma) := by
  positivity

/-- The same collinear step scale is strictly smaller than the gradient
norm, so the update stays inside the open ball of radius `r`. -/
theorem auto_s_step_strictly_below_gradient_norm
    (r gamma : ℝ) (hr : 0 < r) (hg : 0 < gamma) :
    r ^ 2 / (r + gamma) < r := by
  have hden : 0 < r + gamma := auto_s_denominator_strictly_positive r gamma hr hg
  rw [div_lt_iff₀ hden]
  nlinarith

end VerifiedAutoClipDP.StationaryPointCollinearConvergence
