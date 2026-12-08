class_name MonetaryEngine
extends RefCounted
## Central bank behaviour: adapted Taylor rule, interest-rate smoothing,
## institutional autonomy, credibility and the lagged monetary stance.


## juros_alvo = juros_reais_neutros + inflacao + a*(inflacao - meta) + b*hiato
static func taylor_target(c: CountryState) -> float:
	var a := ModelParams.get_p("taylor_inflation")
	var b := ModelParams.get_p("taylor_output")
	var pi := c.inflation
	# The inflation response is capped: no central bank sets real rates of
	# hundreds of percent, even in hyperinflation.
	var target := c.neutral_real_rate + pi + minf(a * (pi - c.inflation_target), 0.06) + b * c.output_gap
	return maxf(ModelParams.get_p("rate_floor"), target)


## The player sets the rate directly only where the central bank has little
## autonomy. Otherwise the bank follows its own rule (changing that requires a law).
static func player_controls_rate(c: CountryState) -> bool:
	return c.controls_own_rate() and c.cb_independence < 0.4


## Monthly decision. union_rate is used by members of a currency union and
## by countries using a foreign currency (they import the anchor's rate).
static func step_rate(c: CountryState, union_rate: float) -> void:
	if not c.controls_own_rate():
		c.policy_rate = union_rate
		return
	var target := taylor_target(c)
	if not c.ai_controlled and player_controls_rate(c) and c.player_rate_request >= 0.0:
		target = c.player_rate_request
		c.policy_rate = target
	else:
		var smoothing := ModelParams.get_p("rate_smoothing")
		c.policy_rate += (target - c.policy_rate) * smoothing
	# Central banks move in quarter-point steps.
	c.policy_rate = maxf(0.0, roundf(c.policy_rate * 400.0) / 400.0)


## Monetary stance = lagged real-rate gap. Positive = restrictive.
static func step_stance(c: CountryState) -> void:
	# Real rate perceived by borrowers: deflated by a mix of current and expected
	# inflation (pure ex-ante measures overstate tightness during disinflations).
	var pi_ref := 0.5 * (c.inflation + c.inflation_expected)
	var gap := (1.0 + c.policy_rate) / (1.0 + pi_ref) - 1.0 - c.neutral_real_rate
	# Saturation: beyond a point, tighter money mostly works through prices
	# and credibility, not through ever-deeper recessions.
	gap = clampf(gap, -0.06, 0.08)
	gap -= unconventional_easing(c)
	c.monetary_stance += (gap - c.monetary_stance) * ModelParams.get_p("monetary_lag")


## Quantitative easing and forward guidance at the lower bound (F10 audit).
## When the policy rate cannot fall any further and the economy is in a slump
## or in deflation, central banks add easing through other channels. Without
## it the model had no way out of the deflation spiral at the lower bound:
## deflation raised the real rate, which deepened the slump (53 countries in
## deflation after 30 years). The easing offsets the deflation-driven rise of
## the real rate and half of the slump, bounded to 8 points of stance.
static func unconventional_easing(c: CountryState) -> float:
	if c.policy_rate > 0.0075 or c.in_default:
		return 0.0
	var slump := maxf(0.0, -c.output_gap - 0.01)
	var pi_ref := 0.5 * (c.inflation + c.inflation_expected)
	var below_target := maxf(0.0, c.inflation_target - pi_ref)
	return clampf(0.5 * slump + below_target, 0.0, 0.08)


## Credibility rises with autonomy and a record of inflation near target.
static func step_credibility(c: CountryState) -> void:
	var miss := absf(c.inflation - c.inflation_target)
	var record := 1.0 - clampf(miss * 6.0, 0.0, 1.0)
	var target := 0.25 + 0.45 * c.cb_independence + 0.3 * record
	if c.money_financing > 0.0:
		target -= 0.3
	c.credibility = clampf(c.credibility + (target - c.credibility) * 0.05, 0.05, 0.95)


## Rate of a currency union: Taylor rule on GDP-weighted members' conditions.
static func union_rate(members: Array, current: float) -> float:
	var w_total := 0.0
	var pi := 0.0
	var gap := 0.0
	var target := 0.0
	var neutral := 0.0
	for m in members:
		var c := m as CountryState
		var w := c.nominal_gdp()
		w_total += w
		pi += c.inflation * w
		gap += c.output_gap * w
		target += c.inflation_target * w
		neutral += c.neutral_real_rate * w
	if w_total <= 0.0:
		return current
	pi /= w_total
	gap /= w_total
	target /= w_total
	neutral /= w_total
	var goal := neutral + pi + minf(ModelParams.get_p("taylor_inflation") * (pi - target), 0.06) + ModelParams.get_p("taylor_output") * gap
	var r := current + (maxf(0.0, goal) - current) * ModelParams.get_p("rate_smoothing")
	return maxf(0.0, roundf(r * 400.0) / 400.0)
