class_name IndicatorCatalog
extends RefCounted
## Indicators that goals (WORLD CABINET 9.6, WORLD AGENDA 10.3) and the legacy
## evaluation (WORLD LEGACY 11.4) can follow. Every value is read from the
## existing simulation state: nothing is computed twice or stored again.
##
## Fields of SPEC rows:
##   cat    agenda category (10.3)
##   area   ministry that answers for it (MinistryEngine.MINISTRIES) or ""
##   unit   rate   share/percentage: shown in %, changes in p.p.
##          level  quantity: shown as an index (start = 100), changes in %
##          index  model index around 1.0, shown with two decimals
##          gini   0..1 coefficient, shown with three decimals
##          count  whole number
##   dir    +1 higher is better, -1 lower is better
##   scale  plausible improvement in one year (same unit as the value; for
##          "level", a relative change). Used for feasibility and legacy.

const CATEGORIES := ["economy", "fiscal", "society", "industry", "infrastructure", "diplomacy", "technology", "politics"]

const SPEC := {
	# Economy
	"growth": {"cat": "economy", "area": "economy", "unit": "rate", "dir": 1, "scale": 0.015},
	"inflation": {"cat": "economy", "area": "economy", "unit": "rate", "dir": -1, "scale": 0.02},
	"unemployment": {"cat": "economy", "area": "economy", "unit": "rate", "dir": -1, "scale": 0.01},
	"private_investment": {"cat": "economy", "area": "industry", "unit": "rate", "dir": 1, "scale": 0.008},
	"productivity": {"cat": "economy", "area": "economy", "unit": "level", "dir": 1, "scale": 0.015},
	# Fiscal responsibility
	"debt": {"cat": "fiscal", "area": "economy", "unit": "rate", "dir": -1, "scale": 0.025},
	"primary": {"cat": "fiscal", "area": "economy", "unit": "rate", "dir": 1, "scale": 0.01},
	"nominal": {"cat": "fiscal", "area": "economy", "unit": "rate", "dir": 1, "scale": 0.01},
	"spending_efficiency": {"cat": "fiscal", "area": "economy", "unit": "index", "dir": 1, "scale": 0.04},
	# Society
	"poverty": {"cat": "society", "area": "social", "unit": "rate", "dir": -1, "scale": 0.01},
	"inequality": {"cat": "society", "area": "social", "unit": "gini", "dir": -1, "scale": 0.005},
	"education_quality": {"cat": "society", "area": "education", "unit": "index", "dir": 1, "scale": 0.03},
	"dropout": {"cat": "society", "area": "education", "unit": "rate", "dir": -1, "scale": 0.008},
	"health_coverage": {"cat": "society", "area": "health", "unit": "rate", "dir": 1, "scale": 0.02},
	"health_queue": {"cat": "society", "area": "health", "unit": "index", "dir": -1, "scale": 0.08},
	"housing": {"cat": "society", "area": "social", "unit": "rate", "dir": 1, "scale": 0.01},
	# Industry
	"industry_output": {"cat": "industry", "area": "industry", "unit": "level", "dir": 1, "scale": 0.03},
	"industry_capacity": {"cat": "industry", "area": "industry", "unit": "level", "dir": 1, "scale": 0.03},
	"exports": {"cat": "industry", "area": "foreign", "unit": "level", "dir": 1, "scale": 0.04},
	"fdi": {"cat": "industry", "area": "industry", "unit": "count", "dir": 1, "scale": 1.0},
	# Infrastructure
	"transport": {"cat": "infrastructure", "area": "infrastructure", "unit": "index", "dir": 1, "scale": 0.03},
	"energy_capacity": {"cat": "infrastructure", "area": "energy", "unit": "level", "dir": 1, "scale": 0.03},
	"hospitals": {"cat": "infrastructure", "area": "health", "unit": "level", "dir": 1, "scale": 0.02},
	"ports": {"cat": "infrastructure", "area": "infrastructure", "unit": "index", "dir": 1, "scale": 0.03},
	"sanitation": {"cat": "infrastructure", "area": "infrastructure", "unit": "index", "dir": 1, "scale": 0.03},
	"energy_dependency": {"cat": "infrastructure", "area": "energy", "unit": "rate", "dir": -1, "scale": 0.02},
	# Diplomacy
	"treaties": {"cat": "diplomacy", "area": "foreign", "unit": "count", "dir": 1, "scale": 1.0},
	"market_access": {"cat": "diplomacy", "area": "foreign", "unit": "index", "dir": 1, "scale": 0.02},
	"organizations": {"cat": "diplomacy", "area": "foreign", "unit": "count", "dir": 1, "scale": 0.5},
	# Technology
	"research": {"cat": "technology", "area": "science", "unit": "rate", "dir": 1, "scale": 0.001},
	"tech_level": {"cat": "technology", "area": "science", "unit": "index", "dir": 1, "scale": 0.02},
	"science_capacity": {"cat": "technology", "area": "science", "unit": "count", "dir": 1, "scale": 1.0},
	# Politics and others
	"approval": {"cat": "politics", "area": "", "unit": "rate", "dir": 1, "scale": 0.04},
	"crime": {"cat": "politics", "area": "justice", "unit": "index", "dir": -1, "scale": 0.02},
	"emissions": {"cat": "politics", "area": "environment", "unit": "level", "dir": -1, "scale": 0.02},
	"military_power": {"cat": "politics", "area": "defense", "unit": "level", "dir": 1, "scale": 0.03},
}


