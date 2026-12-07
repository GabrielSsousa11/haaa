class_name HealthEducationEngine
extends RefCounted
## Health system (hospitals, clinics, staff, beds, medicines, vaccination,
## emergency care, queues, coverage, epidemics) and education system (daycare,
## schools, universities, technical institutes, teachers, scholarships,
## research, literacy, dropout, quality). Section 16.
## Investments act gradually: staff takes years to train, buildings come from
## infrastructure projects, quality converges slowly.


## Service capacity per person relative to needs (unitless, ~1 = adequate for income level).
static func health_capacity(c: CountryState, h: Dictionary) -> float:
	var pop_k := maxf(c.population / 1000.0, 0.001)
	var doctors := float(h["doctors"]) / pop_k / 2.5
	var nurses := float(h["nurses"]) / pop_k / 6.0
	var beds := float(h["beds"]) / pop_k / 3.0
	var clinics := float(h["clinics"]) / maxf(c.population / 10000.0, 0.001)
	return 0.35 * minf(doctors, 2.0) + 0.25 * minf(nurses, 2.0) + 0.2 * minf(beds, 2.0) + 0.2 * minf(clinics, 2.0)


static func health_coverage(c: CountryState, h: Dictionary) -> float:
	var cap := health_capacity(c, h)
	var money := clampf(float(h["spending_share"]) / 0.08, 0.1, 1.5)
	var access := 0.4 * c.urbanization + 0.6 * (1.0 - c.poverty)
	return clampf(0.15 + 0.5 * (1.0 - exp(-1.5 * cap)) + 0.2 * money * access + 0.1 * float(h["vaccination"]), 0.05, 0.99)


static func education_capacity(c: CountryState, e: Dictionary) -> float:
	var children := maxf(c.population * c.share_young, 1.0)
	var teachers := float(e["teachers"]) / children * 20.0
	var schools := float(e["schools"]) / children * 450.0
	return 0.5 * minf(teachers, 2.0) + 0.3 * minf(schools, 2.0) + 0.2 * clampf(float(e["spending_share"]) / 0.05, 0.1, 2.0)


