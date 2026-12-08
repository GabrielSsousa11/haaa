class_name ForecastEngine
extends RefCounted
## WORLD FORECAST (section 8): consequences of a decision before it is
## approved, computed with the game's own monthly engine
## (SimulationRunner.step_country_month: monetary, sectors, confidence, trade,
## investment, output, inflation, labour, fiscal, population, programs and
## politics), never with separate shortcut formulas.
##
## Flow (8.2): capture an isolated snapshot -> build two copies per scenario
## -> apply the decision to one -> run both for the horizon with the same
## scenario and the same seed -> impact = with - without -> report -> drop the
## copies. Nothing of the live match is written.
##
## Levels of detail (8.10):
##   quick     3 deterministic scenarios (central, favourable, unfavourable)
##   standard  + 8 stochastic pairs   (illustrative spread)
##   advanced  + 24 stochastic pairs  (P10/P50/P90; allows a 10-year horizon)
## Percentiles are shown only with at least MIN_SAMPLES pairs; otherwise the
## spread is labelled illustrative. The work is split in steps of one
## simulated month so the job manager can run it a few milliseconds per frame.

const HORIZONS := [3, 6, 12, 24, 48, 120]
const LEVELS := {"quick": 0, "standard": 8, "advanced": 24}
const MIN_SAMPLES := 20
const MAX_COMPARE := 3
## Metric: [unit, good when up]. "pct" = relative change; "pp" = percentage points.
const METRICS := {
	"gdp": ["pct", true], "inflation": ["pp", false], "unemployment": ["pp", false], "interest": ["pp", false],
	"debt": ["pp", false], "primary": ["pp", true], "nominal": ["pp", true], "revenue": ["pct", true],
	"private_investment": ["pct", true], "poverty": ["pp", false], "approval": ["pp", true], "fx": ["pct", false],
	"industry": ["pct", true], "energy_dependency": ["pp", false],
}
## Metrics drawn as monthly paths (with and without the decision).
const CHART_METRICS := ["gdp", "inflation", "unemployment", "debt", "primary", "approval"]

static var _cache: Dictionary = {}
static var _cache_order: Array = []
const CACHE_SIZE := 12


# --- Metrics ---------------------------------------------------------------------------------
static func metrics(c: CountryState, g: Dictionary) -> Dictionary:
	var industry := 0.0
	for iid in c.sectors.get("industry", {}):
		industry += float(c.sectors["industry"][iid].get("output", 0.0))
	var dep := 0.0
	var ei := MegaprojectEngine.energy_indicators(c, g) if c.sectors.has("energy") and c.sectors.has("resources") else {}
	if not ei.is_empty():
		# Composite: electricity imports (40%) and oil import dependency (60%).
		dep = 0.4 * float(ei["elec_import"]) + 0.6 * float(ei["oil_dependency"])
	return {
		"gdp": c.real_gdp, "inflation": c.inflation, "unemployment": c.unemployment, "interest": c.policy_rate,
		"debt": c.debt_ratio(), "primary": c.primary_balance_ratio(), "nominal": c.nominal_balance_ratio(),
		"revenue": c.revenue, "private_investment": c.investment_rate * c.real_gdp, "poverty": c.poverty,
		"approval": c.approval, "fx": c.fx, "industry": industry, "energy_dependency": dep,
		"_gdp_usd": c.gdp_usd_bn(),
	}


static func diff(base: Dictionary, pol: Dictionary) -> Dictionary:
	var d := {}
	for k in METRICS:
		if str(METRICS[k][0]) == "pct":
			d[k] = float(pol[k]) / maxf(float(base[k]), 1e-12) - 1.0 if absf(float(base[k])) > 1e-12 else 0.0
		else:
			d[k] = float(pol[k]) - float(base[k])
	return d


