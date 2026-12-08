import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith

namespace VerifiedAutoClipDP.StrictUnitBallSensitivityBound

/-- The automatic-clipping denominator `r + gamma` is positive whenever the
radius is nonnegative and the noise scale is positive. -/
lemma auto_s_denominator_pos (r gamma : ℝ) (hr : 0 ≤ r) (hg : 0 < gamma) :
    0 < r + gamma := by
  linarith

/-- The normalized factor `r / (r + gamma)` is nonnegative. -/
lemma auto_s_normalized_nonneg (r gamma : ℝ) (hr : 0 ≤ r) (hg : 0 < gamma) :
    0 ≤ r / (r + gamma) :=
  div_nonneg hr (auto_s_denominator_pos r gamma hr hg).le

/-- The normalized factor is strictly below one, so automatic clipping stays
inside the open unit ball of sensitivity. -/
lemma auto_s_normalized_lt_one (r gamma : ℝ) (hr : 0 ≤ r) (hg : 0 < gamma) :
    r / (r + gamma) < 1 := by
  have hpos : 0 < r + gamma := auto_s_denominator_pos r gamma hr hg
  rw [div_lt_one hpos]
  linarith

/-- Automatic clipping maps a nonnegative radius `r` and a positive noise scale
`gamma` to the normalized factor `r / (r + gamma)`, which lies in `[0, 1)`. -/
theorem auto_s_normalized_norm_strictly_below_one
    (r gamma : ℝ) (hr : 0 ≤ r) (hg : 0 < gamma) :
    0 ≤ r / (r + gamma) ∧ r / (r + gamma) < 1 :=
  ⟨auto_s_normalized_nonneg r gamma hr hg, auto_s_normalized_lt_one r gamma hr hg⟩

end VerifiedAutoClipDP.StrictUnitBallSensitivityBound
