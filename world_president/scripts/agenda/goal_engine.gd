class_name GoalEngine
extends RefCounted
## Government and ministerial goals (WORLD AGENDA 10.4–10.10, WORLD CABINET
## 9.6). A ministerial goal is a goal whose owner is a ministry: there is a
## single list, so the same goal is never counted twice.
##
## Goal fields (10.4): id, title, cat, indicator, initial, target, unit, dir,
## kind ("change" or "maintain"), bound ("below"/"above", maintenance only),
## start_month, deadline_month, priority (1–3), weight, owner ("president" or
## a ministry), status, history [[month, value]], justification, promise,
## budget (authorised, share of GDP a year, informative), revisions, original,
## compliance [months ok, months checked], difficulty, final (0..1 at the end).
## Stored in c.sectors["agenda"], saved with the country.

const STATES := ["not_started", "in_progress", "on_track", "at_risk", "late", "achieved", "partial", "failed", "revised"]
const OPEN := ["not_started", "in_progress", "on_track", "at_risk", "late", "revised"]
const PRIORITY_WEIGHT := {1: 1.0, 2: 1.5, 3: 2.0}
const DIFFICULTY := ["conservative", "moderate", "ambitious", "extreme"]
## Weight multiplier by difficulty (10.10: trivial goals cannot inflate the score).
const DIFFICULTY_WEIGHT := {"conservative": 0.35, "moderate": 1.0, "ambitious": 1.15, "extreme": 1.25}
const HISTORY_MAX := 72
const PRIOR_RISK := {"conservative": 0.15, "moderate": 0.35, "ambitious": 0.6, "extreme": 0.8}
const MAX_OPEN := 40


static func month_index(day: int) -> int:
	var d := SimCalendar.date_of(day)
	return int(d["year"]) * 12 + int(d["month"]) - 1


static func state(c: CountryState, create: bool = true) -> Dictionary:
	if not c.sectors.has("agenda"):
		if not create:
			return {}
		c.sectors["agenda"] = {"goals": {}, "order": [], "next": 1, "plans": [], "credibility": 0.6, "events": []}
	return c.sectors["agenda"]


static func goal(c: CountryState, id: String) -> Dictionary:
	return state(c, false).get("goals", {}).get(id, {})


## Goals filtered by owner ("" = all, "ministers" = any ministry) and by states.
static func goals(c: CountryState, owner: String = "", states: Array = []) -> Array:
	var st := state(c, false)
	var out: Array = []
	for id in st.get("order", []):
		var gl: Dictionary = st["goals"][id]
		if owner == "ministers" and str(gl["owner"]) == "president":
			continue
		if owner != "" and owner != "ministers" and str(gl["owner"]) != owner:
			continue
		if not states.is_empty() and not str(gl["status"]) in states:
			continue
		out.append(gl)
	return out


# --- Creation and feasibility (10.4, 10.7) ------------------------------------------------------
## Feasibility of moving `indicator` from `initial` to `target` in `months`.
## `baseline` (optional) is where the indicator would go by itself, from a
## WORLD FORECAST reference run or the recent trend.
static func feasibility(indicator: String, initial: float, target: float, months: int, kind: String = "change", baseline: float = NAN) -> Dictionary:
	var years := maxf(float(months) / 12.0, 0.25)
	var sc := IndicatorCatalog.yearly_scale(indicator, initial)
	var need := float(IndicatorCatalog.dir(indicator)) * (target - initial)
	if kind == "maintain":
		# Distance between today's value and the bound, in yearly scales.
		need = -need
	var drift := 0.0
	if not is_nan(baseline):
		drift = float(IndicatorCatalog.dir(indicator)) * (baseline - initial)
	var ratio := (need - 0.5 * drift) / maxf(sc * years, 1e-12)
	var cls := "conservative"
	if ratio >= 2.0:
		cls = "extreme"
	elif ratio >= 1.0:
		cls = "ambitious"
	elif ratio >= 0.4:
		cls = "moderate"
	var likely := ceili(maxf(need, 0.0) / maxf(sc * 0.75, 1e-12) * 12.0) if need > 0.0 else 0
	return {"ratio": ratio, "class": cls, "likely_months": mini(likely, 240), "need": need, "drift": drift,
		"wrong_way": need < 0.0 and kind == "change"}


