class_name LegacyEngine
extends RefCounted
## WORLD LEGACY (section 11): historical evaluation of the player's terms.
##
## Storage (player country only): c.sectors["legacy"] =
##   current: {start_day, limited, snap, peers, done_projects, acc, months}
##   terms:   [records]   (never rewritten)
##   achievements: {id: {day, term}}
##   streaks: {id: months}
## Local gallery across matches: user://legacy_gallery.json (gallery_path).
##
## Dimension scores are 0..100 with 50 = no change. Each indicator change is
## normalised: melhoria = direção × (final − inicial) / escala, where the scale
## is the plausible yearly change × years (IndicatorCatalog), passed through
## tanh so no score can explode. "Final" values of monthly indicators use the
## average of the final value and the term average (11.6), so a spending spree
## in the last months does not buy a high score. The economy dimension is
## measured against comparable countries and the world (11.5): luck shared by
## everyone is not competence. Ratings are internal game ratings.

const DIMENSIONS := ["economy", "fiscal", "social", "infrastructure", "industry_tech", "diplomacy", "security", "institutional", "goals"]
## 11.3 suggested weights (configurable through ModelParams-like overrides in globals["legacy_weights"]).
const DEFAULT_WEIGHTS := {"economy": 0.20, "fiscal": 0.15, "social": 0.20, "infrastructure": 0.10, "industry_tech": 0.10,
	"diplomacy": 0.10, "security": 0.05, "institutional": 0.05, "goals": 0.05}
const DIM_INDICATORS := {
	"economy": ["unemployment", "private_investment", "productivity"],
	"fiscal": ["debt", "primary", "spending_efficiency"],
	"social": ["poverty", "inequality", "health_coverage", "education_quality", "housing"],
	"infrastructure": ["transport", "energy_capacity", "sanitation", "ports", "hospitals"],
	"industry_tech": ["industry_output", "industry_capacity", "exports", "research", "tech_level"],
	"diplomacy": ["market_access", "treaties", "organizations"],
	"security": ["crime"],
	"institutional": [],
	"goals": [],
}
## Indicators averaged over the term (sustainability, 11.6).
const AVERAGED := ["growth", "inflation", "unemployment", "primary", "debt", "approval", "private_investment"]
const BANDS := [[95, "exceptional"], [85, "high"], [70, "successful"], [55, "moderate"], [40, "struggling"], [20, "low"], [0, "crisis"]]
const SNAPSHOT := ["growth", "inflation", "unemployment", "debt", "primary", "poverty", "inequality", "industry_capacity",
	"industry_output", "energy_capacity", "transport", "crime", "market_access", "treaties", "approval", "private_investment",
	"productivity", "spending_efficiency", "health_coverage", "education_quality", "housing", "sanitation", "ports", "hospitals",
	"exports", "research", "tech_level", "organizations", "emissions", "energy_dependency", "fdi"]
const TERMS_MAX := 40
const GALLERY_MAX := 60

static var gallery_path := "user://legacy_gallery.json"


static func st(c: CountryState, create: bool = true) -> Dictionary:
	if not c.sectors.has("legacy"):
		if not create:
			return {}
		c.sectors["legacy"] = {"current": {}, "terms": [], "achievements": {}, "streaks": {}}
	return c.sectors["legacy"]


static func weights(w: WorldState) -> Dictionary:
	var out := DEFAULT_WEIGHTS.duplicate()
	var o: Dictionary = w.globals.get("legacy_weights", {})
	for k in o:
		if out.has(k):
			out[k] = maxf(float(o[k]), 0.0)
	var tot := 0.0
	for k in out:
		tot += float(out[k])
	for k in out:
		out[k] = float(out[k]) / maxf(tot, 1e-9)
	return out


# --- Snapshot (11.2) ---------------------------------------------------------------------------
static func snapshot(w: WorldState, c: CountryState) -> Dictionary:
	var s := {}
	for k in SNAPSHOT:
		var v := IndicatorCatalog.value(c, w.globals, k)
		if not is_nan(v):
			s[k] = v
	s["real_gdp"] = c.real_gdp
	s["gdp_pc"] = c.real_gdp / maxf(c.population, 1.0) * 1e6
	s["hdi"] = c.hdi
	s["stability"] = c.stability
	s["corruption"] = float(c.sectors.get("security", {}).get("corruption", 0.0))
	s["plan"] = str(GoalEngine.state(c, false).get("term", {}).get("plan", ""))
	return s


