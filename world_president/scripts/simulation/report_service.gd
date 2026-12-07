class_name ReportService
extends RefCounted
## Reports, rankings, comparisons and history series (section 36). Read-only:
## every number shown on those screens is computed here, not in the UI.
##
## Row format: {key, value, unit, good_when_up?}. Units: pct (0.05 = 5%),
## usd_bn, index, ratio, count, years.

const RANKINGS := ["gdp", "gdp_per_capita", "hdi", "growth", "exports", "reserves", "industry", "technology",
	"influence", "military", "quality_of_life", "sustainability"]
const REPORTS := ["economic", "fiscal", "social", "industrial", "trade", "diplomatic", "military", "environmental", "ministerial"]
const RANGES := {"30d": 30, "3m": 3, "6m": 6, "1y": 12, "5y": 60, "all": -1}
const DAILY_KEYS := ["approval", "inflation", "unemployment", "growth", "debt", "policy_rate"]
const MAX_DAILY := 400
const MAX_COMPARE := 5


# --- Rankings -------------------------------------------------------------------------------------
static func metric(w: WorldState, c: CountryState, id: String) -> float:
	match id:
		"gdp":
			return c.gdp_usd_bn()
		"gdp_per_capita":
			return c.gdp_per_capita_usd()
		"hdi":
			return c.hdi
		"growth":
			return c.growth_yoy
		"exports":
			return c.exports / maxf(c.fx, 1e-6)
		"reserves":
			return c.reserves_usd
		"industry":
			var tot := 0.0
			for iid in c.sectors.get("industry", {}):
				tot += float(c.sectors["industry"][iid].get("output", 0.0))
			return tot
		"technology":
			return float(c.sectors.get("tech", {}).get("level", 0.0))
		"influence":
			return float(w.globals.get("diplomacy", {}).get("influence", {}).get(c.id, 0.0))
		"military":
			return float(c.sectors.get("military", {}).get("power", 0.0))
		"quality_of_life":
			var h: Dictionary = c.sectors.get("health", {})
			var soc: Dictionary = c.sectors.get("society", {})
			var sec: Dictionary = c.sectors.get("security", {})
			return clampf((c.life_expectancy - 50.0) / 35.0, 0.0, 1.0) * 0.3 + float(h.get("coverage", 0.5)) * 0.2 \
				+ float(soc.get("housing_quality", 0.5)) * 0.15 + float(soc.get("food_security", 0.8)) * 0.15 \
				+ (1.0 - float(sec.get("crime", 0.3))) * 0.1 + (1.0 - c.poverty) * 0.1
		"sustainability":
			var e: Dictionary = c.sectors.get("energy", {})
			var env: Dictionary = c.sectors.get("environment", {})
			var per_cap := float(env.get("emissions_mt", 0.0)) * 1e6 / maxf(c.population, 1.0)
			return float(e.get("renewable_share", 0.0)) * 0.4 + clampf(1.0 - per_cap / 20.0, 0.0, 1.0) * 0.35 \
				+ clampf(float(env.get("forest", 0.3)) * 1.5, 0.0, 1.0) * 0.15 + clampf(float(env.get("quality", 0.5)), 0.0, 1.0) * 0.1
	return 0.0


static func metric_unit(id: String) -> String:
	match id:
		"gdp", "exports", "reserves":
			return "usd_bn"
		"gdp_per_capita":
			return "usd"
		"growth":
			return "pct"
	return "index"


## Sorted ranking: [{id, value, rank}].
static func ranking(w: WorldState, id: String) -> Array:
	var rows: Array = []
	for cid in w.country_order:
		var c := w.country(cid)
		if c.sectors.is_empty():
			continue
		rows.append({"id": cid, "value": metric(w, c, id)})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["value"]) > float(b["value"]))
	for i in rows.size():
		rows[i]["rank"] = i + 1
	return rows


static func rank_of(w: WorldState, id: String, cid: String) -> int:
	for r in ranking(w, id):
		if str(r["id"]) == cid:
			return int(r["rank"])
	return -1


## Comparison of up to five countries across all ranking metrics.
static func compare(w: WorldState, ids: Array) -> Array:
	var rows: Array = []
	var list := ids.slice(0, MAX_COMPARE)
	for m in RANKINGS:
		var row := {"key": m, "unit": metric_unit(m)}
		for cid in list:
			var c := w.country(str(cid))
			if c != null:
				row[str(cid)] = metric(w, c, m)
		rows.append(row)
	return rows


