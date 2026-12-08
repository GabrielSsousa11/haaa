class_name MegaprojectEngine
extends RefCounted
## WORLD PROJECTS: national megaprojects (section 7).
##
## A megaproject is a long programme on top of the existing infrastructure
## system. It does not replace InfrastructureEngine and does not create a tender
## system: it reuses its unit costs (InfrastructureEngine.unit_cost), its price
## levels, the infrastructure stock formula and the same channels a finished
## facility already feeds (energy capacity, industry capacity, hospitals,
## universities, research institutions, infrastructure components).
##
## Life cycle (7.3): proposed -> study -> awaiting -> approved -> planning ->
## construction -> partial (networks) -> done, plus suspended and cancelled.
## Eight stages (7.4), each with cost share, time share, inputs, prerequisites
## and risks. Monthly physical progress (7.5):
##   progress = planned_pace * admin_efficiency * financial_availability
##              * input_availability * execution_capacity
## limited to the current stage; nothing finishes because a date passed.
## Monthly cost (7.6):
##   cost = base * f_inflation * f_inputs * f_fx * f_complexity * f_delay
## f_inflation applies domestic CPI to the domestic share only; f_fx applies
## the exchange rate to the imported share only; f_inputs uses the *relative*
## price of construction commodities, so general inflation is never counted
## twice. Every excess over base is recorded with its cause.
##
## Money: base costs are USD bn of the approval date, converted to local
## currency at that date (lcu0). Spending enters the fiscal accounts through
## SectorRunner.sector_spending_ratio, only when work is done (7.7): commitments
## are reported separately and never booked as spending.
##
## Benefits (7.8) reach the economy only through the existing channels, in
## proportion to the operational capital:
##   effective_benefit = potential * operational_capacity * utilisation * efficiency
## is the *reported* social benefit used for the economic NPV; it is not added
## to GDP a second time. Maintenance (7.9):
##   operational = previous * (1 - depreciation) + replacement
## with replacement paid by maintenance; less maintenance means less capacity,
## and the delivered capacity is withdrawn from the same channels.
##
## State lives in CountryState.sectors["mega"], so it is saved with the country,
## survives across sessions and is copied by projections (WORLD FORECAST).

const DATA_PATH := "res://data/projects/megaprojects.json"
const STATES := ["proposed", "study", "awaiting", "approved", "planning", "construction", "suspended", "partial", "done", "cancelled"]
const ACTIVE := ["study", "approved", "planning", "construction", "partial"]
const CATEGORIES := ["transport", "energy", "industry", "science", "social"]
## Stage: id, cost share, time share, input weight, import weight, risks.
const STAGES := [
	["feasibility", 0.02, 0.06, 0.0, 0.3, ["study_revision"]],
	["planning", 0.03, 0.08, 0.0, 0.3, ["design_changes"]],
	["preparation", 0.05, 0.08, 0.3, 0.5, ["licensing", "land"]],
	["initial", 0.20, 0.20, 1.0, 0.8, ["geology", "weather"]],
	["main", 0.45, 0.32, 1.0, 1.0, ["inputs", "labour", "contractor"]],
	["systems", 0.15, 0.12, 0.6, 1.6, ["equipment_delivery", "fx"]],
	["testing", 0.05, 0.07, 0.1, 1.0, ["technical_failure"]],
	["operation", 0.05, 0.07, 0.0, 0.5, ["ramp_up"]],
]
## First stage where a phased project starts operating.
const PHASED_FROM := 4
const FUNDING := ["budget", "debt", "private", "mixed", "international", "soe"]
const PUBLIC_SHARE := {"budget": 1.0, "debt": 1.0, "private": 0.0, "mixed": 0.5, "international": 1.0, "soe": 1.0}
const PACE := {"slow": 0.75, "normal": 1.0, "fast": 1.3}
const PACE_COST := {"slow": 0.98, "normal": 1.0, "fast": 1.08}
const SCALES := [0.5, 1.0, 1.5, 2.0]
const SOCIAL_DISCOUNT := 0.06
const HORIZON_YEARS := 30
const REF_GDP := 2000.0
const MAX_ACTIVE := 12
## Share of the effective benefit that becomes taxable income (fiscal return).
const TAX_PASS := 0.35
## Commodities behind construction inputs (relative price factor).
const INPUT_COMMODITIES := ["iron_ore", "copper", "coal"]
## Countries without sea access (ports need a coast).
const LANDLOCKED := ["AFG", "AND", "ARM", "AUT", "AZE", "BDI", "BFA", "BLR", "BOL", "BTN", "BWA", "CAF", "CHE", "CZE", "ETH",
	"HUN", "KAZ", "KGZ", "LAO", "LIE", "LSO", "LUX", "MDA", "MKD", "MLI", "MNG", "MWI", "NER", "NPL", "PRY", "RWA", "SMR",
	"SRB", "SSD", "SVK", "SWZ", "TCD", "TJK", "TKM", "UGA", "UZB", "VAT", "XKX", "ZMB", "ZWE"]
## Rough cost of saving 1 TWh/year of electricity through efficiency (USD bn).
const EFFICIENCY_COST := 0.3

static var _data: Dictionary = {}