# --- Decisions -------------------------------------------------------------------------------
## Values that need the live match (company valuation, existing projects) are
## resolved once, read-only, when the job is planned.
static func prepare(w: WorldState, cid: String, decision: Dictionary) -> Dictionary:
	var prep := {}
	match str(decision.get("kind", "")):
		"state_share":
			var co := BusinessEngine.company(w, str(decision.get("company", "")))
			if not co.is_empty():
				var delta := clampf(float(decision.get("share", 0.0)), 0.0, 1.0) - float(co["state_share"])
				var value := MarketEngine.equity_value(w, co)
				var amount := absf(delta) * value * (1.15 if delta > 0.0 else 1.0)
				var c := w.country(cid)
				prep["debt_lcu"] = (amount if delta > 0.0 else -amount) * c.fx
				# Dividends the treasury gains or loses every year (share of GDP).
				prep["revenue_ratio"] = delta * maxf(float(co.get("ni", 0.0)), 0.0) * float(co.get("payout", 0.3)) / maxf(c.gdp_usd_bn(), 1e-6)
				prep["amount_usd"] = amount
		"package":
			var items: Array = []
			for it in decision.get("items", []):
				items.append(prepare(w, cid, it))
			prep["items"] = items
	return prep


static func apply_decision(c: CountryState, g: Dictionary, decision: Dictionary, prep: Dictionary) -> void:
	match str(decision.get("kind", "")):
		"changes":
			PolicyService.apply_changes(c, decision.get("changes", {}))
		"megaproject":
			MegaprojectEngine.insert_approved(c, g, str(decision.get("template", "")), decision.get("cfg", {}))
		"megaproject_action":
			MegaprojectEngine.apply_forecast_action(c, g, str(decision.get("id", "")), str(decision.get("action", "")), decision)
		"investment":
			InfrastructureEngine.start_project(c, str(decision.get("type", "")), decision.get("params", {}), g)
		"state_share":
			c.debt += float(prep.get("debt_lcu", 0.0))
			c.business_revenue_ratio = clampf(c.business_revenue_ratio + float(prep.get("revenue_ratio", 0.0)), -0.03, 0.03)
		"package":
			var items: Array = decision.get("items", [])
			var preps: Array = prep.get("items", [])
			for i in items.size():
				apply_decision(c, g, items[i], preps[i] if i < preps.size() else {})


## Fiscal weight right after the decision (share of GDP per year) and, for
## social programs, the 8.8 cost: direct = beneficiaries x monthly value x
## months; total = direct + administration.
static func static_cost(snap: ForecastSnapshot, decision: Dictionary, prep: Dictionary, horizon: int) -> Dictionary:
	var base := snap.make_country()
	var alt := snap.make_country()
	apply_decision(alt, snap.globals, decision, prep)
	var ratio := FiscalEngine.primary_spending_ratio(alt) - FiscalEngine.primary_spending_ratio(base) \
		- (FiscalEngine.revenue_ratio(alt) - FiscalEngine.revenue_ratio(base))
	var out := {"annual_ratio": ratio, "annual_usd": ratio * base.gdp_usd_bn()}
	var sp := _find_social(decision)
	if not sp.is_empty() and base.sectors.has("society"):
		var r := SocietyEngine.make_program(base, sp)
		if r["ok"]:
			var cost := SocietyEngine.annual_cost_lcu(base, r["program"])
			var dur := int(r["program"]["duration_months"])
			var months := horizon if dur <= 0 else mini(dur, horizon)
			var to_usd := 1.0 / base.lcu_per_usd / 1e9
			out["social"] = {"beneficiaries": float(cost["beneficiaries"]), "direct_year": float(cost["direct"]) * to_usd,
				"admin_year": float(cost["admin"]) * to_usd, "total_year": float(cost["total"]) * to_usd,
				"total_horizon": float(cost["total"]) * to_usd * float(months) / 12.0, "months": months,
				"funding": str(r["program"]["funding"])}
			# Social programmes are paid outside the spending categories: add their cost.
			out["annual_usd"] = float(out["annual_usd"]) + float(out["social"]["total_year"])
			out["annual_ratio"] = float(out["annual_usd"]) / maxf(base.gdp_usd_bn(), 1e-6)
	if str(decision.get("kind", "")) == "megaproject":
		var q := MegaprojectEngine.quote(base, snap.globals, str(decision.get("template", "")), decision.get("cfg", {}))
		out["annual_ratio"] = float(q["annual_public_gdp"])
		out["annual_usd"] = float(q["annual_public"])
		out["project_cost"] = float(q["cost"])
	if prep.has("amount_usd"):
		out["one_off_usd"] = -float(prep["debt_lcu"]) / base.fx
	return out