static func has(id: String) -> bool:
	return SPEC.has(id)


static func spec(id: String) -> Dictionary:
	return SPEC.get(id, {})


static func of_category(cat: String) -> Array:
	return SPEC.keys().filter(func(k: String) -> bool: return str(SPEC[k]["cat"]) == cat)


static func of_area(area: String) -> Array:
	return SPEC.keys().filter(func(k: String) -> bool: return str(SPEC[k]["area"]) == area)


static func dir(id: String) -> int:
	return int(SPEC.get(id, {}).get("dir", 1))


static func unit(id: String) -> String:
	return str(SPEC.get(id, {}).get("unit", "rate"))


## Plausible improvement in one year in the indicator's own unit (a "level"
## scale is relative, so it is multiplied by the reference value).
static func yearly_scale(id: String, reference: float) -> float:
	var s := float(SPEC.get(id, {}).get("scale", 0.01))
	if unit(id) == "level":
		return s * maxf(absf(reference), 1e-9)
	return s


static func _sector(c: CountryState, s: String) -> Dictionary:
	return c.sectors.get(s, {})


## Current value of an indicator for a country (NAN when the country has no
## data for it).
static func value(c: CountryState, g: Dictionary, id: String) -> float:
	match id:
		"growth":
			return c.growth_yoy
		"inflation":
			return c.inflation
		"unemployment":
			return c.unemployment
		"private_investment":
			return c.investment_rate
		"productivity":
			var lf := float(_sector(c, "society").get("labour_force", 0.0))
			return c.real_gdp / maxf(lf, 1.0) * 1e6 if lf > 0.0 else c.real_gdp / maxf(c.population, 1.0) * 1e6
		"debt":
			return c.debt_ratio()
		"primary":
			return c.primary_balance_ratio()
		"nominal":
			return c.nominal_balance_ratio()
		"spending_efficiency":
			var t := 0.0
			for a in MinistryEngine.MINISTRIES:
				t += MinistryEngine.efficiency(c, a)
			return t / float(MinistryEngine.MINISTRIES.size())
		"poverty":
			return c.poverty
		"inequality":
			return c.gini
		"education_quality":
			return float(_sector(c, "education").get("quality", NAN))
		"dropout":
			return float(_sector(c, "education").get("dropout", NAN))
		"health_coverage":
			return float(_sector(c, "health").get("coverage", NAN))
		"health_queue":
			return float(_sector(c, "health").get("queue", NAN))
		"housing":
			return float(_sector(c, "society").get("housing_quality", NAN))
		"industry_output", "industry_capacity":
			var ind: Dictionary = _sector(c, "industry")
			if ind.is_empty():
				return NAN
			var tot := 0.0
			for iid in ind:
				if ind[iid] is Dictionary:
					tot += float(ind[iid].get("output" if id == "industry_output" else "cap", 0.0))
			return tot
		"exports":
			return c.exports / maxf(c.price_level, 1e-6)
		"fdi":
			# Foreign investments accepted by the country (WORLD BUSINESS contracts).
			var n_fdi := 0
			for k in g.get("biz", {}).get("contracts", []):
				if str(k.get("country", "")) == c.id:
					n_fdi += 1
			return float(n_fdi)
		"transport", "ports", "sanitation":
			var comp: String = {"transport": "transport", "ports": "trade", "sanitation": "water"}[id]
			return float(_sector(c, "infra").get("components", {}).get(comp, NAN))
		"energy_capacity":
			var e: Dictionary = _sector(c, "energy")
			if e.is_empty():
				return NAN
			var gw := 0.0
			for src in e.get("sources", {}):
				gw += float(e["sources"][src].get("gw", 0.0))
			return gw
		"hospitals":
			return float(_sector(c, "health").get("hospitals", NAN))
		"energy_dependency":
			if not (c.sectors.has("energy") and c.sectors.has("resources")):
				return NAN
			return float(ForecastEngine.metrics(c, g)["energy_dependency"])
		"treaties":
			var n := 0
			for t in g.get("diplomacy", {}).get("treaties", []):
				if c.id in t.get("members", []):
					n += 1
			return float(n)
		"market_access":
			return DiplomacyEngine.market_access(c, g)
		"organizations":
			return float(c.organizations.size())
		"research":
			return float(_sector(c, "tech").get("rnd_share", NAN))
		"tech_level":
			return float(_sector(c, "tech").get("level", NAN))
		"science_capacity":
			var inst: Dictionary = _sector(c, "tech").get("institutions", {})
			if inst.is_empty():
				return NAN
			var s := 0.0
			for k in inst:
				s += float(inst[k])
			return s
		"approval":
			return c.approval
		"crime":
			return float(_sector(c, "security").get("crime", NAN))
		"emissions":
			return float(_sector(c, "environment").get("emissions_mt", NAN))
		"military_power":
			return float(_sector(c, "military").get("power", NAN))
	return NAN


## Normalised improvement (11.4): direction × change / scale, passed through
## tanh so scores cannot explode. `years` stretches the reference scale.
static func normalized_change(id: String, start: float, now: float, years: float) -> float:
	if is_nan(start) or is_nan(now):
		return 0.0
	var sc := yearly_scale(id, start) * maxf(years, 0.25)
	if unit(id) == "count":
		sc = maxf(sc, 1.0)
	return tanh(float(dir(id)) * (now - start) / maxf(sc, 1e-12))