# --- Catalog -----------------------------------------------------------------------------------
static func data() -> Dictionary:
	if _data.is_empty():
		var f := FileAccess.open(DATA_PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				_data = parsed
	return _data


static func templates() -> Dictionary:
	return data().get("templates", {})


static func template(tid: String) -> Dictionary:
	return templates().get(tid, {})


static func templates_of(cat: String) -> Array:
	var out: Array = []
	for tid in templates():
		if str(templates()[tid]["cat"]) == cat:
			out.append(tid)
	return out


# --- State -------------------------------------------------------------------------------------
static func state(c: CountryState, create: bool = false) -> Dictionary:
	if not c.sectors.has("mega"):
		if not create:
			return {}
		c.sectors["mega"] = {"next": 1, "projects": {}, "order": [], "month": 0}
	return c.sectors["mega"]


static func projects(c: CountryState, statuses: Array = []) -> Array:
	var st := state(c)
	var out: Array = []
	for id in st.get("order", []):
		var p: Dictionary = st["projects"][id]
		if statuses.is_empty() or str(p["status"]) in statuses:
			out.append(p)
	return out


static func project(c: CountryState, id: String) -> Dictionary:
	return state(c).get("projects", {}).get(id, {})


static func find(w: WorldState, id: String) -> Dictionary:
	var c := w.country(w.player_id)
	return project(c, id) if c != null else {}


# --- Size, cost and deliverables -----------------------------------------------------------------
static func size_factor(c: CountryState) -> float:
	return clampf(pow(maxf(c.gdp_usd_bn(), 1.0) / REF_GDP, 0.7), 0.03, 4.0)


static func base_cost(c: CountryState, tid: String, scale: float) -> float:
	var t := template(tid)
	return float(t.get("cost", 0.0)) * size_factor(c) * float(InfrastructureEngine.PRICE_LEVEL.get(c.income_group, 1.0)) * scale


static func planned_months(tid: String, scale: float) -> int:
	return maxi(12, int(round(float(template(tid).get("months", 36)) * pow(maxf(scale, 0.25), 0.25))))


static func stage_months(p: Dictionary, i: int) -> float:
	return maxf(1.0, float(p["months_plan"]) * float(STAGES[i][2]))


## Deliverables of a template (energy independence takes its components from cfg).
static func deliver_spec(tid: String, cfg: Dictionary) -> Array:
	var t := template(tid)
	if tid != "energy_independence":
		return t.get("deliver", [])
	var comps: Dictionary = cfg.get("components", data().get("ei_default", {}))
	var total := 0.0
	for k in comps:
		total += maxf(float(comps[k]), 0.0)
	var out: Array = []
	var specs: Dictionary = data().get("ei_components", {})
	for k in comps:
		var wgt := maxf(float(comps[k]), 0.0)
		if wgt <= 0.0 or not specs.has(k):
			continue
		var d: Dictionary = (specs[k] as Dictionary).duplicate()
		d["share"] = wgt / maxf(total, 1e-9)
		d["component"] = k
		if k == "generation":
			d["source"] = str(cfg.get("source", "solar"))
		out.append(d)
	return out


## Effects the finished project gives to existing systems, as additive amounts
## (so a share of them can be applied or withdrawn): [kind, key, amount].
static func effects(c: CountryState, tid: String, cfg: Dictionary, cost_usd: float) -> Array:
	var out: Array = []
	var gdp := maxf(c.gdp_usd_bn(), 1e-6)
	var env_rate := float(template(tid).get("env", 0.3))
	for d in deliver_spec(tid, cfg):
		var typ := str(d["type"])
		var part := cost_usd * float(d["share"])
		if typ == "efficiency":
			var demand := float(c.sectors.get("energy", {}).get("demand", 0.0))
			if demand > 0.0:
				out.append(["eff", "", minf(0.15, part / EFFICIENCY_COST / demand)])
			continue
		var params := {"source": str(d.get("source", "")), "industry": str(d.get("industry", ""))}
		var uc := maxf(InfrastructureEngine.unit_cost(c, typ, params, {}), 1e-6)
		var units := part / uc
		var spec: Dictionary = SectorCatalog.INFRASTRUCTURE.get(typ, {})
		var comp := str(spec.get("component", ""))
		if InfrastructureEngine.STOCK_SHARE.has(comp):
			out.append(["comp", comp, part / (InfrastructureEngine.INFRA_STOCK_GDP * gdp * float(InfrastructureEngine.STOCK_SHARE[comp])) * 0.5])
			out.append(["infra", "", part / (InfrastructureEngine.INFRA_STOCK_GDP * gdp) * 0.5])
		match typ:
			"power_plant":
				out.append(["gw", str(d["source"]), units])
			"energy_storage":
				out.append(["storage", "", units])
			"power_grid":
				out.append(["interconnect", "", float(c.sectors.get("energy", {}).get("interconnect", 0.0)) * 0.05 * units])
			"housing":
				out.append(["housing", "", units * 1000.0 / maxf(c.population / 3.2, 1.0) * 0.5])
			"sanitation":
				out.append(["housing", "", units * 1e6 / maxf(c.population, 1.0) * 0.2])
				out.append(["coverage", "", units * 1e6 / maxf(c.population, 1.0) * 0.03])
			"hospital", "clinic", "school", "daycare", "university", "technical_institute":
				out.append(["facility", typ, units])
			"research_center", "tech_park", "space_agency":
				out.append(["inst", typ, units])
			"factory":
				out.append(["ind", str(d["industry"]), units])
		out.append(["envq", "", -float(spec.get("env", env_rate)) * part / gdp * 0.5])
	return out


## Applies `frac` (can be negative) of every effect of the project.
static func _apply(c: CountryState, p: Dictionary, frac: float) -> void:
	if absf(frac) < 1e-12:
		return
	for e in p["effects"]:
		var amt := float(e[2]) * frac
		var key := str(e[1])
		match str(e[0]):
			"comp":
				var comps: Dictionary = c.sectors["infra"]["components"]
				comps[key] = maxf(0.0, float(comps.get(key, 1.0)) + amt)
			"infra":
				c.infrastructure = maxf(0.0, c.infrastructure + amt)
			"gw":
				var src: Dictionary = c.sectors["energy"]["sources"].get(key, {})
				if not src.is_empty():
					src["gw"] = maxf(0.0, float(src["gw"]) + amt)
			"storage":
				c.sectors["energy"]["storage_gwh"] = maxf(0.0, float(c.sectors["energy"]["storage_gwh"]) + amt)
			"interconnect":
				c.sectors["energy"]["interconnect"] = maxf(0.0, float(c.sectors["energy"]["interconnect"]) + amt)
			"eff":
				var en: Dictionary = c.sectors["energy"]
				en["efficiency_gain"] = clampf(float(en.get("efficiency_gain", 0.0)) + amt, 0.0, 0.3)
			"housing":
				var soc: Dictionary = c.sectors["society"]
				soc["housing_quality"] = clampf(float(soc["housing_quality"]) + amt, 0.0, 1.0)
			"coverage":
				var h: Dictionary = c.sectors["health"]
				h["coverage"] = clampf(float(h["coverage"]) + amt, 0.0, 0.99)
			"facility":
				HealthEducationEngine.add_facility(c, key, amt)
			"inst":
				TechEngine.add_institution(c, key, amt)
			"ind":
				var s: Dictionary = c.sectors["industry"].get(key, {})
				if not s.is_empty():
					s["cap"] = maxf(0.0, float(s["cap"]) + amt)
			"envq":
				var env: Dictionary = c.sectors["environment"]
				env["quality"] = clampf(float(env["quality"]) + amt, 0.0, 1.0)


# --- Availability --------------------------------------------------------------------------------
static func prereq_ok(c: CountryState, r: Dictionary) -> bool:
	match str(r["k"]):
		"tech":
			return float(c.sectors.get("tech", {}).get("level", 0.0)) >= float(r["min"])
		"component":
			return float(c.sectors["infra"]["components"].get(str(r["id"]), 0.0)) >= float(r["min"])
		"inst":
			return float(c.sectors["tech"]["institutions"].get(str(r["id"]), 0.0)) >= float(r["min"])
		"industry":
			return float(c.sectors["industry"].get(str(r["id"]), {}).get("cap", 0.0)) > 0.0
		"coast":
			return not c.id in LANDLOCKED
	return true


## Whether the template can be proposed now and, if not, why (text keys).
static func availability(c: CountryState, tid: String) -> Dictionary:
	var t := template(tid)
	var reasons: Array = []
	if t.is_empty() or c.sectors.is_empty():
		return {"ok": false, "reasons": ["mega.why.unknown"]}
	for r in t["prereq"]:
		if not prereq_ok(c, r):
			reasons.append("mega.why." + str(r["k"]))
	for d in t.get("deliver", []):
		if str(d["type"]) == "factory" and not c.sectors["industry"].has(str(d.get("industry", ""))):
			reasons.append("mega.why.industry")
	if projects(c, ACTIVE + ["awaiting", "proposed", "suspended"]).size() >= MAX_ACTIVE:
		reasons.append("mega.why.too_many")
	return {"ok": reasons.is_empty(), "reasons": reasons}


static func funding_allowed(c: CountryState, g: Dictionary, funding: String, ev: Dictionary) -> bool:
	match funding:
		"private":
			return float(ev.get("fin_npv", -1.0)) > 0.0
		"mixed":
			return float(ev.get("fin_npv_half", -1.0)) > 0.0
		"international":
			var orgs: Dictionary = g.get("diplomacy", {}).get("orgs", {})
			return c.id in orgs.get("IMF", []) or c.id in orgs.get("WB", [])
		"soe":
			return soe_cash(c, g) > 0.0
	return true


## Yearly cash state companies of the country can reinvest (USD bn): part of
## their positive net income (no new fund is created).
static func soe_cash(c: CountryState, g: Dictionary) -> float:
	var biz: Dictionary = g.get("biz", {})
	var total := 0.0
	for id in biz.get("order", []):
		var co: Dictionary = biz["companies"][id]
		if co["country"] == c.id and float(co.get("state_share", 0.0)) >= 0.5 and co.get("status", "active") != "bankrupt":
			total += maxf(float(co.get("ni", 0.0)), 0.0) * float(co["state_share"]) * 0.5
	return total


# --- Monthly factors ---------------------------------------------------------------------------
static func admin_efficiency(c: CountryState) -> float:
	var admin := float(c.sectors["meta"].get("admin_efficiency", 0.6)) * (1.0 + float(c.sectors["tech"]["mods"].get("admin_efficiency", 0.0)))
	var corruption := float(c.sectors["security"].get("corruption", 0.4))
	return clampf(admin * (1.0 - 0.3 * corruption) * MinistryEngine.efficiency(c, "infrastructure") / 0.55, 0.35, 1.15)


static func financial_availability(c: CountryState, g: Dictionary, p: Dictionary, monthly_need_usd: float) -> float:
	var budget := 1.0 - 0.6 * clampf((c.debt_ratio() - c.debt_tolerance) / 0.3, 0.0, 1.0)
	var private := clampf(0.4 + c.confidence_business, 0.3, 1.0) * (1.0 if float(p.get("eval", {}).get("fin_npv", 0.0)) > 0.0 else 0.6)
	match str(p["funding"]):
		"debt":
			return clampf(1.0 - (c.risk_premium - 0.04) * 8.0, 0.3, 1.0) * (0.5 if c.fx_crisis else 1.0)
		"private":
			return private
		"mixed":
			return 0.5 * (budget + private)
		"international":
			return 0.6 if c.fx_crisis else 1.0
		"soe":
			return clampf(soe_cash(c, g) / 12.0 / maxf(monthly_need_usd, 1e-6), 0.2, 1.0)
	return budget


static func input_availability(c: CountryState, p: Dictionary, stage: int) -> float:
	var t := template(str(p["template"]))
	var a := 1.0 - 0.5 * c.energy_shortage
	if c.fx_crisis:
		a -= 0.35 * float(t["imp"]) * float(STAGES[stage][4])
	for iid in ["steel", "cement"]:
		var s: Dictionary = c.sectors["industry"].get(iid, {})
		if not s.is_empty() and float(s.get("util", 0.0)) > 0.97:
			a -= 0.1 * float(t["inp"]) * float(STAGES[stage][3])
	return clampf(a, 0.3, 1.0)


## National capacity to run large works at once: slows everything when the
## yearly megaproject workload passes ~1.5% of GDP.
static func execution_capacity(c: CountryState) -> float:
	var load := 0.0
	for p in projects(c, ["study", "planning", "construction", "partial"]):
		load += float(p["cost_base"]) / maxf(float(p["months_plan"]) / 12.0, 0.5)
	load /= maxf(c.gdp_usd_bn(), 1e-6)
	return clampf(1.0 - maxf(load - 0.015, 0.0) * 15.0, 0.35, 1.0)


static func input_price_factor(g: Dictionary) -> float:
	var market: Dictionary = g.get("market", {})
	var rel := 0.0
	var n := 0
	for rid in INPUT_COMMODITIES:
		if market.has(rid) and SectorCatalog.RESOURCES.has(rid):
			rel += float(market[rid]["price"]) / float(SectorCatalog.RESOURCES[rid]["price"])
			n += 1
	return clampf(rel / n, 0.6, 1.8) if n > 0 else 1.0


## The six cost factors of 7.6 for the project's current stage.
static func cost_factors(c: CountryState, g: Dictionary, p: Dictionary, stage: int) -> Dictionary:
	var t := template(str(p["template"]))
	var m := clampf(float(t["imp"]) * float(STAGES[stage][4]), 0.0, 0.95)
	var d := 1.0 - m
	var pr := c.price_level / maxf(float(p["p0"]), 1e-9)
	var fxr := c.fx / maxf(float(p["fx0"]), 1e-9)
	var f_inf := d * pr + m
	var f_fx := (d * pr + m * fxr) / maxf(f_inf, 1e-9)
	var f_inp := 1.0 + float(t["inp"]) * float(STAGES[stage][3]) * (input_price_factor(g) / maxf(float(p.get("inp0", 1.0)), 1e-9) - 1.0)
	var f_cx := 1.0 + float(t["cx"]) * 0.25 * (1.0 - clampf(admin_efficiency(c), 0.0, 1.0))
	var f_late := 1.0 + clampf(0.5 * float(p["months_late"]) / maxf(float(p["months_plan"]), 1.0), 0.0, 0.5)
	return {"inflation": f_inf, "fx": f_fx, "inputs": maxf(f_inp, 0.5), "complexity": f_cx, "delay": f_late,
		"pace": float(PACE_COST.get(str(p["pace"]), 1.0))}


# --- Planning, quote and evaluation ----------------------------------------------------------------
static func default_cfg(c: CountryState, tid: String) -> Dictionary:
	var cfg := {"scale": 1.0, "funding": "budget", "pace": "normal", "maint": 1.0}
	if tid == "energy_independence":
		cfg["components"] = (data().get("ei_default", {}) as Dictionary).duplicate()
		cfg["source"] = "solar"
	return cfg


## Expected utilisation of what the project delivers, from today's state of the
## country (diminishing returns where the country already has plenty).
static func utilisation(c: CountryState, p: Dictionary) -> float:
	var t := template(str(p["template"]))
	var comps: Dictionary = c.sectors["infra"]["components"]
	match str(t["util"]):
		"transport":
			return clampf(1.3 - 0.5 * float(comps.get("transport", 1.0)), 0.35, 1.0)
		"trade":
			return clampf(1.3 - 0.5 * float(comps.get("trade", 1.0)), 0.35, 1.0)
		"digital":
			return clampf(1.3 - 0.5 * float(comps.get("digital", 1.0)), 0.35, 1.0)
		"energy":
			var e: Dictionary = c.sectors["energy"]
			return clampf(1.0 - maxf(float(e.get("reserve_margin", 0.2)) - 0.25, 0.0) * 1.5, 0.3, 1.0)
		"industry":
			var u := 0.0
			var n := 0
			for d in deliver_spec(str(p["template"]), p.get("cfg", {})):
				if str(d["type"]) == "factory":
					u += float(c.sectors["industry"].get(str(d["industry"]), {}).get("util", 0.75))
					n += 1
			return clampf(u / n if n > 0 else 0.75, 0.3, 1.0)
		"health":
			return clampf(0.6 + (1.0 - float(c.sectors["health"].get("coverage", 0.7))) * 1.5, 0.4, 1.0)
		"education":
			return clampf(1.2 - 0.6 * c.human_capital, 0.4, 1.0)
		"water", "housing":
			return clampf(1.3 - float(c.sectors["society"].get("housing_quality", 0.6)), 0.3, 1.0)
		"science":
			return clampf(0.55 + 0.4 * float(c.sectors["tech"].get("level", 0.5)), 0.4, 1.0)
	return 0.8


static func _new_project(c: CountryState, tid: String, cfg: Dictionary) -> Dictionary:
	var t := template(tid)
	var scale := clampf(float(cfg.get("scale", 1.0)), 0.25, 3.0)
	var cost := base_cost(c, tid, scale)
	var funding := str(cfg.get("funding", "budget"))
	var p := {
		"id": "", "template": tid, "cat": str(t["cat"]), "country": c.id, "name": "", "cfg": cfg.duplicate(true),
		"scale": scale, "funding": funding if funding in FUNDING else "budget", "pace": str(cfg.get("pace", "normal")),
		"maint_level": clampf(float(cfg.get("maint", 1.0)), 0.0, 1.5),
		"cost_base": cost, "cost_lcu0": cost * c.fx, "fx0": c.fx, "p0": c.price_level, "inp0": 1.0,
		"months_plan": planned_months(tid, scale), "status": "proposed", "prev_status": "",
		"stage": 0, "stage_prog": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0], "progress": 0.0,
		"spent_usd": 0.0, "spent_public_usd": 0.0, "months_run": 0, "months_late": 0, "start_day": -1, "approved_day": -1,
		"built": 0.0, "op": 0.0, "applied": 0.0, "benefit_acc": 0.0, "benefit_now": 0.0, "maint_usd_year": 0.0,
		"excess": {"inflation": 0.0, "fx": 0.0, "inputs": 0.0, "complexity": 0.0, "delay": 0.0, "pace": 0.0, "events": 0.0},
		"overruns": [], "delays": [], "log": [], "blocked": "", "hidden": 0.0, "revealed": false,
		"jobs": cost * float(t["jobs"]), "energy_need": 0.0,
	}
	p["effects"] = effects(c, tid, p["cfg"], cost)
	var need := 0.0
	for e in p["effects"]:
		if str(e[0]) == "ind":
			need += float(e[2]) * float(SectorCatalog.INDUSTRIES.get(str(e[1]), {}).get("energy", 0.0)) * 0.75
	p["energy_need"] = need
	return p