## Builds (without storing) a goal from editor parameters.
static func make(c: CountryState, g: Dictionary, p: Dictionary, day: int) -> Dictionary:
	var ind := str(p.get("indicator", ""))
	if not IndicatorCatalog.has(ind):
		return {"ok": false, "error": "goal.err_indicator"}
	var v0 := IndicatorCatalog.value(c, g, ind)
	if is_nan(v0):
		return {"ok": false, "error": "goal.err_no_data"}
	var months := clampi(int(p.get("months", 24)), 3, 120)
	var kind := "maintain" if str(p.get("kind", "change")) == "maintain" else "change"
	var target := float(p.get("target", v0))
	var spec := IndicatorCatalog.spec(ind)
	var f := feasibility(ind, v0, target, months, kind, float(p.get("baseline", NAN)))
	var gl := {
		"id": "", "title": str(p.get("title", "")).substr(0, 80), "cat": str(spec["cat"]), "indicator": ind,
		"initial": v0, "target": target, "unit": str(spec["unit"]), "dir": int(spec["dir"]), "kind": kind,
		"bound": ("below" if int(spec["dir"]) < 0 else "above") if kind == "maintain" else "",
		"start_month": month_index(day), "deadline_month": month_index(day) + months, "start_day": day,
		"priority": clampi(int(p.get("priority", 2)), 1, 3), "weight": 1.0,
		"owner": str(p.get("owner", "president")), "status": "not_started", "history": [[month_index(day), v0]],
		"justification": str(p.get("justification", "")).substr(0, 240), "promise": bool(p.get("promise", false)),
		"budget": maxf(0.0, float(p.get("budget", 0.0))), "revisions": [], "original": {}, "compliance": [0, 0],
		"difficulty": str(f["class"]), "final": -1.0, "origin": str(p.get("origin", "agenda")), "plan": str(p.get("plan", "")),
		"revision_requested": false,
	}
	gl["weight"] = float(PRIORITY_WEIGHT[gl["priority"]]) * float(DIFFICULTY_WEIGHT[gl["difficulty"]])
	gl["original"] = {"target": target, "deadline_month": gl["deadline_month"], "budget": gl["budget"], "day": day}
	return {"ok": true, "goal": gl, "feasibility": f}


static func add(c: CountryState, g: Dictionary, p: Dictionary, day: int) -> Dictionary:
	var st := state(c)
	if goals(c, "", OPEN).size() >= MAX_OPEN:
		return {"ok": false, "error": "goal.err_too_many"}
	var r := make(c, g, p, day)
	if not r["ok"]:
		return r
	var gl: Dictionary = r["goal"]
	gl["id"] = "G%d" % int(st["next"])
	st["next"] = int(st["next"]) + 1
	st["goals"][gl["id"]] = gl
	st["order"].append(gl["id"])
	DomainEvents.emit_c(c, "government_goal_updated", {"id": str(gl["id"]), "status": "not_started", "change": "created"})
	return {"ok": true, "id": gl["id"], "feasibility": r["feasibility"]}


# --- Progress (10.5, 10.6) -----------------------------------------------------------------
## Raw progress: may be negative (worse than at the start) or above 1 (target
## exceeded). Division by zero: 1 when the target is already met, 0 otherwise.
static func progress_raw(gl: Dictionary, v: float) -> float:
	if str(gl["kind"]) == "maintain":
		var comp: Array = gl["compliance"]
		return float(comp[0]) / float(comp[1]) if int(comp[1]) > 0 else (1.0 if in_bound(gl, v) else 0.0)
	var v0 := float(gl["initial"])
	var tg := float(gl["target"])
	var den := (tg - v0) if int(gl["dir"]) > 0 else (v0 - tg)
	var num := (v - v0) if int(gl["dir"]) > 0 else (v0 - v)
	if absf(den) < 1e-12:
		return 1.0 if num >= -1e-12 else 0.0
	if den < 0.0:
		# Target set in the worsening direction: meeting it means staying at or better than it.
		return 1.0 if (v >= tg if int(gl["dir"]) > 0 else v <= tg) else 0.0
	return num / den


static func progress_shown(gl: Dictionary, v: float) -> float:
	return clampf(progress_raw(gl, v), 0.0, 1.0)


static func in_bound(gl: Dictionary, v: float) -> bool:
	return v <= float(gl["target"]) if str(gl["bound"]) == "below" else v >= float(gl["target"])


static func elapsed(gl: Dictionary, month: int) -> float:
	var span := maxi(int(gl["deadline_month"]) - int(gl["start_month"]), 1)
	return clampf(float(month - int(gl["start_month"])) / float(span), 0.0, 1.0)


