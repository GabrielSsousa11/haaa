class_name ProjectionService
extends RefCounted
## "What if" projections shown before the player approves a measure.
## Runs a baseline and an alternative copy of the country for N months, with
## the same world conditions, and reports the difference. Uncertainty comes
## from repeating the comparison under different random shocks.

const METRICS := ["gdp", "inflation", "unemployment", "debt", "primary_balance", "approval"]


static func _snapshot(c: CountryState) -> Dictionary:
	return {
		"gdp": c.real_gdp, "inflation": c.inflation, "unemployment": c.unemployment,
		"debt": c.debt_ratio(), "primary_balance": c.primary_balance_ratio(), "approval": c.approval,
	}


static func _run(w: WorldState, c: CountryState, months: int, rng: SimRng) -> Dictionary:
	var world := w.world.duplicate(true)
	var anchor := SimulationRunner.anchor_rate(w, c)
	for m in months:
		SimulationRunner.step_country_month(c, world, anchor, rng, w.globals, (m % 12) + 1)
		PolicyService.step_programs(c)
		for i in 4:
			PoliticalEngine.step_week(c)
		PoliticalEngine.step_month(c)
	return _snapshot(c)


static func _diff(a: Dictionary, b: Dictionary) -> Dictionary:
	var d := {}
	for k in METRICS:
		if k == "gdp":
			d[k] = b[k] / maxf(a[k], 1e-9) - 1.0
		else:
			d[k] = b[k] - a[k]
	return d


## Returns {months, central: {metric: delta}, low: {...}, high: {...}, fiscal_cost, probability}.
static func project(w: WorldState, country_id: String, changes: Dictionary, months: int = 24, runs: int = 3) -> Dictionary:
	var src := w.country(country_id)
	var base := src.clone()
	var alt := src.clone()
	PolicyService.apply_changes(alt, changes)
	var cost_ratio := FiscalEngine.primary_spending_ratio(alt) - FiscalEngine.primary_spending_ratio(base) \
		- (FiscalEngine.revenue_ratio(alt) - FiscalEngine.revenue_ratio(base))
	var central := _diff(_run(w, base, months, null), _run(w, alt, months, null))
	var low := central.duplicate()
	var high := central.duplicate()
	for r in runs:
		var b2 := src.clone()
		var a2 := src.clone()
		PolicyService.apply_changes(a2, changes)
		var seed_v := w.seed_value * 31 + w.day_index * 7 + r
		var d := _diff(_run(w, b2, months, SimRng.new(seed_v)), _run(w, a2, months, SimRng.new(seed_v + 1000)))
		for k in METRICS:
			low[k] = minf(float(low[k]), float(d[k]))
			high[k] = maxf(float(high[k]), float(d[k]))
	# Model uncertainty: never show a band narrower than 25% of the central effect.
	for k in METRICS:
		var margin := absf(float(central[k])) * 0.25
		low[k] = minf(float(low[k]), float(central[k]) - margin)
		high[k] = maxf(float(high[k]), float(central[k]) + margin)
	return {
		"months": months, "central": central, "low": low, "high": high,
		"fiscal_cost_ratio": cost_ratio,
		"probability": LegislativeEngine.approval_probability(src, changes),
		"decree": LegislativeEngine.uses_decree(src),
	}


## Baseline outlook used by the indicator detail pages: the player's country
## run forward with no new measures (deterministic central path). Read-only:
## works on a clone and changes nothing in the match.
static func baseline(w: WorldState, country_id: String, months: int = 12) -> Dictionary:
	var src := w.country(country_id)
	if src == null:
		return {}
	var c := src.clone()
	var out := _run(w, c, months, null)
	out["policy_rate"] = c.policy_rate
	out["growth"] = c.growth_yoy
	out["gdp_usd"] = c.gdp_usd_bn()
	out["months"] = months
	return out