## Expected values for the editor before anything is decided (7.11: the
## financial consequences are shown before confirming).
static func quote(c: CountryState, g: Dictionary, tid: String, cfg: Dictionary) -> Dictionary:
	var p := _new_project(c, tid, cfg)
	var ev := evaluate(c, p)
	var ps := float(PUBLIC_SHARE[p["funding"]])
	var years := float(ev["months_expected"]) / 12.0
	return {
		"ok": true, "cost": float(ev["cost_expected"]), "cost_base": float(p["cost_base"]), "public_cost": float(ev["cost_expected"]) * ps,
		"months": int(p["months_plan"]), "months_expected": int(ev["months_expected"]),
		"annual_public": float(ev["cost_expected"]) * ps / maxf(years, 0.5),
		"annual_public_gdp": float(ev["cost_expected"]) * ps / maxf(years, 0.5) / maxf(c.gdp_usd_bn(), 1e-6),
		"jobs": float(p["jobs"]), "maint_year": float(ev["maint_year"]), "eval": ev, "effects": p["effects"],
		"energy_need": float(p["energy_need"]), "env": float(template(tid)["env"]),
		"funding_ok": funding_allowed(c, g, str(p["funding"]), ev), "risks": template(tid)["risks"],
		"delay_risk": float(ev["delay_risk"]), "overrun_risk": float(ev["overrun_risk"]),
	}


