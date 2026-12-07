class_name PopulationEngine
extends RefCounted
## Demography and slow-moving social indicators (yearly), plus the monthly
## accumulation of human capital, health and infrastructure from spending.


static func _ratio(c: CountryState, key: String) -> float:
	var base := float(c.base_spending.get(key, 0.0))
	if base <= 1e-6:
		return 1.0
	return float(c.spending.get(key, 0.0)) / base


## Stocks that respond to spending with long lags (monthly, small steps).
static func step_month(c: CountryState) -> void:
	# Institutional efficiency relative to the start (corruption, state capacity).
	var eff := (0.6 + 0.4 * clampf(c.stability, 0.0, 1.0)) / (0.6 + 0.4 * c.base_stability)
	# Each stock converges to a target set by sustained spending (diminishing returns).
	var edu_q := float(c.sectors.get("education", {}).get("quality", 1.0))
	var health_q := float(c.sectors.get("health", {}).get("quality", 1.0))
	var hc_target := pow(_ratio(c, "education") * eff, 0.3) * pow(edu_q, 0.5) + _program_boost(c, "education")
	c.human_capital += (hc_target - c.human_capital) * 0.004
	var health_target := pow(_ratio(c, "health"), 0.2) * pow(health_q, 0.6) + _program_boost(c, "health")
	c.health_index += (health_target - c.health_index) * 0.01
	var infra_target := pow(_ratio(c, "infrastructure") * (c.investment_rate / maxf(c.base_investment_rate, 1e-6)), 0.35) \
		+ _program_boost(c, "infrastructure")
	c.infrastructure += (infra_target - c.infrastructure) * 0.006
	var mil_target := c.nominal_gdp() / c.fx * float(c.spending.get("defense", 0.0)) * (1.0 + _program_boost(c, "defense"))
	c.military_strength += (mil_target - c.military_strength) * 0.02


## Extra target from active policy programs of a category (sqrt: diminishing returns).
static func _program_boost(c: CountryState, category: String) -> float:
	var total := 0.0
	for p in c.programs:
		if str(p.get("category", "")) == category:
			total += float(p.get("cost_ratio", 0.0)) * float(p.get("scope_factor", 1.0))
	return 0.6 * sqrt(maxf(total, 0.0))


static func step_year(c: CountryState) -> void:
	# Population: growth converges slowly toward a development-dependent level.
	var target_growth := 0.035 - 0.04 * c.hdi
	c.pop_growth += (target_growth - c.pop_growth) * 0.05
	c.population *= 1.0 + c.pop_growth
	c.share_old = clampf(c.share_old + 0.003 * c.hdi - 0.001, 0.01, 0.45)
	c.share_young = clampf(c.share_young - 0.003 * c.hdi + 0.0005, 0.08, 0.55)
	c.urbanization = clampf(c.urbanization + 0.004 * (1.0 - c.urbanization), 0.05, 1.0)

	# Health and education outcomes.
	var le_before := c.life_expectancy
	var sch_before := c.schooling_years
	var le_gain := 0.12 * (1.0 - c.hdi) + 0.6 * (c.health_index - 1.0)
	c.life_expectancy = clampf(c.life_expectancy + le_gain, 40.0, 88.0)
	var sch_gain := 0.04 * (1.0 - c.hdi) + 0.4 * (c.human_capital - 1.0)
	c.schooling_years = clampf(c.schooling_years + sch_gain, 0.5, 15.0)

	# Income per capita growth for HDI, poverty and inequality.
	var pc_growth := c.growth_yoy - c.pop_growth
	var social := _ratio(c, "social") - 1.0
	var d_life := (c.life_expectancy - le_before) / 65.0
	var d_edu := (c.schooling_years - sch_before) / 15.0
	var d_inc := log(maxf(1.0 + pc_growth, 0.5)) / log(750.0)
	c.hdi = clampf(c.hdi + (d_life + d_edu + d_inc) / 3.0, 0.2, 0.99)

	var gini_change := -0.006 * social - 0.01 * (float(c.tax_rates.get("income", 0.0)) - float(c.base_tax_rates.get("income", 0.0))) \
		+ 0.004 * maxf(0.0, c.inflation - 0.1) + 0.002 * maxf(0.0, c.unemployment - c.reference_unemployment) * 10.0
	gini_change -= 0.01 * _program_boost(c, "social")
	c.gini = clampf(c.gini + gini_change, 0.2, 0.7)
	var poverty_factor := 1.0 - 1.2 * pc_growth - 0.15 * social - 0.3 * _program_boost(c, "social") \
		+ 0.5 * maxf(0.0, c.inflation - 0.15) + 1.5 * maxf(0.0, c.unemployment - c.reference_unemployment)
	c.poverty = clampf(c.poverty * clampf(poverty_factor, 0.7, 1.4), 0.001, 0.9)

	# Emissions: activity, technology trend and environmental policy.
	var env := _ratio(c, "environment") - 1.0 + _program_boost(c, "environmental")
	if c.sectors.is_empty():  # with sectors, EnvironmentEngine computes emissions bottom-up
		c.co2_per_capita = maxf(0.05, c.co2_per_capita * (1.0 + 0.5 * pc_growth - 0.015 - 0.05 * env))
	c.electricity_access = clampf(c.electricity_access + 0.01 * (c.infrastructure - 0.9), 0.0, 1.0)
