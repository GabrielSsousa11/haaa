class_name SectorRunner
extends RefCounted
## Runs the sector modules of one country for one month and couples them to
## the macro model through a few explicit channels:
##   sector_spending_ratio  -> primary spending (programs, projects, subsidies...)
##   sector_revenue_ratio   -> revenue (royalties, carbon tax, SOE dividends)
##   demand_shock           -> output gap (shortages, terms of trade, transfers)
##   supply_shock           -> inflation (energy, food, input shortages)
##   sector_potential_adj   -> potential growth (energy security, digital)
## The same function runs on cloned states for projections: it never writes to
## world-level data.

const DEMAND_SHOCK_DECAY := 0.2   # EconomyEngine fades demand_shock by 0.8 per month
const SUPPLY_SHOCK_DECAY := 0.15  # EconomyEngine fades supply_shock by 0.85 per month


static func step_country(c: CountryState, g: Dictionary, rng: SimRng, month_of_year: int, options: Dictionary) -> Dictionary:
	if c.sectors.is_empty() or g.is_empty():
		return {}
	var prev_price := float(c.sectors["meta"].get("last_price_level", c.price_level))
	c.sectors["meta"]["last_price_level"] = c.price_level
	var spending := 0.0
	var revenue := 0.0
	var demand := 0.0
	var supply := 0.0
	var events: Array = []

	var en := EnergyEngine.step_month(c, g, rng)
	spending += float(en["spending"])
	demand += float(en["demand"])
	supply += float(en["supply_shock"])
	if en.get("spending", 0.0) != null and bool(c.sectors["energy"].get("blackout", false)):
		events.append("blackout")

	var ind := IndustryEngine.step_month(c, g)
	spending += float(ind["spending"])
	revenue += float(ind["revenue"])
	demand += float(ind["demand"])
	supply += float(ind["supply_shock"])

	var rs := ResourceMarket.step_country(c, g, rng, month_of_year)
	revenue += float(rs["revenue"])
	demand += float(rs["demand"])
	supply += float(rs["supply_shock"])
	for rid in c.sectors["resources"]:
		var r: Dictionary = c.sectors["resources"][rid]
		if r.has("discovery"):
			events.append("discovery:" + str(rid))
			r.erase("discovery")

	var soc := SocietyEngine.step_month(c, prev_price)
	spending += float(soc["spending"])
	demand += float(soc["demand"])

	HealthEducationEngine.step_month(c, rng)

	var inf := InfrastructureEngine.step_month(c, g, rng, bool(options.get("instant_construction", false)))
	spending += float(inf["spending"])
	for p in inf["done"]:
		events.append("project_done:" + str(p["type"]) + ":" + str(p["id"]))
	# WORLD PROJECTS: megaprojects (only countries that started one).
	var mega := MegaprojectEngine.step_country(c, g, rng)
	spending += float(mega["spending"])
	events.append_array(mega["events"])

	var mil := MilitaryEngine.step_month(c, g)
	spending += float(mil["spending"])

	var sec := SecurityEngine.step_month(c)
	spending += float(sec["spending"])

	for t in TechEngine.step_month(c, rng):
		events.append("tech_done:" + str(t))

	var env := EnvironmentEngine.step_month(c)
	spending += float(env["spending"])
	revenue += float(env["revenue"])
	supply += float(env["supply_shock"])

	for m in MinistryEngine.step_month(c, rng):
		events.append("minister_" + str(m["kind"]) + ":" + str(m["area"]))

	c.sector_spending_ratio = clampf(spending, 0.0, 0.4)
	c.sector_revenue_ratio = clampf(revenue, -0.05, 0.2)
	c.demand_shock += clampf(demand, -0.3, 0.1) * DEMAND_SHOCK_DECAY
	c.supply_shock += clampf(supply, -0.02, 0.05) * SUPPLY_SHOCK_DECAY
	var digital := float(c.sectors["infra"]["components"]["digital"])
	c.sector_potential_adj = -0.03 * c.energy_shortage + 0.004 * (digital - 1.0)
	return {"events": events}


static func step_year(c: CountryState) -> void:
	if c.sectors.is_empty():
		return
	SocietyEngine.step_year(c)


## World-level markets and relations after all countries moved this month.
static func step_world(w: WorldState) -> Array:
	if w.globals.is_empty() or not w.globals.has("market"):
		return []
	ResourceMarket.step_world(w)
	IndustryEngine.step_world(w)
	EnvironmentEngine.step_world(w)
	DiplomacyEngine.step_world(w)
	return ConflictEngine.step_world(w)