## Long-term evaluation (7.8). Economic NPV at the social discount rate,
## financial NPV of the project's own revenues at the cost of capital and
## fiscal NPV for the treasury at its borrowing rate. Not every project pays.
static func evaluate(c: CountryState, p: Dictionary) -> Dictionary:
	var t := template(str(p["template"]))
	var admin := admin_efficiency(c)
	var exp_overrun := float(t["cx"]) * 0.25 * (1.0 - clampf(admin, 0.0, 1.0)) + 0.15 * float(t["cx"]) * float(c.sectors["security"].get("corruption", 0.4))
	var spent := float(p["spent_usd"])
	var remaining := float(p["cost_base"]) * (1.0 - float(p["progress"])) * (1.0 + exp_overrun) * float(PACE_COST.get(str(p["pace"]), 1.0))
	var cost_exp := spent + remaining
	var speed := clampf(admin * 0.85, 0.4, 1.1) * float(PACE.get(str(p["pace"]), 1.0))
	var months_left := float(p["months_plan"]) * (1.0 - float(p["progress"])) / speed
	var months_exp := float(p["months_run"]) + months_left
	var util := utilisation(c, p)
	var eff := clampf(admin, 0.5, 1.1)
	var potential := float(t["ben"]) * float(p["cost_base"])
	var revenue_full := float(t["rev"]) * float(p["cost_base"])
	var maint_year := float(t["maint"]) * float(p["cost_base"]) * float(p["maint_level"])
	var r_fin := clampf(c.risk_premium + 0.07, 0.07, 0.25)
	var r_gov := clampf(c.avg_debt_rate, 0.02, 0.25)
	var ps := float(PUBLIC_SHARE[p["funding"]])
	var tax := clampf(FiscalEngine.revenue_ratio(c), 0.05, 0.5)
	var econ := 0.0
	var fin := 0.0
	var fin_half := 0.0
	var fiscal := 0.0
	var pv_b := 0.0
	var pv_c := 0.0
	var payback := -1
	var cum := 0.0
	var left_years := months_left / 12.0
	var op := float(p["op"])
	var qual := clampf(float(p["maint_level"]), 0.0, 1.0)
	for y in HORIZON_YEARS:
		var capex := 0.0
		if float(y) < left_years:
			capex = remaining / maxf(left_years, 1.0) * minf(1.0, left_years - float(y))
		# Operational share at the end of the year (phased: grows during the build).
		var built := 1.0 if float(y) + 1.0 >= left_years else (op if not bool(t["phased"]) else lerpf(op, 1.0, (float(y) + 1.0) / maxf(left_years, 1.0) * 0.6))
		# Under-maintained capital loses capacity: (1 - dep)^years without full replacement.
		var years_on := maxf(float(y) + 1.0 - left_years, 0.0)
		var cap := built * pow(1.0 - float(t["dep"]) * (1.0 - qual), years_on)
		var benefit := potential * cap * util * eff
		var revenue := revenue_full * cap * util
		var maint := maint_year * cap
		var dfs := pow(1.0 + SOCIAL_DISCOUNT, y)
		econ += (benefit - maint - capex) / dfs
		pv_b += benefit / dfs
		pv_c += (maint + capex) / dfs
		fin += (revenue - maint - capex) / pow(1.0 + r_fin, y)
		fin_half += (revenue - maint - capex * 0.5) / pow(1.0 + r_fin, y)
		fiscal += (-ps * capex - (ps if ps > 0.0 else 0.0) * maint + ps * revenue + tax * TAX_PASS * benefit) / pow(1.0 + r_gov, y)
		cum += benefit - maint - capex
		if payback < 0 and cum > 0.0 and y > 0:
			payback = y
	return {
		"econ_npv": econ, "fin_npv": fin, "fin_npv_half": fin_half, "fiscal_npv": fiscal, "bcr": pv_b / maxf(pv_c, 1e-9),
		"payback": payback, "cost_expected": cost_exp, "months_expected": int(round(months_exp)), "utilisation": util,
		"efficiency": eff, "potential": potential, "maint_year": maint_year, "rate_social": SOCIAL_DISCOUNT, "rate_fin": r_fin,
		"rate_gov": r_gov, "delay_risk": clampf(0.15 + 0.6 * float(t["cx"]) * (1.0 - clampf(admin, 0.0, 1.0)) + 0.1 * float(t["cx"]), 0.05, 0.9),
		"overrun_risk": clampf(exp_overrun * 2.5 + 0.1 * float(t["imp"]), 0.05, 0.9), "overrun_expected": exp_overrun,
	}