## Progress expected at the deadline from the trend of the last 6 months.
static func projected(gl: Dictionary, month: int) -> float:
	var h: Array = gl["history"]
	if str(gl["kind"]) == "maintain" or h.size() < 3:
		return progress_raw(gl, float(h[-1][1])) if not h.is_empty() else 0.0
	var a: Array = h[maxi(0, h.size() - 7)]
	var b: Array = h[-1]
	var dm := maxi(int(b[0]) - int(a[0]), 1)
	var slope := (float(b[1]) - float(a[1])) / float(dm)
	var left := maxi(int(gl["deadline_month"]) - month, 0)
	return progress_raw(gl, float(b[1]) + slope * float(left))


## Risk of missing the goal (9.6), 0..1.
static func risk(gl: Dictionary, month: int) -> float:
	if not str(gl["status"]) in OPEN:
		return 0.0 if str(gl["status"]) == "achieved" else 1.0
	if str(gl["kind"]) == "maintain":
		return clampf((0.95 - progress_raw(gl, 0.0)) * 2.0, 0.0, 1.0) if int(gl["compliance"][1]) > 0 else 0.3
	# Fewer than 3 monthly points means there is no trend yet: use the risk implied by
	# the feasibility class (10.7) instead of "0% progress = 100% risk".
	if (gl["history"] as Array).size() < 3:
		return float(PRIOR_RISK.get(str(gl.get("difficulty", "moderate")), 0.35))
	return clampf(1.0 - projected(gl, month), 0.0, 1.0)


static func status_of(gl: Dictionary, v: float, month: int) -> String:
	if month <= int(gl["start_month"]):
		return "not_started"
	if str(gl["kind"]) == "maintain":
		var share := progress_raw(gl, v)
		return "on_track" if share >= 0.9 else ("at_risk" if share >= 0.6 else "late")
	var p := progress_raw(gl, v)
	var exp := elapsed(gl, month)
	if p >= 1.0:
		return "on_track"
	if month - int(gl["start_month"]) < 3:
		return "in_progress"
	if p >= exp - 0.1:
		return "on_track"
	if p >= exp - 0.35 or projected(gl, month) >= 0.8:
		return "at_risk"
	return "late"


## Final grade at the deadline (0..1; above 1 is capped: exceeding a goal does
## not buy points elsewhere).
static func final_score(gl: Dictionary, v: float) -> float:
	return clampf(progress_raw(gl, v), 0.0, 1.0)


static func final_status(score: float) -> String:
	return "achieved" if score >= 0.999 else ("partial" if score >= 0.5 else "failed")


## Monthly update: history, compliance, status, closing at the deadline.
## Returns events [{kind, id}] (goal_achieved, goal_partial, goal_failed, goal_at_risk).
static func step_month(c: CountryState, g: Dictionary, day: int) -> Array:
	var st := state(c, false)
	if st.is_empty():
		return []
	var month := month_index(day)
	var out: Array = []
	for id in st["order"]:
		var gl: Dictionary = st["goals"][id]
		if not str(gl["status"]) in OPEN:
			continue
		var v := IndicatorCatalog.value(c, g, str(gl["indicator"]))
		if is_nan(v):
			continue
		var h: Array = gl["history"]
		if h.is_empty() or int(h[-1][0]) != month:
			h.append([month, v])
			if h.size() > HISTORY_MAX:
				h.pop_front()
			if str(gl["kind"]) == "maintain":
				gl["compliance"][1] = int(gl["compliance"][1]) + 1
				if in_bound(gl, v):
					gl["compliance"][0] = int(gl["compliance"][0]) + 1
		if month >= int(gl["deadline_month"]):
			gl["final"] = final_score(gl, v)
			gl["status"] = final_status(float(gl["final"]))
			gl["closed_month"] = month
			out.append({"kind": "goal_" + str(gl["status"]), "id": id})
			DomainEvents.emit_c(c, "government_goal_updated", {"id": str(id), "status": str(gl["status"]), "change": "closed"})
			continue
		var before := str(gl["status"])
		gl["status"] = status_of(gl, v, month)
		if gl["status"] in ["at_risk", "late"] and not before in ["at_risk", "late"]:
			out.append({"kind": "goal_at_risk", "id": id})
		if str(gl["status"]) != before:
			DomainEvents.emit_c(c, "government_goal_updated", {"id": str(id), "status": str(gl["status"]), "change": "status"})
	return out