static func _find_social(decision: Dictionary) -> Dictionary:
	if str(decision.get("kind", "")) == "changes":
		return decision.get("changes", {}).get("social_program", {})
	if str(decision.get("kind", "")) == "package":
		for it in decision.get("items", []):
			var s := _find_social(it)
			if not s.is_empty():
				return s
	return {}


## Which existing institution decides (8.11: no shortcut around Congress,
## budget or central bank).
static func institutional(w: WorldState, cid: String, decision: Dictionary) -> Dictionary:
	var c := w.country(cid)
	match str(decision.get("kind", "")):
		"changes", "package":
			var ch: Dictionary = decision.get("changes", {}) if decision.get("kind") == "changes" else _merged_changes(decision)
			return {"route": "decree" if LegislativeEngine.uses_decree(c) else "congress",
				"probability": LegislativeEngine.approval_probability(c, ch)}
		"megaproject":
			return {"route": "project", "probability": 1.0}
		"state_share":
			return {"route": "executive", "probability": 1.0}
	return {"route": "executive", "probability": 1.0}


static func _merged_changes(decision: Dictionary) -> Dictionary:
	var out := {}
	for it in decision.get("items", []):
		if str(it.get("kind", "")) == "changes":
			for k in it.get("changes", {}):
				var v: Variant = it["changes"][k]
				if v is Dictionary and out.has(k):
					(out[k] as Dictionary).merge(v, true)
				else:
					out[k] = (v as Dictionary).duplicate(true) if v is Dictionary else v
	return out


# --- Jobs -------------------------------------------------------------------------------------
## request: {decision, horizon, level, salt}. Returns a job dictionary that
## step() advances; nothing of the live match is referenced after this call.
static func plan(w: WorldState, request: Dictionary) -> Dictionary:
	var cid: String = request.get("country", w.player_id)
	var level := str(request.get("level", "quick"))
	if not LEVELS.has(level):
		level = "quick"
	var horizon := int(request.get("horizon", 24))
	if not horizon in HORIZONS or (horizon > 48 and level != "advanced"):
		horizon = mini(maxi(horizon, 3), 48)
	var decision: Dictionary = request.get("decision", {})
	var snap := ForecastSnapshot.capture(w, cid)
	var key := hash([snap.fingerprint, var_to_bytes(decision), horizon, level, int(request.get("salt", 0))])
	var job := {"key": key, "snap": snap, "decision": decision.duplicate(true), "prep": prepare(w, cid, decision),
		"horizon": horizon, "level": level, "runs": [], "cursor": 0, "steps_done": 0, "steps_total": 0,
		"status": "running", "result": null, "institutional": institutional(w, cid, decision)}
	if _cache.has(key):
		job["status"] = "done"
		job["result"] = ForecastResult.from_dict(_cache[key])
		job["steps_done"] = 1
		job["steps_total"] = 1
		return job
	var date := SimCalendar.date_of(w.day_index)
	job["month0"] = int(date["month"])
	for sid in ForecastScenario.IDS:
		_add_pair(job, ForecastScenario.make(sid, 0), true)
	var n := int(LEVELS[level])
	for k in n:
		var seed_v := absi(hash([w.seed_value, w.day_index, k, int(request.get("salt", 0))])) % 2147483000 + 1
		_add_pair(job, ForecastScenario.make("central", seed_v), false)
	job["steps_total"] = job["runs"].size() * horizon
	return job


static func _add_pair(job: Dictionary, sc: ForecastScenario, record: bool) -> void:
	var snap: ForecastSnapshot = job["snap"]
	for role in ["base", "policy"]:
		var c := snap.make_country()
		if role == "policy":
			apply_decision(c, snap.globals, job["decision"], job["prep"])
		var series := {}
		if record:
			for k in CHART_METRICS:
				series[k] = []
		job["runs"].append({"c": c, "world": snap.make_world(), "sc": sc, "rng": sc.rng(), "role": role, "m": 0,
			"series": series, "record": record, "end": {}})