## Yearly public commitments still to be paid (7.7). Not spending: only what is
## built each month enters the accounts.
static func commitments(c: CountryState, p: Dictionary) -> Array:
	if not str(p["status"]) in ACTIVE + ["awaiting", "suspended"]:
		return []
	var ev: Dictionary = p.get("eval", evaluate(c, p))
	var remaining := maxf(float(ev["cost_expected"]) - float(p["spent_usd"]), 0.0) * float(PUBLIC_SHARE[p["funding"]])
	var months_left := maxf(float(ev["months_expected"]) - float(p["months_run"]), 1.0)
	var out: Array = []
	var m := months_left
	while m > 0.0 and out.size() < 15:
		var share := minf(m, 12.0) / months_left
		out.append(remaining * share)
		m -= 12.0
	return out


static func total_commitments(c: CountryState) -> Array:
	var tot: Array = []
	for p in projects(c):
		var cm := commitments(c, p)
		for i in cm.size():
			if tot.size() <= i:
				tot.append(0.0)
			tot[i] = float(tot[i]) + float(cm[i])
	return tot


# --- Player actions (7.11) ---------------------------------------------------------------------
static func propose(w: WorldState, c: CountryState, tid: String, cfg: Dictionary) -> Dictionary:
	var av := availability(c, tid)
	if not av["ok"]:
		return {"ok": false, "error": str(av["reasons"][0])}
	var q := quote(c, w.globals, tid, cfg)
	if not bool(q["funding_ok"]):
		return {"ok": false, "error": "mega.why.funding"}
	var st := state(c, true)
	var p := _new_project(c, tid, cfg)
	p["id"] = "M%d" % int(st["next"])
	st["next"] = int(st["next"]) + 1
	p["name"] = str(cfg.get("name", ""))
	p["inp0"] = input_price_factor(w.globals)
	# Unknown site conditions the feasibility study reveals (deterministic per project).
	var h := hash(str(w.seed_value) + c.id + str(p["id"]) + tid)
	p["hidden"] = (float(h % 1000) / 1000.0 - 0.35) * 0.3 * float(template(tid)["cx"]) * 2.0
	p["eval"] = q["eval"]
	_log(p, w.day_index, "proposed")
	st["projects"][p["id"]] = p
	st["order"].append(p["id"])
	return {"ok": true, "id": p["id"]}


static func start_study(w: WorldState, c: CountryState, id: String) -> Dictionary:
	var p := project(c, id)
	if p.is_empty() or p["status"] != "proposed":
		return {"ok": false, "error": "mega.err.state"}
	p["status"] = "study"
	p["start_day"] = w.day_index
	_log(p, w.day_index, "study")
	return {"ok": true}


static func approve(w: WorldState, c: CountryState, id: String) -> Dictionary:
	var p := project(c, id)
	if p.is_empty() or p["status"] != "awaiting":
		return {"ok": false, "error": "mega.err.state"}
	if not funding_allowed(c, w.globals, str(p["funding"]), p["eval"]):
		return {"ok": false, "error": "mega.why.funding"}
	p["status"] = "approved"
	p["approved_day"] = w.day_index
	_log(p, w.day_index, "approved")
	return {"ok": true}


## What an action would change, computed on a copy (shown before confirming).
static func preview(w: WorldState, c: CountryState, id: String, action: String, cfg: Dictionary = {}) -> Dictionary:
	var p := project(c, id)
	if p.is_empty():
		return {}
	var before := evaluate(c, p)
	var q := (p.duplicate(true) as Dictionary)
	var penalty := 0.0
	match action:
		"revise":
			_revise_fields(c, q, cfg)
		"expand":
			_expand_fields(c, q, float(cfg.get("extra", 0.5)))
		"cancel":
			penalty = cancel_penalty(c, p)
		"suspend":
			penalty = suspend_cost(p) * 12.0
	var after := evaluate(c, q)
	var ps0 := float(PUBLIC_SHARE[p["funding"]])
	var ps1 := float(PUBLIC_SHARE[q["funding"]])
	var out := {
		"cost_delta": float(after["cost_expected"]) - float(before["cost_expected"]),
		"public_delta": float(after["cost_expected"]) * ps1 - float(before["cost_expected"]) * ps0,
		"months_delta": int(after["months_expected"]) - int(before["months_expected"]),
		"npv_delta": float(after["econ_npv"]) - float(before["econ_npv"]),
		"fiscal_delta": float(after["fiscal_npv"]) - float(before["fiscal_npv"]),
		"penalty": penalty, "sunk": float(p["spent_usd"]), "funding_ok": funding_allowed(c, w.globals, str(q["funding"]), after),
	}
	if action == "cancel":
		out["cost_delta"] = -(float(before["cost_expected"]) - float(p["spent_usd"]))
		out["public_delta"] = out["cost_delta"] * ps0 + penalty * ps0
		out["npv_delta"] = -float(before["econ_npv"])
	return out


static func _revise_fields(c: CountryState, p: Dictionary, cfg: Dictionary) -> void:
	if cfg.has("funding") and str(cfg["funding"]) in FUNDING:
		p["funding"] = str(cfg["funding"])
	if cfg.has("pace") and PACE.has(str(cfg["pace"])):
		p["pace"] = str(cfg["pace"])
	if cfg.has("maint"):
		p["maint_level"] = clampf(float(cfg["maint"]), 0.0, 1.5)
	# Scale and components only before approval.
	if p["status"] in ["proposed", "awaiting"] and (cfg.has("scale") or cfg.has("components") or cfg.has("source")):
		var new_cfg: Dictionary = (p["cfg"] as Dictionary).duplicate(true)
		for k in cfg:
			new_cfg[k] = cfg[k]
		var fresh := _new_project(c, str(p["template"]), new_cfg)
		for k in ["scale", "cost_base", "cost_lcu0", "months_plan", "effects", "jobs", "energy_need", "cfg"]:
			p[k] = fresh[k]