## Comparable countries: the 8 closest in GDP per capita (log distance).
static func peers(w: WorldState, c: CountryState) -> Dictionary:
	var mine := log(maxf(c.gdp_usd_bn() / maxf(c.population, 1.0), 1e-12))
	var list: Array = []
	for cid in w.country_order:
		if cid == c.id:
			continue
		var o := w.country(cid)
		if o == null:
			continue
		list.append([absf(log(maxf(o.gdp_usd_bn() / maxf(o.population, 1.0), 1e-12)) - mine), cid])
	list.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var out := {}
	for x in list.slice(0, 8):
		out[str(x[1])] = w.country(str(x[1])).real_gdp
	return out


static func world_real_gdp(w: WorldState) -> float:
	# Real GDP indices of countries are in their own units: weight their growth by USD size.
	var t := 0.0
	for cid in w.country_order:
		t += w.country(cid).gdp_usd_bn()
	return t


## Starts the record of a term. `limited` marks a record that starts from an
## update of an old save (11.2): no history is invented.
static func begin_term(w: WorldState, c: CountryState, limited: bool) -> void:
	var s := st(c)
	var done: Array = []
	for p in MegaprojectEngine.projects(c, ["done"]):
		done.append(str(p["id"]))
	var world_g := {}
	for cid in w.country_order:
		world_g[cid] = w.country(cid).real_gdp
	s["current"] = {"start_day": w.day_index, "limited": limited, "snap": snapshot(w, c), "peers": peers(w, c),
		"world": world_g, "world_w": _world_weights(w), "done_projects": done, "acc": {}, "months": 0, "crises": 0, "shock": 0.0,
		"cab_perf": [], "spend0": c.expenditure_ratio()}


static func _world_weights(w: WorldState) -> Dictionary:
	var out := {}
	var tot := world_real_gdp(w)
	for cid in w.country_order:
		out[cid] = w.country(cid).gdp_usd_bn() / maxf(tot, 1e-9)
	return out


## Monthly: averages, crisis months, external shocks, achievement streaks.
## Returns achievement events.
static func step_month(w: WorldState, c: CountryState) -> Array:
	var s := st(c)
	if (s["current"] as Dictionary).is_empty():
		# A save from before the expansion starts its record now (limited) unless
		# the match itself has just begun.
		begin_term(w, c, w.day_index > 62)
	var cur: Dictionary = s["current"]
	cur["months"] = int(cur["months"]) + 1
	for k in AVERAGED:
		var v := IndicatorCatalog.value(c, w.globals, k)
		if not is_nan(v):
			cur["acc"][k] = float(cur["acc"].get(k, 0.0)) + v
			cur["acc"]["n_" + k] = int(cur["acc"].get("n_" + k, 0)) + 1
	if c.growth_yoy < -0.01 or c.in_default or c.energy_shortage > 0.05 or c.inflation > 0.2:
		cur["crises"] = int(cur["crises"]) + 1
	cur["shock"] = float(cur["shock"]) + clampf(float(w.world.get("risk_aversion", 0.0)) * 2.0 + maxf(0.0, float(w.world.get("oil_price_index", 1.0)) - 1.3), 0.0, 1.0)
	var cs := CabinetEngine.summary(c) if c.sectors.has("ministers") else {}
	if not cs.is_empty() and float(cs.get("performance", -1.0)) >= 0.0:
		cur["cab_perf"].append(float(cs["performance"]))
		if cur["cab_perf"].size() > 60:
			cur["cab_perf"].pop_front()
	return LegacyAchievements.step(w, c, s)


static func average(cur: Dictionary, k: String, fallback: float) -> float:
	var n := int(cur.get("acc", {}).get("n_" + k, 0))
	return float(cur["acc"][k]) / float(n) if n > 0 else fallback