# --- Reports ----------------------------------------------------------------------------------------
static func _r(key: String, value: float, unit: String, good_when_up: bool = true) -> Dictionary:
	return {"key": "report.row." + key, "value": value, "unit": unit, "good_when_up": good_when_up}


static func report(w: WorldState, cid: String, id: String) -> Dictionary:
	var c := w.country(cid)
	var rows: Array = []
	var series: Array = []
	match id:
		"economic":
			rows = [_r("gdp", c.gdp_usd_bn(), "usd_bn"), _r("gdp_per_capita", c.gdp_per_capita_usd(), "usd"),
				_r("growth", c.growth_yoy, "pct"), _r("inflation", c.inflation, "pct", false),
				_r("unemployment", c.unemployment, "pct", false), _r("policy_rate", c.policy_rate, "pct", false),
				_r("output_gap", c.output_gap, "pct"), _r("investment", c.investment_rate, "pct"),
				_r("confidence", c.confidence_business, "index")]
			series = ["growth", "inflation", "unemployment", "policy_rate"]
		"fiscal":
			var gdp := maxf(c.nominal_gdp(), 1e-6)
			rows = [_r("revenue", c.revenue / gdp, "pct"), _r("expenditure", c.expenditure / gdp, "pct", false),
				_r("primary_balance", c.primary_balance_ratio(), "pct"), _r("nominal_balance", c.nominal_balance / gdp, "pct"),
				_r("debt", c.debt_ratio(), "pct", false), _r("interest", c.interest_paid / gdp, "pct", false),
				_r("risk_premium", c.risk_premium, "pct", false), _r("available_balance", available_balance(c), "usd_bn"),
				_r("sector_spending", c.sector_spending_ratio, "pct", false)]
			series = ["debt", "primary_balance"]
		"social":
			var soc: Dictionary = c.sectors["society"]
			rows = [_r("poverty", c.poverty, "pct", false), _r("gini", c.gini, "index", false),
				_r("life_expectancy", c.life_expectancy, "years"), _r("food_security", float(soc.get("food_security", 0.0)), "pct"),
				_r("housing_quality", float(soc.get("housing_quality", 0.0)), "index"),
				_r("health_coverage", float(c.sectors["health"].get("coverage", 0.0)), "pct"),
				_r("education_quality", float(c.sectors["education"].get("quality", 1.0)), "index"),
				_r("literacy", float(c.sectors["education"].get("literacy", 0.0)), "pct"),
				_r("programs", float(soc["programs"].size()), "count"), _r("satisfaction", SocietyEngine.weighted_satisfaction(c), "index")]
			series = ["approval", "unemployment"]
		"industrial":
			var meta: Dictionary = c.sectors["meta"]
			var low := 0.0
			for iid in c.sectors["industry"]:
				if float(c.sectors["industry"][iid].get("input_avail", 1.0)) < 0.9:
					low += 1.0
			rows = [_r("industry_index", float(meta.get("industry_index", 1.0)), "index"),
				_r("industry_output", metric(w, c, "industry"), "usd_bn"), _r("industry_constrained", low, "count", false),
				_r("energy_shortage", c.energy_shortage, "pct", false), _r("tech_level", float(c.sectors["tech"].get("level", 0.0)), "index")]
			series = ["growth"]
		"trade":
			rows = [_r("exports", c.exports / maxf(c.fx, 1e-6), "usd_bn"), _r("imports", c.imports / maxf(c.fx, 1e-6), "usd_bn", false),
				_r("current_account", c.current_account / maxf(c.nominal_gdp(), 1e-6), "pct"),
				_r("commodity_balance", c.commodity_balance_adj, "usd_bn"), _r("reserves", c.reserves_usd, "usd_bn"),
				_r("market_access", DiplomacyEngine.market_access(c, w.globals), "pct")]
			series = ["fx"]
		"diplomatic":
			var d: Dictionary = w.globals.get("diplomacy", {})
			var treaties := 0.0
			for t in d.get("treaties", []):
				if cid in t["members"]:
					treaties += 1.0
			var sanctions := 0.0
			for k in d.get("sanctions", {}):
				if str(k).ends_with(">" + cid):
					sanctions += 1.0
			rows = [_r("influence", metric(w, c, "influence"), "index"), _r("treaties", treaties, "count"),
				_r("organizations", float(c.organizations.size()), "count"), _r("sanctions_received", sanctions, "count", false),
				_r("conflicts", float(ConflictEngine.involved(w, cid).size()), "count", false)]
		"military":
			var m: Dictionary = c.sectors["military"]
			rows = [_r("power", float(m.get("power", 0.0)), "index"), _r("military_budget", float(m.get("budget", 0.0)), "usd_bn"),
				_r("mobilized", 1.0 if m.get("mobilized", false) else 0.0, "count", false),
				_r("threat", WorldAI.threat_level(w, c), "index", false)]
		"environmental":
			var env: Dictionary = c.sectors["environment"]
			rows = [_r("emissions", float(env.get("emissions_mt", 0.0)), "mt", false), _r("pm25", float(env.get("pm25", 0.0)), "index", false),
				_r("forest", float(env.get("forest", 0.0)), "pct"), _r("water_stress", float(env.get("water_stress", 0.0)), "pct", false),
				_r("renewable_share", float(c.sectors["energy"].get("renewable_share", 0.0)), "pct"),
				_r("temp_anomaly", float(w.globals.get("climate", {}).get("temp_anomaly", 0.0)), "celsius", false)]
		"ministerial":
			for area in MinistryEngine.MINISTRIES:
				rows.append({"key": "ministry." + area, "value": MinistryEngine.efficiency(c, area), "unit": "index", "good_when_up": true,
					"name": str(c.sectors["ministers"].get(area, {}).get("name", ""))})
	return {"id": id, "rows": rows, "series": series}