## Advances the job for at most budget_usec microseconds (one simulated month
## at a time). Returns true when finished.
static func step(job: Dictionary, budget_usec: int = 6000) -> bool:
	if job["status"] != "running":
		return true
	var t0 := Time.get_ticks_usec()
	var snap: ForecastSnapshot = job["snap"]
	var horizon := int(job["horizon"])
	while int(job["cursor"]) < job["runs"].size():
		var run: Dictionary = job["runs"][int(job["cursor"])]
		var c: CountryState = run["c"]
		var sc: ForecastScenario = run["sc"]
		var m := int(run["m"])
		sc.apply(c, run["world"], m)
		var moy := ((int(job["month0"]) - 1 + m) % 12) + 1
		if moy == 1 and m > 0:
			# New year inside the horizon: the same yearly steps the match runs.
			PopulationEngine.step_year(c)
			SectorRunner.step_year(c)
		SimulationRunner.step_country_month(c, run["world"], snap.anchor, run["rng"], snap.globals, moy)
		PolicyService.step_programs(c)
		for i in 4:
			PoliticalEngine.step_week(c)
		PoliticalEngine.step_month(c)
		if bool(run["record"]):
			var mt := metrics(c, snap.globals)
			for k in CHART_METRICS:
				run["series"][k].append(float(mt[k]))
		run["m"] = m + 1
		job["steps_done"] = int(job["steps_done"]) + 1
		if int(run["m"]) >= horizon:
			run["end"] = metrics(c, snap.globals)
			run["c"] = null  # drop the copy
			job["cursor"] = int(job["cursor"]) + 1
		if Time.get_ticks_usec() - t0 >= budget_usec:
			break
	if int(job["cursor"]) >= job["runs"].size():
		job["result"] = finish(job)
		job["status"] = "done"
		return true
	return false


static func progress(job: Dictionary) -> float:
	return float(job["steps_done"]) / maxf(float(job["steps_total"]), 1.0)


static func cancel(job: Dictionary) -> void:
	job["status"] = "cancelled"
	job["runs"] = []


static func run_sync(w: WorldState, request: Dictionary) -> ForecastResult:
	var job := plan(w, request)
	while not step(job, 1 << 30):
		pass
	return job["result"]


static func finish(job: Dictionary) -> ForecastResult:
	var r := ForecastResult.new()
	var snap: ForecastSnapshot = job["snap"]
	r.decision = job["decision"]
	r.horizon = int(job["horizon"])
	r.level = str(job["level"])
	r.day_index = snap.day_index
	r.institutional = job["institutional"]
	var runs: Array = job["runs"]
	var stoch: Array = []
	for i in range(0, runs.size(), 2):
		var b: Dictionary = runs[i]
		var p: Dictionary = runs[i + 1]
		var d := diff(b["end"], p["end"])
		var sc: ForecastScenario = b["sc"]
		if bool(b["record"]):
			r.impacts[sc.id] = d
			if sc.id == "central":
				r.paths = {"reference": b["series"], "policy": p["series"]}
				# Dynamic fiscal effect: cumulative change of the primary balance.
				var cum := 0.0
				var gdp_usd := float(b["end"]["_gdp_usd"])
				for m in b["series"]["primary"].size():
					cum += (float(p["series"]["primary"][m]) - float(b["series"]["primary"][m])) * gdp_usd / 12.0
				r.fiscal["dynamic_usd"] = cum
		else:
			stoch.append(d)
	r.samples = stoch.size()
	r.illustrative = r.samples < MIN_SAMPLES
	# Spread: percentiles with enough samples; otherwise an illustrative band
	# around the central impact that widens with the horizon.
	var years := float(r.horizon) / 12.0
	var band := {}
	for k in METRICS:
		var vals: Array = []
		for d in stoch:
			vals.append(float(d[k]))
		vals.append(float(r.impacts["central"][k]))
		vals.append(float(r.impacts["favorable"][k]))
		vals.append(float(r.impacts["unfavorable"][k]))
		vals.sort()
		if not r.illustrative:
			r.percentiles[k] = [_pct(vals, 0.1), _pct(vals, 0.5), _pct(vals, 0.9)]
		var cen := float(r.impacts["central"][k])
		var margin := absf(cen) * (0.15 + 0.1 * years)
		band[k] = [minf(float(vals[0]), cen - margin), maxf(float(vals[vals.size() - 1]), cen + margin)]
	r.fiscal["band"] = band
	var st := static_cost(snap, job["decision"], job["prep"], r.horizon)
	for k in st:
		r.fiscal[k] = st[k]
	r.risks = _risks(r)
	r.advice = _advice(r)
	var key: int = job["key"]
	_cache[key] = r.to_dict()
	_cache_order.append(key)
	while _cache_order.size() > CACHE_SIZE:
		_cache.erase(_cache_order.pop_front())
	return r