# --- Scoring (11.3–11.7) ------------------------------------------------------------------------
## Dimension scores of the current term "if it ended today" (or at closing).
static func evaluate(w: WorldState, c: CountryState) -> Dictionary:
	var s := st(c)
	var cur: Dictionary = s["current"]
	if cur.is_empty():
		begin_term(w, c, w.day_index > 62)
		cur = s["current"]
	var snap0: Dictionary = cur["snap"]
	var now := snapshot(w, c)
	var years := maxf(float(int(cur["months"])) / 12.0, 0.25)
	var dims := {}
	var details := {}
	for d in DIMENSIONS:
		var parts: Array = []
		for ind in DIM_INDICATORS[d]:
			if not snap0.has(ind) or not now.has(ind):
				continue
			var fin := float(now[ind])
			if ind in AVERAGED:
				fin = 0.5 * fin + 0.5 * average(cur, ind, fin)
			# At least one year of plausible change: short terms are not hypersensitive to noise.
			parts.append([ind, IndicatorCatalog.normalized_change(ind, float(snap0[ind]), fin, maxf(years, 1.0))])
		details[d] = parts
		var sum := 0.0
		for x in parts:
			sum += float(x[1])
		var base := sum / float(parts.size()) if not parts.is_empty() else 0.0
		dims[d] = base
	# Economy: growth against comparable countries and the world (11.5).
	var ctx := context(w, c, cur)
	var avg_infl := average(cur, "inflation", c.inflation)
	var infl_pen := tanh(maxf(0.0, avg_infl - (c.inflation_target + 0.02)) / 0.05)
	dims["economy"] = clampf(0.45 * float(ctx["relative"]) + 0.35 * float(dims["economy"]) - 0.2 * infl_pen + 0.1 * float(ctx["world_adj"]), -1.0, 1.0)
	# Fiscal: penalty when the last months are clearly worse than the term average (end-of-term spree).
	var prim_avg := average(cur, "primary", c.primary_balance_ratio())
	var spree := maxf(0.0, prim_avg - c.primary_balance_ratio() - 0.01)
	dims["fiscal"] = clampf(float(dims["fiscal"]) - tanh(spree / 0.02) * 0.5 - (0.2 if c.in_default else 0.0), -1.0, 1.0)
	# Institutional: stability, corruption and average approval.
	var inst := 0.0
	inst += tanh((c.stability - float(snap0.get("stability", c.stability))) / 0.1)
	inst += tanh((float(snap0.get("corruption", 0.0)) - float(now.get("corruption", 0.0))) / 0.05)
	inst += tanh((average(cur, "approval", c.approval) - 0.45) / 0.15)
	dims["institutional"] = inst / 3.0
	# Social adds human development.
	dims["social"] = (float(dims["social"]) * 4.0 + tanh((c.hdi - float(snap0.get("hdi", c.hdi))) / maxf(0.005 * years, 0.002))) / 5.0
	# Infrastructure adds completed megaprojects.
	var completed := projects_completed(c, cur).size()
	dims["infrastructure"] = clampf(float(dims["infrastructure"]) + 0.15 * float(completed), -1.0, 1.0)
	# Goals: plan performance of the term (neutral without a plan).
	var ag := AgendaEngine.term_evaluation(c, w.day_index) if c.sectors.has("agenda") else {"score": -1.0}
	dims["goals"] = (float(ag["score"]) - 50.0) / 50.0 if float(ag["score"]) >= 0.0 else 0.0
	var wts := weights(w)
	var scores := {}
	var total := 0.0
	for d in DIMENSIONS:
		var sc := clampf(50.0 + 50.0 * float(dims[d]), 0.0, 100.0)
		scores[d] = sc
		total += float(wts[d]) * sc
	return {"scores": scores, "total": total, "band": band(total), "details": details, "context": ctx, "years": years,
		"limited": bool(cur.get("limited", false)), "projects": completed, "weights": wts}


## Growth of the country vs comparable countries and the world over the term
## (annualised, real). relative = tanh(excess / 2 p.p.).
static func context(w: WorldState, c: CountryState, cur: Dictionary) -> Dictionary:
	var years := maxf(float(int(cur["months"])) / 12.0, 0.25)
	var g0 := float(cur["snap"].get("real_gdp", c.real_gdp))
	var mine := pow(maxf(c.real_gdp / maxf(g0, 1e-9), 1e-6), 1.0 / years) - 1.0
	var pg := 0.0
	var pn := 0
	for cid in cur.get("peers", {}):
		var o := w.country(str(cid))
		var o0 := float(cur["peers"][cid])
		if o != null and o0 > 0.0:
			pg += pow(maxf(o.real_gdp / o0, 1e-6), 1.0 / years) - 1.0
			pn += 1
	var peer := pg / float(pn) if pn > 0 else mine
	var wg := 0.0
	var ww: Dictionary = cur.get("world_w", {})
	for cid in cur.get("world", {}):
		var o2 := w.country(str(cid))
		var x0 := float(cur["world"][cid])
		if o2 != null and x0 > 0.0:
			wg += float(ww.get(cid, 0.0)) * (pow(maxf(o2.real_gdp / x0, 1e-6), 1.0 / years) - 1.0)
	var shock := float(cur.get("shock", 0.0)) / maxf(float(int(cur["months"])), 1.0)
	return {"growth": mine, "peers": peer, "world": wg, "relative": tanh((mine - peer) / 0.02),
		# A world recession (or shock) gives a little credit for holding up; a boom gives none.
		"world_adj": clampf(-wg / 0.02, -1.0, 1.0) * 0.5 + shock * 0.5, "shock": shock}


static func projects_completed(c: CountryState, cur: Dictionary) -> Array:
	var before: Array = cur.get("done_projects", [])
	return MegaprojectEngine.projects(c, ["done"]).filter(func(p: Dictionary) -> bool: return not str(p["id"]) in before)


static func band(score: float) -> String:
	for b in BANDS:
		if score >= float(b[0]):
			return str(b[1])
	return "crisis"