## Monthly step. spend_ratio_h/e: current health/education budget relative to base.
static func step_month(c: CountryState, rng: SimRng) -> void:
	var h: Dictionary = c.sectors["health"]
	var e: Dictionary = c.sectors["education"]
	var soc: Dictionary = c.sectors["society"].get("effects", {})
	var mods: Dictionary = c.sectors["tech"]["mods"]
	var min_eff := MinistryEngine.efficiency(c, "health")
	var spend_h := PopulationEngine._ratio(c, "health")
	var spend_e := PopulationEngine._ratio(c, "education")
	h["spending_share"] = float(c.base_spending.get("health", 0.05)) * spend_h * 1.4
	e["spending_share"] = float(c.base_spending.get("education", 0.04)) * spend_e * 1.1

	# Staff: hiring follows the budget; training pipelines limit growth (~4%/year max).
	var staff_target := clampf(spend_h, 0.5, 2.0)
	var pop_growth_m := c.pop_growth / 12.0
	for k in ["doctors", "nurses"]:
		var g := clampf((staff_target - 1.0) * 0.004, -0.004, 0.0035) + pop_growth_m
		h[k] = float(h[k]) * (1.0 + g * min_eff)
	h["medicines"] = clampf(float(h["medicines"]) + (clampf(spend_h, 0.4, 1.6) - float(h["medicines"])) * 0.1, 0.2, 1.6)
	h["emergency"] = clampf(float(h["emergency"]) + (clampf(spend_h * float(h["medicines"]), 0.3, 1.6) - float(h["emergency"])) * 0.05, 0.2, 1.6)
	var vacc_target := clampf(float(h["vaccination"]) + 0.02 * (spend_h - 1.0) + 0.05 * float(soc.get("health", 0.0)), 0.2, 0.99)
	h["vaccination"] = float(h["vaccination"]) + (vacc_target - float(h["vaccination"])) * 0.05
	# Beds and hospitals depreciate slowly without maintenance money.
	var decay := 0.0008 * maxf(0.0, 1.0 - spend_h)
	h["beds"] = float(h["beds"]) * (1.0 - decay + pop_growth_m * 0.5)
	# Epidemics fade with vaccination and capacity.
	var epi := float(h["epidemic"])
	if epi > 0.0:
		var resilience := float(mods.get("epidemic_resilience", 0.0))
		h["epidemic"] = maxf(0.0, epi - 0.04 * (0.5 + float(h["vaccination"]) + resilience))
	var cap := health_capacity(c, h)
	var demand := 1.0 + 0.8 * c.share_old + 2.0 * float(h["epidemic"])
	h["queue"] = clampf(demand / maxf(cap / maxf(float(h["base_capacity"]), 0.01), 0.1), 0.3, 5.0)
	var cov := health_coverage(c, h) * (1.0 + float(mods.get("health_coverage", 0.0))) - 0.15 * float(h["epidemic"])
	h["coverage"] = clampf(float(h["coverage"]) + (cov - float(h["coverage"])) * 0.03, 0.03, 0.99)
	h["quality"] = clampf(float(h["coverage"]) / maxf(float(h["base_coverage"]), 0.05) * (1.0 + float(mods.get("health_efficiency", 0.0))), 0.3, 2.0)

	# Education.
	var min_e := MinistryEngine.efficiency(c, "education")
	var t_g := clampf((clampf(spend_e, 0.5, 2.0) - 1.0) * 0.004, -0.004, 0.004) + pop_growth_m * 0.8
	e["teachers"] = float(e["teachers"]) * (1.0 + t_g * min_e)
	var drop_target := clampf(float(e["dropout"]) - 0.01 * (spend_e - 1.0) - 0.02 * float(soc.get("education", 0.0)) + 0.05 * c.poverty * 0.1, 0.005, 0.6)
	e["dropout"] = float(e["dropout"]) + (drop_target - float(e["dropout"])) * 0.02
	var tert_target := clampf(float(e["tertiary"]) + 0.02 * (spend_e - 1.0) + 0.002 * float(e["universities"]) / maxf(c.population / 1e6, 0.01), 0.01, 1.0)
	e["tertiary"] = float(e["tertiary"]) + (tert_target - float(e["tertiary"])) * 0.01
	e["research"] = float(c.sectors["tech"]["rnd_share"])
	var cap_e := education_capacity(c, e) / maxf(float(e["base_capacity"]), 0.01)
	var q_target := clampf(pow(cap_e, 0.5) * (1.0 - 0.5 * (float(e["dropout"]) - 0.1)) * (1.0 + 0.3 * float(soc.get("education", 0.0))), 0.4, 1.8)
	e["quality"] = float(e["quality"]) + (q_target - float(e["quality"])) * 0.01 * min_e
	e["literacy"] = float(c.sectors["society"]["literacy"])

	# Random epidemic outbreaks are handled by the event engine (preconditions use
	# coverage, vaccination and urbanization); nothing random here.
	if rng == null:
		return


## Applies a completed construction project.
static func add_facility(c: CountryState, kind: String, units: float) -> void:
	var h: Dictionary = c.sectors["health"]
	var e: Dictionary = c.sectors["education"]
	match kind:
		"hospital":
			h["hospitals"] = float(h["hospitals"]) + units
			h["beds"] = float(h["beds"]) + units * 200.0
		"clinic":
			h["clinics"] = float(h["clinics"]) + units
		"school":
			e["schools"] = float(e["schools"]) + units
		"daycare":
			e["daycare"] = float(e["daycare"]) + units
		"university":
			e["universities"] = float(e["universities"]) + units
		"technical_institute":
			e["technical"] = float(e["technical"]) + units
