class_name WorldAIManager
extends RefCounted
## Local, rule-based decisions for the countries not controlled by the player.
## No external AI service. Central banks of every country already follow
## MonetaryEngine; this manager runs fiscal policy and crisis responses.

const CONSOLIDATION_CATEGORIES := ["administration", "subsidies", "infrastructure", "defense"]
const CONSOLIDATION_LIMIT := 0.02   # share of GDP a government tightens beyond its usual primary balance
const STIMULUS_CATEGORIES := ["infrastructure", "social"]


## Monthly fiscal reaction function. Returns a decision id for logging ("" if none).
static func step_country(c: CountryState) -> String:
	if c.in_default and c.debt_ratio() > 0.5:
		FiscalEngine.restructure_debt(c, 0.3)
		return "restructuring"
	var stress := c.risk_premium - c.reference_risk_premium
	var over := c.debt_ratio() - c.debt_tolerance
	# Austerity is bounded (F10 audit): a government that already tightened by
	# CONSOLIDATION_LIMIT of GDP stops there, and does not tighten in a deep
	# slump at the lower bound of the policy rate. Without this, AI countries
	# kept a surplus 4-6% of GDP above their normal one for decades while the
	# output gap stayed at -4% to -15%.
	var tightened := c.primary_balance_ratio() - c.base_primary_balance_ratio
	var slump_at_bound := c.output_gap < -0.03 and c.policy_rate <= 0.01 and stress < 0.05
	if (stress > 0.02 or over > 0.1 or c.in_default) and tightened < CONSOLIDATION_LIMIT and not (slump_at_bound and not c.in_default):
		for k in CONSOLIDATION_CATEGORIES:
			c.spending[k] = float(c.spending.get(k, 0.0)) * 0.996
		var cons := float(c.tax_rates.get("consumption", 0.0))
		if cons < float(c.base_tax_rates.get("consumption", 0.0)) + 0.03:
			c.tax_rates["consumption"] = cons + 0.0005
		return "consolidation"
	if c.output_gap < -0.03 and stress < 0.01:
		for k in STIMULUS_CATEGORIES:
			var base := float(c.base_spending.get(k, 0.0))
			c.spending[k] = minf(base * 1.3, float(c.spending.get(k, 0.0)) * 1.008)
		return "stimulus"
	# Normal times: policies drift back toward the country's own structure.
	for k in c.spending:
		var b := float(c.base_spending.get(k, c.spending[k]))
		c.spending[k] = float(c.spending[k]) + (b - float(c.spending[k])) * 0.02
	for k in c.tax_rates:
		var b := float(c.base_tax_rates.get(k, c.tax_rates[k]))
		c.tax_rates[k] = float(c.tax_rates[k]) + (b - float(c.tax_rates[k])) * 0.02
	return ""