# --- Closing (11.9–11.10) ----------------------------------------------------------------------
## Registers the term (report + record + gallery) and starts the next one.
## Nothing else in the match is touched: projects, companies, markets and
## the economy continue as they are.
static func close_term(w: WorldState, c: CountryState, reason: String, agenda_rec: Dictionary) -> Dictionary:
	var s := st(c)
	var ev := evaluate(w, c)
	var cur: Dictionary = s["current"]
	var end_snap := snapshot(w, c)
	var achieved: Array = []
	for id in s["achievements"]:
		if int(s["achievements"][id].get("day", -1)) >= int(cur["start_day"]):
			achieved.append(id)
	var fdi0 := float(cur["snap"].get("fdi", 0.0))
	var rec := {"index": s["terms"].size() + 1, "country": c.id, "ruler": str(w.globals.get("options", {}).get("leader_name", "")),
		"start_day": int(cur["start_day"]), "end_day": w.day_index, "months": int(cur["months"]), "reason": reason,
		"score": float(ev["total"]), "band": str(ev["band"]), "scores": ev["scores"], "limited": bool(cur.get("limited", false)),
		"start": cur["snap"], "end": end_snap, "context": ev["context"], "achievements": achieved,
		"projects": projects_completed(c, cur).map(func(p: Dictionary) -> String: return project_label(p)),
		"investments": maxi(int(float(end_snap.get("fdi", fdi0)) - fdi0), 0),
		"promises": agenda_rec.get("promises", {}), "plan_score": float(agenda_rec.get("score", -1.0)),
		"crises": int(cur.get("crises", 0)), "mode": GameModes.mode(w), "advantages": advantages(w),
		"highlights": highlights(ev), "difficulties": difficulties(ev, cur)}
	s["terms"].append(rec)
	if s["terms"].size() > TERMS_MAX:
		s["terms"].pop_front()
	save_to_gallery(w, rec)
	begin_term(w, c, false)
	return rec


static func project_label(p: Dictionary) -> String:
	var n := str(p.get("name", ""))
	return n if n != "" else str(p.get("template", ""))


## Sandbox options that change the difficulty (there are no paid advantages in the game).
static func advantages(w: WorldState) -> Array:
	var o := GameModes.options(w)
	var out: Array = []
	if GameModes.mode(w) == "sandbox":
		for k in ["extra_reserves_usd_bn", "instant_construction"]:
			if o.has(k) and (float(o[k]) > 0.0 if typeof(o[k]) != TYPE_BOOL else bool(o[k])):
				out.append(k)
		for k in ["budget_limits", "random_events", "elections"]:
			if o.has(k) and not bool(o[k]):
				out.append("no_" + k)
	return out


static func highlights(ev: Dictionary) -> Array:
	var list: Array = []
	for d in ev["scores"]:
		list.append([d, float(ev["scores"][d])])
	list.sort_custom(func(a: Array, b: Array) -> bool: return float(a[1]) > float(b[1]))
	return list.slice(0, 3).filter(func(x: Array) -> bool: return float(x[1]) > 55.0).map(func(x: Array) -> String: return str(x[0]))


static func difficulties(ev: Dictionary, cur: Dictionary) -> Array:
	var list: Array = []
	for d in ev["scores"]:
		list.append([d, float(ev["scores"][d])])
	list.sort_custom(func(a: Array, b: Array) -> bool: return float(a[1]) < float(b[1]))
	var out: Array = list.slice(0, 3).filter(func(x: Array) -> bool: return float(x[1]) < 45.0).map(func(x: Array) -> String: return str(x[0]))
	if int(cur.get("crises", 0)) >= 6:
		out.append("crises")
	return out


# --- Gallery (11.9) ----------------------------------------------------------------------------
static func gallery() -> Array:
	if not FileAccess.file_exists(gallery_path):
		return []
	var f := FileAccess.open(gallery_path, FileAccess.READ)
	if f == null:
		return []
	var data = JSON.parse_string(f.get_as_text())
	return data if data is Array else []


static func save_to_gallery(w: WorldState, rec: Dictionary) -> void:
	var list := gallery()
	var entry := rec.duplicate(true)
	entry["seed"] = w.seed_value
	entry["key"] = "%d|%s|%d" % [w.seed_value, str(rec["country"]), int(rec["start_day"])]
	list = list.filter(func(x) -> bool: return x is Dictionary and str(x.get("key", "")) != str(entry["key"]))
	list.append(entry)
	while list.size() > GALLERY_MAX:
		list.pop_front()
	var f := FileAccess.open(gallery_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(list))


static func gallery_of(realistic: bool) -> Array:
	return gallery().filter(func(x: Dictionary) -> bool: return (str(x.get("mode", "realista")) != "sandbox") == realistic)