## Fiscal space shown on the dashboard ("saldo disponível"): how much more the
## government can borrow this year before exceeding the deficit markets accept
## (deficit tolerance), in USD bn. Negative = already above it.
static func available_balance(c: CountryState) -> float:
	var gdp := maxf(c.nominal_gdp(), 1e-6)
	var room := c.deficit_tolerance * gdp + c.nominal_balance
	return room / maxf(c.fx, 1e-6)


# --- Series ---------------------------------------------------------------------------------------
## Daily buffer for the player (used by the 30-day range).
static func record_daily(w: WorldState) -> void:
	var c := w.player()
	if c == null:
		return
	if not w.globals.has("daily"):
		w.globals["daily"] = {}
	var d: Dictionary = w.globals["daily"]
	var vals := {"approval": c.approval, "inflation": c.inflation, "unemployment": c.unemployment,
		"growth": c.growth_yoy, "debt": c.debt_ratio(), "policy_rate": c.policy_rate}
	for k in vals:
		if not d.has(k):
			d[k] = []
		d[k].append(float(vals[k]))
		while d[k].size() > MAX_DAILY:
			d[k].pop_front()


static func series(w: WorldState, cid: String, key: String, range_id: String) -> Array:
	var n := int(RANGES.get(range_id, -1))
	if range_id == "30d" and cid == w.player_id and w.globals.get("daily", {}).has(key):
		var arr: Array = w.globals["daily"][key]
		return arr.slice(maxi(0, arr.size() - 30))
	var c := w.country(cid)
	var hist: Array = c.history.get(key, [])
	if n < 0 or range_id == "30d":
		return hist.duplicate() if n < 0 else hist.slice(maxi(0, hist.size() - 2))
	return hist.slice(maxi(0, hist.size() - n))


# --- Mandate comparison ---------------------------------------------------------------------------------
const MANDATE_KEYS := {"gdp": true, "growth": true, "inflation": false, "unemployment": false, "debt": false,
	"approval": true, "poverty": false, "hdi": true, "reserves": true, "industry_index": true, "life_expectancy": true}


static func snapshot(w: WorldState, c: CountryState) -> Dictionary:
	return {"gdp": c.gdp_usd_bn(), "growth": c.growth_yoy, "inflation": c.inflation, "unemployment": c.unemployment,
		"debt": c.debt_ratio(), "approval": c.approval, "poverty": c.poverty, "hdi": c.hdi, "reserves": c.reserves_usd,
		"industry_index": float(c.sectors.get("meta", {}).get("industry_index", 1.0)), "life_expectancy": c.life_expectancy,
		"day": w.day_index}


static func mark_mandate_start(w: WorldState) -> void:
	if w.player() != null:
		w.globals["mandate_start"] = snapshot(w, w.player())


static func mandate_comparison(w: WorldState) -> Array:
	var start: Dictionary = w.globals.get("mandate_start", {})
	if start.is_empty():
		return []
	var now := snapshot(w, w.player())
	var rows: Array = []
	for k in MANDATE_KEYS:
		rows.append({"key": "report.row." + k, "start": float(start.get(k, 0.0)), "now": float(now[k]),
			"delta": float(now[k]) - float(start.get(k, 0.0)), "good_when_up": MANDATE_KEYS[k]})
	return rows