static func _expand_fields(c: CountryState, p: Dictionary, extra: float) -> void:
	var old := float(p["scale"])
	var new_scale := clampf(old + extra, old, 3.0)
	var k := new_scale / maxf(old, 1e-9)
	var done := float(p["progress"])
	# Only the work not done yet grows: remaining stages cost and last longer.
	p["cost_base"] = float(p["cost_base"]) * (done + (1.0 - done) * k)
	p["cost_lcu0"] = float(p["cost_lcu0"]) * (done + (1.0 - done) * k)
	p["months_plan"] = int(round(float(p["months_plan"]) * (done + (1.0 - done) * pow(k, 0.25))))
	p["scale"] = new_scale
	var eff: Array = []
	for e in p["effects"]:
		eff.append([e[0], e[1], float(e[2]) * k])
	p["effects"] = eff
	p["jobs"] = float(p["jobs"]) * k
	p["energy_need"] = float(p["energy_need"]) * k
	# Progress is re-expressed against the larger project.
	var sp: Array = p["stage_prog"]
	for i in sp.size():
		if i >= int(p["stage"]):
			sp[i] = float(sp[i]) / k
	p["progress"] = physical_progress(p)
	p["built"] = float(p["built"]) / k
	p["op"] = float(p["op"]) / k
	p["applied"] = float(p["applied"]) / k


static func revise(w: WorldState, c: CountryState, id: String, cfg: Dictionary) -> Dictionary:
	var p := project(c, id)
	if p.is_empty() or p["status"] in ["done", "cancelled"] and not cfg.has("maint"):
		return {"ok": false, "error": "mega.err.state"}
	var q := (p.duplicate(true) as Dictionary)
	_revise_fields(c, q, cfg)
	var ev := evaluate(c, q)
	if q["funding"] != p["funding"] and not funding_allowed(c, w.globals, str(q["funding"]), ev):
		return {"ok": false, "error": "mega.why.funding"}
	_revise_fields(c, p, cfg)
	p["eval"] = ev
	_log(p, w.day_index, "revised")
	return {"ok": true}


## Expanding: a project under way grows; a finished one gets a new expansion
## project of the same type (which goes through study and approval again).
static func expand(w: WorldState, c: CountryState, id: String, extra: float) -> Dictionary:
	var p := project(c, id)
	if p.is_empty():
		return {"ok": false, "error": "mega.err.state"}
	if p["status"] == "done":
		var cfg: Dictionary = (p["cfg"] as Dictionary).duplicate(true)
		cfg["scale"] = clampf(extra, 0.25, 2.0)
		cfg["funding"] = p["funding"]
		cfg["name"] = str(p["name"])
		var r := propose(w, c, str(p["template"]), cfg)
		if r["ok"]:
			project(c, str(r["id"]))["parent"] = id
		return r
	if not p["status"] in ["approved", "planning", "construction", "partial", "suspended"]:
		return {"ok": false, "error": "mega.err.state"}
	if float(p["scale"]) + extra > 3.0 + 1e-9:
		return {"ok": false, "error": "mega.err.max_scale"}
	_expand_fields(c, p, extra)
	p["eval"] = evaluate(c, p)
	_log(p, w.day_index, "expanded")
	return {"ok": true, "id": id}


static func suspend_cost(p: Dictionary) -> float:
	# Monthly site security and contract standby while suspended (USD bn).
	return float(p["cost_base"]) * (1.0 - float(p["progress"])) * 0.002


static func suspend(w: WorldState, c: CountryState, id: String) -> Dictionary:
	var p := project(c, id)
	if p.is_empty() or not p["status"] in ["study", "approved", "planning", "construction", "partial"]:
		return {"ok": false, "error": "mega.err.state"}
	p["prev_status"] = p["status"]
	p["status"] = "suspended"
	_log(p, w.day_index, "suspended")
	return {"ok": true}


static func resume(w: WorldState, c: CountryState, id: String) -> Dictionary:
	var p := project(c, id)
	if p.is_empty() or p["status"] != "suspended":
		return {"ok": false, "error": "mega.err.state"}
	p["status"] = str(p["prev_status"]) if str(p["prev_status"]) != "" else "construction"
	_log(p, w.day_index, "resumed")
	return {"ok": true}


static func cancel_penalty(c: CountryState, p: Dictionary) -> float:
	if p["status"] in ["proposed", "awaiting", "study"]:
		return 0.0
	# Demobilisation and contract termination: 4% of the work still to do.
	return float(p["cost_base"]) * (1.0 - float(p["progress"])) * 0.04


## Cancelling keeps what already operates (and its maintenance); the money
## spent is sunk; the termination penalty is paid next month.
static func cancel(w: WorldState, c: CountryState, id: String) -> Dictionary:
	var p := project(c, id)
	if p.is_empty() or p["status"] in ["done", "cancelled"]:
		return {"ok": false, "error": "mega.err.state"}
	p["pending_penalty"] = cancel_penalty(c, p)
	p["status"] = "cancelled"
	p["built"] = float(p["op"])
	_log(p, w.day_index, "cancelled")
	return {"ok": true}


static func _log(p: Dictionary, day: int, what: String) -> void:
	var lg: Array = p["log"]
	lg.append([day, what])
	if lg.size() > 40:
		lg.pop_front()


# --- Monthly step ------------------------------------------------------------------------------
static func physical_progress(p: Dictionary) -> float:
	var tot := 0.0
	var sp: Array = p["stage_prog"]
	for i in STAGES.size():
		tot += float(STAGES[i][1]) * clampf(float(sp[i]), 0.0, 1.0)
	return tot


static func stage_prereq(c: CountryState, g: Dictionary, p: Dictionary, stage: int, fin: float, inp: float) -> String:
	if stage >= 3 and fin < 0.35:
		return "funding"
	if stage in [3, 4] and inp < 0.4:
		return "inputs"
	if stage == 6 and float(p["energy_need"]) > 0.0 and c.energy_shortage > 0.05:
		return "energy"
	if stage == 3 and float(template(str(p["template"]))["env"]) >= 0.5 and float(c.sectors["environment"].get("quality", 0.5)) < 0.25:
		return "licence"
	return ""


