class_name PoliticalEngine
extends RefCounted
## Approval, stability, protests, legislative support and elections.
## Rules adapt to each government system: democracies hold elections and can
## impeach; autocracies have no elections but face regime crises when
## stability collapses. Brazilian institutions are not applied elsewhere.

const ELECTORAL_SYSTEMS := ["presidential", "parliamentary", "semi_presidential", "constitutional_monarchy"]


static func social_effort(c: CountryState) -> float:
	var now := 0.0
	var base := 0.0
	for k in ["health", "education", "social", "pensions"]:
		now += float(c.spending.get(k, 0.0))
		base += float(c.base_spending.get(k, 0.0))
	for p in c.programs:
		if str(p.get("category", "")) in ["social", "health", "education"]:
			now += float(p.get("cost_ratio", 0.0))
	return now - base


static func approval_target(c: CountryState) -> float:
	var t := c.approval_base + c.honeymoon + c.approval_modifier
	t -= ModelParams.get_p("approval_unemployment") * (c.unemployment - c.reference_unemployment)
	# Voters punish inflation above what they are used to, and reward disinflation a little.
	var ref := maxf(c.reference_inflation, maxf(0.04, c.inflation_target + 0.01))
	t -= ModelParams.get_p("approval_inflation") * maxf(0.0, c.inflation - ref)
	t += 0.3 * clampf(c.reference_inflation - c.inflation, 0.0, 0.2)
	t += ModelParams.get_p("approval_growth") * clampf(c.growth_yoy - c.potential_growth, -0.05, 0.04)
	t -= ModelParams.get_p("approval_tax") * (c.tax_burden() - c.reference_tax_burden)
	t += ModelParams.get_p("approval_social") * social_effort(c)
	t -= 0.25 * c.protest_level
	if c.in_default:
		t -= 0.08
	# Sector factors (health, security, corruption, promises, crises...), measured
	# as changes since the start so the calibrated starting approval holds.
	var sf := ElectionEngine.sector_factors(c)
	if not sf.is_empty():
		var tot := 0.0
		for k in sf:
			tot += float(sf[k])
		var camp: Dictionary = c.sectors.get("campaign", {})
		if not camp.has("factor_ref"):
			camp["factor_ref"] = tot
		t += tot - float(camp.get("factor_ref", tot))
	return clampf(t, 0.05, 0.95)


## Weekly: approval moves gradually toward its target.
## aprovacao_nova = aprovacao_anterior * persistencia + avaliacao_atual * (1 - persistencia)
static func step_week(c: CountryState) -> void:
	var persistence := 1.0 - ModelParams.get_p("approval_adjust_weekly")
	c.approval = ElectionEngine.smooth(c.approval, approval_target(c), persistence)


## Monthly: stability, protests, legislative support, decays.
static func step_month(c: CountryState) -> void:
	c.reference_inflation += (c.inflation - c.reference_inflation) * 0.03
	c.honeymoon *= 0.92
	c.approval_modifier *= 0.85
	var approval_weight := 0.25 if c.is_autocratic() else 0.5
	var st := c.base_stability + approval_weight * (c.approval - 0.45)
	st -= 0.3 * maxf(0.0, c.gini - 0.45)
	st -= 0.5 * maxf(0.0, c.unemployment - 0.12)
	st -= 0.2 * maxf(0.0, c.inflation - 0.2)
	st -= 0.3 * c.protest_level
	if c.in_default:
		st -= 0.1
	c.stability += (clampf(st, 0.0, 1.0) - c.stability) * 0.06
	var pt := maxf(0.0, 0.38 - c.approval) * 2.0 + maxf(0.0, c.inflation - 0.15) + maxf(0.0, c.unemployment - 0.15)
	c.protest_level += (clampf(pt, 0.0, 1.0) - c.protest_level) * 0.15
	var support_target := c.base_legislative_support + 0.4 * (c.approval - 0.45)
	if c.is_autocratic():
		support_target = 0.9
	c.legislative_support += (clampf(support_target, 0.05, 0.98) - c.legislative_support) * 0.05


static func win_probability(c: CountryState) -> float:
	var x := (c.approval - ModelParams.get_p("election_threshold")) * ModelParams.get_p("election_slope")
	return 1.0 / (1.0 + exp(-x))


## Monthly institutional calendar. Returns an outcome id or "".
## Outcomes: election_won, election_lost, impeached, regime_collapse.
## run_elections=false when ElectionEngine handles the calendar; no_removal
## disables impeachment (fictional lifetime presidency).
static func step_institutions(c: CountryState, rng: SimRng, run_elections: bool = true, no_removal: bool = false) -> String:
	if c.gov_system in ELECTORAL_SYSTEMS and c.term_years > 0:
		if run_elections:
			c.months_to_election -= 1
		if run_elections and c.months_to_election <= 0:
			var won := rng.chance(win_probability(c))
			c.months_to_election = c.term_years * 12
			if won:
				c.honeymoon = 0.04
				c.base_legislative_support = clampf(0.35 + 0.4 * c.approval, 0.3, 0.7)
				return "election_won"
			# A new government takes office (for AI countries the game continues).
			c.approval = 0.5
			c.approval_base = 0.47
			c.honeymoon = 0.06
			c.base_legislative_support = rng.range_f(0.48, 0.6)
			c.legislative_support = c.base_legislative_support
			return "election_lost"
		# Impeachment / no-confidence: deep unpopularity without a legislative base.
		if not no_removal and c.approval < 0.18 and c.legislative_support < 0.33 and rng.chance(0.06):
			return "impeached"
	elif c.is_autocratic():
		if c.stability < 0.12 and c.protest_level > 0.6 and rng.chance(0.08):
			c.stability = 0.35
			c.protest_level = 0.3
			return "regime_collapse"
	return ""
