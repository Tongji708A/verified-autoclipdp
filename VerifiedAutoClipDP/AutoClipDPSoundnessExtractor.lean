import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith

namespace VerifiedAutoClipDP.AutoClipDPSoundnessExtractor

/-- A nine-point threshold grid search charges the RDP budget once per candidate,
so the cumulative cost is strictly larger than a single threshold query. -/
theorem grid_searching_nine_thresholds_multiplies_rdp_cost_by_nine
    (eps_rdp : ℝ) (he : 0 < eps_rdp) : eps_rdp < 9 * eps_rdp := by
  linarith

/-- The pole radius of a negative noise scale is strictly positive. -/
lemma negative_gamma_pole_radius_strictly_positive (gamma : ℝ) (hg : gamma < 0) :
    0 < -gamma := by
  linarith

/-- A negative noise scale `γ` places a pole on the nonnegative radius axis:
the automatic-clipping denominator `r + γ` vanishes at `r = -γ > 0`. -/
theorem negative_gamma_pole_blowup (gamma : ℝ) (hg : gamma < 0) :
    ∃ r : ℝ, 0 < r ∧ r + gamma = 0 := by
  refine ⟨-gamma, negative_gamma_pole_radius_strictly_positive gamma hg, ?_⟩
  linarith

end VerifiedAutoClipDP.AutoClipDPSoundnessExtractor