static func _pct(sorted_vals: Array, q: float) -> float:
	var idx := clampf(q * float(sorted_vals.size() - 1), 0.0, float(sorted_vals.size() - 1))
	var lo := int(floor(idx))
	var hi := mini(lo + 1, sorted_vals.size() - 1)
	return lerpf(float(sorted_vals[lo]), float(sorted_vals[hi]), idx - float(lo))


static func clear_cache() -> void:
	_cache.clear()
	_cache_order.clear()


# --- Risks and explanation (Loc-free: [severity, key, args]; numbers as [format, value]) -------
static func _risks(r: ForecastResult) -> Array:
	var out: Array = []
	var c: Dictionary = r.impacts["central"]
	var u: Dictionary = r.impacts["unfavorable"]
	if float(c["debt"]) > 0.02:
		out.append(["bad", "forecast.risk.debt", {"value": ["pp2", float(c["debt"])]}])
	if float(c["primary"]) < -0.01:
		out.append(["warn", "forecast.risk.deficit", {"value": ["pp2", float(c["primary"])]}])
	if float(c["inflation"]) > 0.005:
		out.append(["warn", "forecast.risk.inflation", {"value": ["pp2", float(c["inflation"])]}])
	if float(c["approval"]) < -0.02:
		out.append(["warn", "forecast.risk.approval", {"value": ["pp2", float(c["approval"])]}])
	if float(c["gdp"]) > 0.0 and float(u["gdp"]) < 0.0:
		out.append(["warn", "forecast.risk.downside", {"value": ["signed_pct2", float(u["gdp"])]}])
	if float(c["energy_dependency"]) > 0.01:
		out.append(["warn", "forecast.risk.energy", {"value": ["pp2", float(c["energy_dependency"])]}])
	if float(r.institutional.get("probability", 1.0)) < 0.5:
		out.append(["warn", "forecast.risk.congress", {"value": ["pct0", float(r.institutional["probability"])]}])
	if r.horizon >= 48:
		out.append(["info", "forecast.risk.long", {}])
	return out