## One month for all megaprojects of a country. Returns the public spending
## (yearly ratio of GDP, as SectorRunner expects) and sector events.
static func step_country(c: CountryState, g: Dictionary, rng: SimRng) -> Dictionary:
	var st := state(c)
	if st.is_empty():
		return {"spending": 0.0, "events": []}
	st["month"] = int(st["month"]) + 1
	var spend_lcu := 0.0
	var events: Array = []
	var cap_exec := execution_capacity(c)
	var adm := admin_efficiency(c)
	for id in st["order"]:
		var p: Dictionary = st["projects"][id]
		var status := str(p["status"])
		if status in ["proposed", "awaiting"]:
			continue
		var ps := float(PUBLIC_SHARE[p["funding"]])
		if status == "approved":
			p["status"] = "planning"
			status = "planning"
			events.append("mega_started:" + str(id))
		if status == "suspended":
			spend_lcu += suspend_cost(p) * c.fx * ps
		if p.has("pending_penalty"):
			spend_lcu += float(p["pending_penalty"]) * c.fx * ps
			p["spent_usd"] = float(p["spent_usd"]) + float(p["pending_penalty"])
			p.erase("pending_penalty")
		if status in ["study", "planning", "construction", "partial"]:
			var r := _build_month(c, g, rng, p, cap_exec, adm)
			spend_lcu += float(r["lcu"]) * ps
			p["spent_public_usd"] = float(p["spent_public_usd"]) + float(r["lcu"]) * ps / c.fx
			events.append_array(r["events"])
		# Operation, depreciation and maintenance (7.9).
		var t := template(str(p["template"]))
		if float(p["built"]) > 0.0:
			# Geometric annual depreciation converted to a monthly rate (section 23).
			var dep := 1.0 - pow(1.0 - clampf(float(t["dep"]), 0.0, 0.99), 1.0 / 12.0)
			var fin_m := 1.0 if ps <= 0.0 else financial_availability(c, g, p, 0.0)
			var level := float(p["maint_level"]) * (fin_m if str(p["funding"]) == "budget" else 1.0)
			var op := float(p["op"])
			var replacement := dep * op * minf(level, 1.0)
			op = op * (1.0 - dep) + replacement
			# Maintenance above 100% recovers lost capacity, up to what was built.
			if level > 1.0:
				op += dep * 2.0 * (level - 1.0) * float(p["built"])
			op = clampf(op, 0.0, float(p["built"]))
			p["op"] = op
			var maint_usd := float(t["maint"]) * float(p["cost_base"]) / 12.0 * float(p["built"]) * float(p["maint_level"])
			p["maint_usd_year"] = maint_usd * 12.0
			var mshare := ps if str(p["funding"]) != "mixed" else 0.5
			spend_lcu += maint_usd * c.price_level / maxf(float(p["p0"]), 1e-9) * float(p["fx0"]) * mshare
			_apply(c, p, op - float(p["applied"]))
			p["applied"] = op
			var util := utilisation(c, p)
			p["benefit_now"] = float(t["ben"]) * float(p["cost_base"]) * op * util * clampf(adm, 0.5, 1.1)
			p["benefit_acc"] = float(p["benefit_acc"]) + float(p["benefit_now"]) / 12.0
	var gdp_lcu := maxf(c.nominal_gdp(), 1e-6)
	return {"spending": spend_lcu * 12.0 / gdp_lcu, "events": events}


static func _build_month(c: CountryState, g: Dictionary, rng: SimRng, p: Dictionary, cap_exec: float, adm: float) -> Dictionary:
	var events: Array = []
	var stage := int(p["stage"])
	var sp: Array = p["stage_prog"]
	var t := template(str(p["template"]))
	p["months_run"] = int(p["months_run"]) + 1
	var stage_cost_usd := float(p["cost_base"]) * float(STAGES[stage][1])
	var pace := float(PACE.get(str(p["pace"]), 1.0))
	var planned := pace / stage_months(p, stage)
	var fin := financial_availability(c, g, p, stage_cost_usd * planned)
	var inp := input_availability(c, p, stage)
	var block := stage_prereq(c, g, p, stage, fin, inp) if float(sp[stage]) <= 0.0 else ""
	p["blocked"] = block
	var dp := 0.0
	if block == "":
		dp = planned * adm * fin * inp * cap_exec
		if rng != null:
			var risk := 0.02 + 0.05 * float(t["cx"]) * (1.0 - clampf(adm, 0.0, 1.0))
			if rng.chance(risk):
				dp *= 0.3
				var reasons: Array = STAGES[stage][5]
				var why := str(reasons[mini(int(rng.randf() * reasons.size()), reasons.size() - 1)])
				p["delays"].append([int(p["months_run"]), stage, why])
				if p["delays"].size() > 30:
					p["delays"].pop_front()
				events.append("mega_delay:" + str(p["id"]) + ":" + why)
		dp = minf(dp, 1.0 - float(sp[stage]))
	sp[stage] = float(sp[stage]) + dp
	# Planned months up to the end of the current stage, versus months run.
	var planned_cum := 0.0
	for i in stage + 1:
		planned_cum += stage_months(p, i) / pace
	var late_now := maxi(0, int(p["months_run"]) - int(ceil(planned_cum)))
	p["months_late"] = maxi(int(p["months_late"]), late_now) if float(sp[stage]) < 1.0 else late_now
	# Cost of the work done this month (7.6).
	var f := cost_factors(c, g, p, stage)
	var base_lcu := float(p["cost_lcu0"]) * float(STAGES[stage][1]) * dp
	var mult := 1.0
	for k in f:
		mult *= float(f[k])
	var lcu := base_lcu * mult
	if block != "" or dp < planned * 0.5:
		# Idle team and equipment while stalled.
		lcu += float(p["cost_lcu0"]) * 0.0005 * (c.price_level / maxf(float(p["p0"]), 1e-9))
		p["excess"]["delay"] = float(p["excess"]["delay"]) + float(p["cost_lcu0"]) * 0.0005 / c.fx
	# Excess over base by cause (log decomposition, in USD of today).
	var lm := log(maxf(mult, 1e-9))
	if absf(lm) > 1e-9:
		var extra_usd := (lcu - base_lcu) / c.fx if block == "" else 0.0
		for k in f:
			p["excess"][k] = float(p["excess"][k]) + extra_usd * log(maxf(float(f[k]), 1e-9)) / lm
	if rng != null and dp > 0.0 and rng.chance(0.005 + 0.03 * float(t["cx"]) * float(c.sectors["security"].get("corruption", 0.4))):
		var share := rng.range_f(0.02, 0.10)
		var extra_lcu := float(p["cost_lcu0"]) * float(STAGES[stage][1]) * share
		lcu += extra_lcu
		var reasons2: Array = STAGES[stage][5]
		var why2 := str(reasons2[mini(int(rng.randf() * reasons2.size()), reasons2.size() - 1)])
		p["overruns"].append([int(p["months_run"]), stage, extra_lcu / c.fx, why2])
		if p["overruns"].size() > 30:
			p["overruns"].pop_front()
		p["excess"]["events"] = float(p["excess"]["events"]) + extra_lcu / c.fx
		events.append("mega_overrun:" + str(p["id"]) + ":" + why2)
	p["spent_usd"] = float(p["spent_usd"]) + lcu / c.fx
	if str(p["funding"]) == "international" and lcu > 0.0:
		var debt := maxf(c.debt, 1e-6)
		c.debt_fx_share = clampf((c.debt_fx_share * debt + lcu) / (debt + lcu), 0.0, 0.95)
	p["progress"] = physical_progress(p)
	# Phased networks operate as sections are finished.
	if bool(t["phased"]) and stage >= PHASED_FROM:
		var start := 0.0
		for i in PHASED_FROM:
			start += float(STAGES[i][1])
		var built := clampf((float(p["progress"]) - start) / (1.0 - start), 0.0, 1.0) * 0.9
		if built > float(p["built"]):
			p["op"] = float(p["op"]) + built - float(p["built"])
			p["built"] = built
			if p["status"] == "construction":
				p["status"] = "partial"
				events.append("mega_partial:" + str(p["id"]))
	if float(sp[stage]) >= 0.9999:
		sp[stage] = 1.0
		if stage == 0:
			# Feasibility study done: hidden conditions become known.
			p["cost_base"] = float(p["cost_base"]) * (1.0 + float(p["hidden"]))
			p["cost_lcu0"] = float(p["cost_lcu0"]) * (1.0 + float(p["hidden"]))
			p["revealed"] = true
			p["stage"] = 1
			p["status"] = "awaiting"
			p["eval"] = evaluate(c, p)
			events.append("mega_study_done:" + str(p["id"]))
		elif stage >= STAGES.size() - 1:
			p["status"] = "done"
			p["op"] = float(p["op"]) + 1.0 - float(p["built"])
			p["built"] = 1.0
			events.append("mega_done:" + str(p["id"]))
			DomainEvents.emit_c(c, "megaproject_phase_completed", {"project": str(p["id"]), "phase": "done"})
		else:
			p["stage"] = stage + 1
			if stage + 1 == 3 and p["status"] == "planning":
				p["status"] = "construction"
			events.append("mega_stage:" + str(p["id"]) + ":" + str(STAGES[stage + 1][0]))
			DomainEvents.emit_c(c, "megaproject_phase_completed", {"project": str(p["id"]), "phase": str(STAGES[stage][0])})
	return {"lcu": lcu, "events": events}