# --- Revision (10.9) ---------------------------------------------------------------------
## Keeps the original promise; frequent revisions without a reason cost credibility.
static func revise(c: CountryState, id: String, target: float, extra_months: int, budget: float, justification: String, day: int) -> Dictionary:
	var gl := goal(c, id)
	if gl.is_empty() or not str(gl["status"]) in OPEN:
		return {"ok": false, "error": "goal.err_closed"}
	var month := month_index(day)
	var rev := {"day": day, "from_target": gl["target"], "to_target": target, "from_deadline": gl["deadline_month"],
		"to_deadline": int(gl["deadline_month"]) + extra_months, "from_budget": gl["budget"], "to_budget": budget,
		"justification": justification.substr(0, 240)}
	gl["revisions"].append(rev)
	gl["target"] = target
	gl["deadline_month"] = maxi(int(gl["deadline_month"]) + clampi(extra_months, -24, 48), month + 1)
	gl["budget"] = maxf(0.0, budget)
	gl["status"] = "revised"
	gl["revision_requested"] = false
	var st := state(c)
	var cost := 0.0
	# Recent revisions without justification reduce credibility; promises weigh more.
	var recent := 0
	for g2 in st["goals"].values():
		for r in g2["revisions"]:
			if day - int(r["day"]) < 365:
				recent += 1
	if justification.strip_edges().length() < 10:
		cost += 0.03
	if recent > 3:
		cost += 0.01 * float(recent - 3)
	if bool(gl["promise"]):
		cost *= 2.0
	st["credibility"] = clampf(float(st["credibility"]) - cost, 0.0, 1.0)
	DomainEvents.emit_c(c, "government_goal_updated", {"id": id, "status": "revised", "change": "revised"})
	return {"ok": true, "credibility_cost": cost}


# --- Plan score (10.10) --------------------------------------------------------------------
## Performance of one goal (0..1): final grade when closed, otherwise the
## progress relative to the time elapsed (no credit before it is due).
static func performance(gl: Dictionary, month: int) -> float:
	if float(gl["final"]) >= 0.0:
		return float(gl["final"])
	var h: Array = gl["history"]
	if h.is_empty():
		return 0.5
	var p := progress_raw(gl, float(h[-1][1]))
	if str(gl["kind"]) == "maintain":
		return clampf(p, 0.0, 1.0)
	var e := maxf(elapsed(gl, month), 0.1)
	return clampf(p / e, 0.0, 1.0)


## Weighted score over goals with weights normalised by category: each
## category present counts equally, so many trivial goals in one category
## cannot lift the plan. Returns {score 0..100, categories, n}.
static func plan_score(c: CountryState, month: int, owner: String = "") -> Dictionary:
	return score_of(goals(c, owner), month)


## Goals that have not started yet (no month elapsed, not closed) are left out:
## they carry no information and would only pull the score towards zero.
static func score_of(list: Array, month: int) -> Dictionary:
	var by_cat := {}
	for gl in list:
		if float(gl["final"]) < 0.0 and month <= int(gl["start_month"]):
			continue
		var cat := str(gl["cat"])
		if not by_cat.has(cat):
			by_cat[cat] = [0.0, 0.0]
		by_cat[cat][0] += float(gl["weight"]) * performance(gl, month)
		by_cat[cat][1] += float(gl["weight"])
	if by_cat.is_empty():
		return {"score": -1.0, "categories": {}, "n": 0}
	var total := 0.0
	var cats := {}
	for cat in by_cat:
		var s := float(by_cat[cat][0]) / maxf(float(by_cat[cat][1]), 1e-9)
		cats[cat] = s * 100.0
		total += s
	return {"score": total / float(by_cat.size()) * 100.0, "categories": cats, "n": list.size()}


# --- Compatibility (10.7) ------------------------------------------------------------------
## Warnings about goals that pull against each other.
static func conflicts(c: CountryState, extra: Dictionary = {}) -> Array:
	var list: Array = goals(c, "", OPEN)
	if not extra.is_empty():
		list.append(extra)
	var want := {}
	for gl in list:
		want[str(gl["indicator"])] = gl
	var out: Array = []
	var debt_down := want.has("debt") and str(want["debt"]["kind"]) == "change"
	if debt_down and (want.has("poverty") or want.has("health_coverage") or want.has("education_quality")):
		out.append("goal.conflict.debt_social")
	if (want.has("inflation") and str(want["inflation"]["kind"]) == "change") and want.has("growth"):
		out.append("goal.conflict.inflation_growth")
	if want.has("primary") and (want.has("private_investment") or want.has("energy_capacity") or want.has("transport")):
		out.append("goal.conflict.primary_investment")
	if want.has("emissions") and want.has("industry_output"):
		out.append("goal.conflict.emissions_industry")
	return out