static func _advice(r: ForecastResult) -> Array:
	var out: Array = []
	var c: Dictionary = r.impacts["central"]
	var f: Dictionary = r.fiscal
	if absf(float(f.get("annual_ratio", 0.0))) > 1e-5:
		out.append(["warn" if float(f["annual_ratio"]) > 0.0 else "good", "forecast.adv.cost",
			{"value": ["pct", absf(float(f["annual_ratio"]))], "dir": "cost" if float(f["annual_ratio"]) > 0.0 else "saving"}])
	out.append(["good" if float(c["gdp"]) >= 0.0 else "warn", "forecast.adv.gdp", {"value": ["signed_pct2", float(c["gdp"])], "months": r.horizon}])
	if absf(float(c["private_investment"])) > 0.001:
		out.append(["info", "forecast.adv.investment", {"value": ["signed_pct2", float(c["private_investment"])]}])
	if absf(float(c["revenue"])) > 0.001:
		out.append(["info", "forecast.adv.revenue", {"value": ["signed_pct2", float(c["revenue"])]}])
	if absf(float(c["interest"])) > 0.0005:
		out.append(["info", "forecast.adv.interest", {"value": ["pp2", float(c["interest"])]}])
	if absf(float(c["unemployment"])) > 0.0005:
		out.append(["good" if float(c["unemployment"]) < 0.0 else "warn", "forecast.adv.unemployment", {"value": ["pp2", float(c["unemployment"])]}])
	out.append(["good" if float(c["debt"]) <= 0.0 else "warn", "forecast.adv.debt", {"value": ["pp2", float(c["debt"])]}])
	if absf(float(c["poverty"])) > 0.0005:
		out.append(["good" if float(c["poverty"]) < 0.0 else "warn", "forecast.adv.poverty", {"value": ["pp2", float(c["poverty"])]}])
	if absf(float(c["approval"])) > 0.002:
		out.append(["good" if float(c["approval"]) > 0.0 else "warn", "forecast.adv.approval", {"value": ["pp2", float(c["approval"])]}])
	var fav := float(r.impacts["favorable"]["gdp"])
	var unf := float(r.impacts["unfavorable"]["gdp"])
	if signf(fav) != signf(unf) and absf(fav - unf) > 0.001:
		out.append(["warn", "forecast.adv.depends", {}])
	out.append(["info", "forecast.adv.not_guaranteed", {}])
	return out


# --- Comparison of up to three proposals (8.9) ------------------------------------------------
## Side-by-side table; never picks a winner for the player.
static func compare(results: Array) -> Dictionary:
	var rows := {}
	for k in METRICS:
		var vals: Array = []
		for r in results.slice(0, MAX_COMPARE):
			vals.append((r as ForecastResult).central(k))
		rows[k] = vals
	var notes: Array = []
	for r in results.slice(0, MAX_COMPARE):
		var res := r as ForecastResult
		var best: Array = []
		var worst: Array = []
		for k in METRICS:
			var v := res.central(k)
			var good_up := bool(METRICS[k][1])
			var good := v > 0.0 if good_up else v < 0.0
			var size := absf(v) * (1.0 if str(METRICS[k][0]) == "pp" else 0.5)
			if size < 0.0005:
				continue
			if good:
				best.append([size, k])
			else:
				worst.append([size, k])
		best.sort()
		best.reverse()
		worst.sort()
		worst.reverse()
		notes.append({"pros": best.slice(0, 3).map(func(x: Array) -> String: return str(x[1])),
			"cons": worst.slice(0, 3).map(func(x: Array) -> String: return str(x[1])),
			"cost": float(res.fiscal.get("annual_usd", 0.0)), "risks": res.risks.size()})
	return {"rows": rows, "notes": notes}


# --- Saved studies (a file of their own: the match and its saves are untouched) ---------------
static var studies_path := "user://forecast_studies.json"


static func _load_studies() -> Dictionary:
	if not FileAccess.file_exists(studies_path):
		return {}
	var f := FileAccess.open(studies_path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
	return parsed if parsed is Dictionary else {}


static func studies(w: WorldState) -> Array:
	return _load_studies().get("%d_%s" % [w.seed_value, w.player_id], [])


static func save_study(w: WorldState, title: String, r: ForecastResult) -> void:
	var all := _load_studies()
	var key := "%d_%s" % [w.seed_value, w.player_id]
	var list: Array = all.get(key, [])
	var d := r.to_dict()
	d.erase("paths")  # keep the file small; paths are recomputed on demand
	list.append({"title": title.substr(0, 80), "day": w.day_index, "result": d})
	while list.size() > 20:
		list.pop_front()
	all[key] = list
	var f := FileAccess.open(studies_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(all))


static func delete_study(w: WorldState, index: int) -> void:
	var all := _load_studies()
	var key := "%d_%s" % [w.seed_value, w.player_id]
	var list: Array = all.get(key, [])
	if index >= 0 and index < list.size():
		list.remove_at(index)
	all[key] = list
	var f := FileAccess.open(studies_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(all))