# --- Reporting ----------------------------------------------------------------------------------
static func remaining_cost(c: CountryState, g: Dictionary, p: Dictionary) -> float:
	if p["status"] in ["done", "cancelled"]:
		return 0.0
	var tot := 0.0
	var sp: Array = p["stage_prog"]
	for i in STAGES.size():
		var left := 1.0 - clampf(float(sp[i]), 0.0, 1.0)
		if left <= 0.0:
			continue
		var f := cost_factors(c, g, p, i)
		var mult := 1.0
		for k in f:
			mult *= float(f[k])
		tot += float(p["cost_lcu0"]) * float(STAGES[i][1]) * left * mult / c.fx
	return tot


static func next_stage(p: Dictionary) -> String:
	var s := int(p["stage"])
	if p["status"] in ["done", "cancelled"]:
		return ""
	return str(STAGES[s][0])


static func expected_end_day(c: CountryState, p: Dictionary, today: int) -> int:
	var ev: Dictionary = p.get("eval", {})
	var left := maxf(float(ev.get("months_expected", p["months_plan"])) - float(p["months_run"]), 0.0)
	return today + int(left * 30.44)


## Energy independence indicators (7.10). Self-sufficiency is not assumed to be
## better: the domestic cost is shown next to the import price.
static func energy_indicators(c: CountryState, g: Dictionary) -> Dictionary:
	var e: Dictionary = c.sectors.get("energy", {})
	if e.is_empty():
		return {}
	var demand := float(e.get("demand", 0.0))
	var gw := 0.0
	for src in e["sources"]:
		gw += float(e["sources"][src]["gw"])
	var res: Dictionary = c.sectors.get("resources", {})
	var oil: Dictionary = res.get("oil", {})
	var oil_need := float(oil.get("demand_ind", 0.0)) + float(oil.get("demand_final", 0.0))
	var oil_dep := clampf((oil_need - float(oil.get("prod", 0.0))) / maxf(oil_need, 1e-9), 0.0, 1.0) if oil_need > 0.0 else 0.0
	var gas: Dictionary = res.get("natural_gas", {})
	var gas_need := float(gas.get("demand_ind", 0.0)) + float(gas.get("demand_final", 0.0))
	var gas_dep := clampf((gas_need - float(gas.get("prod", 0.0))) / maxf(gas_need, 1e-9), 0.0, 1.0) if gas_need > 0.0 else 0.0
	var refin: Dictionary = c.sectors.get("industry", {}).get("refinery", {})
	var stock_days := float(oil.get("stock", 0.0)) / maxf(oil_need, 1e-9) * 365.0 if oil_need > 0.0 else 0.0
	var mods: Dictionary = c.sectors["tech"]["mods"]
	var new_cost := 1e9
	for src in ["solar", "wind", "gas"]:
		new_cost = minf(new_cost, EnergyEngine.source_cost(src, g, mods))
	var oil_price := float(g.get("market", {}).get("oil", {}).get("price", SectorCatalog.RESOURCES["oil"]["price"])) / 1e6
	var oil_cost := float(SectorCatalog.RESOURCES["oil"]["cost"]) * float(SectorCatalog.RESOURCES["oil"]["price"]) / 1e6
	return {
		"elec_import": float(e.get("imports", 0.0)) / maxf(demand, 1e-9), "oil_dependency": oil_dep, "gas_dependency": gas_dep,
		"capacity_gw": gw, "refining_cap": float(refin.get("cap", 0.0)), "refining_util": float(refin.get("util", 0.0)),
		"demand_twh": demand, "oil_stock_days": stock_days, "cost": float(e.get("cost", 0.0)), "new_cost": new_cost,
		"oil_import_price": oil_price, "oil_domestic_cost": oil_cost, "efficiency_gain": float(e.get("efficiency_gain", 0.0)),
		"reserve_margin": float(e.get("reserve_margin", 0.0)),
	}


# --- WORLD FORECAST helpers (run on isolated copies only) --------------------------------------
## A project as it would be after study and approval, for projections.
static func insert_approved(c: CountryState, g: Dictionary, tid: String, cfg: Dictionary) -> String:
	if template(tid).is_empty() or c.sectors.is_empty():
		return ""
	var st := state(c, true)
	var p := _new_project(c, tid, cfg)
	p["id"] = "F%d" % int(st["next"])
	st["next"] = int(st["next"]) + 1
	p["inp0"] = input_price_factor(g)
	p["stage"] = 1
	p["stage_prog"][0] = 1.0
	p["revealed"] = true
	p["status"] = "approved"
	p["eval"] = evaluate(c, p)
	st["projects"][p["id"]] = p
	st["order"].append(p["id"])
	return str(p["id"])


## Suspend, resume, cancel or expand an existing project inside a projection.
static func apply_forecast_action(c: CountryState, g: Dictionary, id: String, action: String, d: Dictionary) -> void:
	var p := project(c, id)
	if p.is_empty():
		return
	match action:
		"suspend":
			if p["status"] in ["study", "approved", "planning", "construction", "partial"]:
				p["prev_status"] = p["status"]
				p["status"] = "suspended"
		"resume":
			if p["status"] == "suspended":
				p["status"] = str(p["prev_status"])
		"cancel":
			if not p["status"] in ["done", "cancelled"]:
				p["pending_penalty"] = cancel_penalty(c, p)
				p["status"] = "cancelled"
				p["built"] = float(p["op"])
		"expand":
			if p["status"] in ["approved", "planning", "construction", "partial", "suspended"]:
				_expand_fields(c, p, float(d.get("extra", 0.5)))
		"revise":
			_revise_fields(c, p, d.get("cfg", {}))
