class_name AgendaEngine
extends RefCounted
## WORLD AGENDA (section 10): government plan per term, templates, promises,
## term evaluation. Goals themselves live in GoalEngine (shared with the
## ministerial goals of WORLD CABINET).
##
## Storage: c.sectors["agenda"] (GoalEngine.state) gains
##   term:  {index, start_day, plan, skipped}
##   terms: [{index, start_day, end_day, reason, score, categories, goals, promises, credibility}]
##   plans: [{id, term, template, day, goals: [ids], status}]
##
## Promises (10.8): a goal flagged `promise` affects credibility when it
## closes, weighted by its priority/difficulty weight and reduced when a
## verifiable external shock hit it or when the government spent the budget
## it authorised (effort). Credibility and the progress of open promises add
## a bounded term to approval (ElectionEngine.sector_factors["agenda"]).

const TEMPLATES := {
	"growth": [["growth", 3], ["unemployment", 3], ["private_investment", 2], ["inflation", 2, "maintain"]],
	"fiscal": [["primary", 3], ["debt", 3], ["spending_efficiency", 2], ["inflation", 2, "maintain"]],
	"social": [["poverty", 3], ["health_coverage", 3], ["education_quality", 2], ["inequality", 2]],
	"infrastructure": [["transport", 3], ["energy_capacity", 3], ["sanitation", 2], ["ports", 1]],
	"industry": [["industry_output", 3], ["exports", 2], ["fdi", 2], ["research", 1]],
	"sustainable": [["emissions", 3], ["energy_dependency", 2], ["growth", 2], ["health_coverage", 1]],
	"balanced": [["growth", 2], ["debt", 2], ["poverty", 2], ["transport", 1], ["education_quality", 1]],
}
## Share of a "moderate" yearly effort proposed by the templates (10.7 class
## "moderate" lies between 0.4 and 1 yearly scale).
const TEMPLATE_EFFORT := 0.6
const CRED_ACHIEVED := 0.04
const CRED_PARTIAL := 0.01
const CRED_FAILED := -0.06
const APPROVAL_MAX := 0.03
const TERMS_MAX := 30


static func st(c: CountryState) -> Dictionary:
	var s := GoalEngine.state(c)
	if not s.has("term"):
		s["term"] = {"index": 1, "start_day": -1, "plan": "", "skipped": false}
	if not s.has("terms"):
		s["terms"] = []
	return s


static func term(c: CountryState, day: int) -> Dictionary:
	var t: Dictionary = st(c)["term"]
	if int(t["start_day"]) < 0:
		t["start_day"] = day
	return t


static func term_months(c: CountryState) -> int:
	return clampi(c.term_years * 12 if c.has_elections() else 48, 12, 120)


## Months left in the current term (elections) or in a 4-year review cycle.
static func months_left(c: CountryState, day: int) -> int:
	if c.has_elections():
		return maxi(c.months_to_election, 3)
	var t := term(c, day)
	return maxi(term_months(c) - (GoalEngine.month_index(day) - GoalEngine.month_index(int(t["start_day"]))), 3)


## Read-only (does not create the agenda state).
static func needs_plan(c: CountryState, _day: int) -> bool:
	var t: Dictionary = GoalEngine.state(c, false).get("term", {})
	return str(t.get("plan", "")) == "" and not bool(t.get("skipped", false))


static func current_plan(c: CountryState) -> Dictionary:
	var s := GoalEngine.state(c, false)
	var pid := str(s.get("term", {}).get("plan", ""))
	if pid == "":
		return {}
	for p in s.get("plans", []):
		if str(p["id"]) == pid:
			return p
	return {}


## Draft goals of a template, each with a moderate target over the remaining
## term. Indicators without data are skipped.
static func template_drafts(c: CountryState, g: Dictionary, tid: String, day: int) -> Array:
	var out: Array = []
	var months := months_left(c, day)
	for row in TEMPLATES.get(tid, []):
		var ind := str(row[0])
		var v0 := IndicatorCatalog.value(c, g, ind)
		if is_nan(v0):
			continue
		var kind := str(row[2]) if row.size() > 2 else "change"
		var target := v0
		if kind == "maintain":
			target = maxf(c.inflation_target + 0.01, v0) if ind == "inflation" else v0
		else:
			target = v0 + float(IndicatorCatalog.dir(ind)) * TEMPLATE_EFFORT * IndicatorCatalog.yearly_scale(ind, v0) * float(months) / 12.0
			target = _sane(ind, target, v0)
		var f := GoalEngine.feasibility(ind, v0, target, months, kind)
		out.append({"indicator": ind, "target": target, "months": months, "kind": kind, "priority": int(row[1]),
			"owner": "president", "initial": v0, "feasibility": f, "include": true})
	return out


static func _sane(ind: String, v: float, v0: float) -> float:
	# A template never proposes cutting a lower-is-better indicator by more than 40%.
	if IndicatorCatalog.dir(ind) < 0 and v0 > 0.0:
		v = maxf(v, v0 * 0.6)
	match IndicatorCatalog.unit(ind):
		"rate", "gini":
			if ind in ["primary", "nominal", "growth"]:
				return v
			return clampf(v, 0.0, 1.0) if ind != "debt" else maxf(v, 0.0)
		"count":
			return float(ceili(maxf(v, 0.0)))
	return maxf(v, 0.0)


## Creates the plan of the current term from drafts (the player may edit or
## drop any of them). Returns {ok, id, goals}.
static func create_plan(c: CountryState, g: Dictionary, tid: String, drafts: Array, day: int, promises: bool = false) -> Dictionary:
	var s := st(c)
	var t := term(c, day)
	if str(t["plan"]) != "":
		return {"ok": false, "error": "agenda.err_has_plan"}
	var pid := "P%d" % (s["plans"].size() + 1)
	var ids: Array = []
	for d in drafts:
		if not bool(d.get("include", true)):
			continue
		var params: Dictionary = (d as Dictionary).duplicate()
		params["plan"] = pid
		params["origin"] = "plan"
		params["promise"] = bool(d.get("promise", promises))
		var r := GoalEngine.add(c, g, params, day)
		if r["ok"]:
			ids.append(str(r["id"]))
	s["plans"].append({"id": pid, "term": int(t["index"]), "template": tid, "day": day, "goals": ids, "status": "active"})
	t["plan"] = pid
	t["skipped"] = false
	return {"ok": true, "id": pid, "goals": ids}


static func skip_plan(c: CountryState, day: int) -> void:
	term(c, day)["skipped"] = true


## Goals of the current plan, promises (plan goals flagged as promise plus any
## other promise goal) and goals by category group.
static func plan_goals(c: CountryState) -> Array:
	var p := current_plan(c)
	return GoalEngine.goals(c).filter(func(gl: Dictionary) -> bool: return not p.is_empty() and str(gl.get("plan", "")) == str(p["id"]))


static func promise_goals(c: CountryState, open_only: bool = false) -> Array:
	return GoalEngine.goals(c, "", GoalEngine.OPEN if open_only else []).filter(func(gl: Dictionary) -> bool: return bool(gl["promise"]))


## 10.11 "Metas econômicas" / "Metas sociais": development goals (infrastructure,
## technology, diplomacy) are listed with the economic ones.
const GROUPS := {"economic": ["economy", "fiscal", "industry", "infrastructure", "technology", "diplomacy"],
	"social": ["society", "politics"]}


static func goals_of_group(c: CountryState, group: String) -> Array:
	var cats: Array = GROUPS.get(group, [])
	return GoalEngine.goals(c).filter(func(gl: Dictionary) -> bool: return str(gl["cat"]) in cats)


# --- Monthly step ------------------------------------------------------------------------------
## Records external shocks on open goals (verifiable: world risk aversion,
## oil price spike, a recession in the country's main markets is not modelled
## separately) and applies credibility changes to goals closed this month.
static func step_month(w: WorldState, c: CountryState, goal_events: Array) -> Array:
	var s := st(c)
	term(c, w.day_index)
	var shock := clampf(float(w.world.get("risk_aversion", 0.0)) * 2.0 + maxf(0.0, float(w.world.get("oil_price_index", 1.0)) - 1.3), 0.0, 1.0)
	for gl in GoalEngine.goals(c, "", GoalEngine.OPEN):
		gl["shock"] = float(gl.get("shock", 0.0)) + shock
	var out: Array = []
	for ev in goal_events:
		var gl := GoalEngine.goal(c, str(ev.get("id", "")))
		if gl.is_empty() or str(gl["status"]) in GoalEngine.OPEN or gl.has("cred_done"):
			continue
		var d := credibility_change(c, gl)
		gl["cred_done"] = d
		s["credibility"] = clampf(float(s["credibility"]) + d, 0.0, 1.0)
		if bool(gl["promise"]):
			out.append({"kind": "promise_" + str(gl["status"]), "id": str(gl["id"]), "area": str(gl["owner"])})
	return out


## Credibility change of a closed goal: promises count fully, other plan goals
## at a third, ministerial goals not at all. A failure caused by an external
## shock or despite the authorised effort weighs less.
static func credibility_change(c: CountryState, gl: Dictionary) -> float:
	var w := 1.0 if bool(gl["promise"]) else (0.33 if str(gl.get("origin", "")) == "plan" else 0.0)
	if w <= 0.0:
		return 0.0
	w *= clampf(float(gl["weight"]) / 1.5, 0.3, 1.7)
	match str(gl["status"]):
		"achieved":
			return CRED_ACHIEVED * w
		"partial":
			return CRED_PARTIAL * w
		"failed":
			return CRED_FAILED * w * (1.0 - excuse(c, gl))
	return 0.0


## 0..0.6: share of the penalty forgiven for verifiable shocks and effort.
static func excuse(c: CountryState, gl: Dictionary) -> float:
	var months := maxf(float(int(gl["deadline_month"]) - int(gl["start_month"])), 1.0)
	var shock := clampf(float(gl.get("shock", 0.0)) / months, 0.0, 1.0) * 0.4
	var effort := 0.0
	var owner := str(gl["owner"])
	if float(gl["budget"]) > 0.0 and owner != "president":
		var key := CabinetEngine.spend_key(owner)
		var ref := float(c.base_spending.get(key, 0.0))
		if ref > 0.0 and float(c.spending.get(key, 0.0)) >= ref + float(gl["budget"]) * 0.9:
			effort = 0.2
	return clampf(shock + effort, 0.0, 0.6)


## Bounded approval term (10.8): credibility around its neutral 0.6, plus the
## progress of open promises against the time elapsed. 0 without an agenda.
static func approval_factor(c: CountryState) -> float:
	var s := GoalEngine.state(c, false)
	if s.is_empty():
		return 0.0
	var f := 0.04 * (float(s.get("credibility", 0.6)) - 0.6)
	var month := 0
	var num := 0.0
	var den := 0.0
	for gl in GoalEngine.goals(c, "", GoalEngine.OPEN):
		if not bool(gl["promise"]):
			continue
		var h: Array = gl["history"]
		month = int(h[-1][0]) if not h.is_empty() else int(gl["start_month"])
		if GoalEngine.elapsed(gl, month) < 0.25:
			continue
		num += float(gl["weight"]) * (GoalEngine.performance(gl, month) - 0.5)
		den += float(gl["weight"])
	if den > 0.0:
		f += 0.02 * num / den
	return clampf(f, -APPROVAL_MAX, APPROVAL_MAX)


# --- Terms (10.11 "Avaliação do mandato"; feeds WORLD LEGACY) -------------------------------------
## Closes the current term: open goals of the plan are graded with their
## current progress, the evaluation is recorded and a new term begins
## (re-election starts a new record). Returns the term record.
static func close_term(w: WorldState, c: CountryState, reason: String) -> Dictionary:
	var s := st(c)
	var t := term(c, w.day_index)
	var month := GoalEngine.month_index(w.day_index)
	var plan := current_plan(c)
	for gl in plan_goals(c):
		if str(gl["status"]) in GoalEngine.OPEN:
			var h: Array = gl["history"]
			var v := float(h[-1][1]) if not h.is_empty() else float(gl["initial"])
			gl["final"] = GoalEngine.final_score(gl, v)
			gl["status"] = GoalEngine.final_status(float(gl["final"]))
			gl["closed_month"] = month
			gl["closed_by_term"] = true
	if not plan.is_empty():
		plan["status"] = "closed"
	var mine := term_goals(c, w.day_index)
	var ps := GoalEngine.score_of(mine, month)
	var counts := {}
	for gl in mine:
		counts[str(gl["status"])] = int(counts.get(str(gl["status"]), 0)) + 1
		if not str(gl["status"]) in GoalEngine.OPEN:
			gl["term_index"] = int(t["index"])  # graded in this term; not counted again
	var prom := {"kept": 0, "partial": 0, "broken": 0, "open": 0}
	for gl in mine.filter(func(x: Dictionary) -> bool: return bool(x["promise"])):
		match str(gl["status"]):
			"achieved":
				prom["kept"] += 1
			"partial":
				prom["partial"] += 1
			"failed":
				prom["broken"] += 1
			_:
				prom["open"] += 1
	var rec := {"index": int(t["index"]), "start_day": int(t["start_day"]), "end_day": w.day_index, "reason": reason,
		"plan": str(t["plan"]), "skipped": bool(t["skipped"]), "score": float(ps["score"]), "categories": ps["categories"],
		"goals": counts, "promises": prom, "credibility": float(s["credibility"])}
	s["terms"].append(rec)
	if s["terms"].size() > TERMS_MAX:
		s["terms"].pop_front()
	s["term"] = {"index": int(t["index"]) + 1, "start_day": w.day_index, "plan": "", "skipped": false}
	return rec


## Evaluation of the term so far (same measure as the record).
## Goals that belong to the current term: open ones and those closed since it began.
static func term_goals(c: CountryState, day: int) -> Array:
	var t: Dictionary = GoalEngine.state(c, false).get("term", {})
	var m0 := GoalEngine.month_index(int(t.get("start_day", 0))) if int(t.get("start_day", -1)) >= 0 else -1
	return GoalEngine.goals(c).filter(func(gl: Dictionary) -> bool:
		if gl.has("term_index") and int(gl["term_index"]) != int(t.get("index", 1)):
			return false
		return str(gl["status"]) in GoalEngine.OPEN or int(gl.get("closed_month", gl["deadline_month"])) >= m0)


static func term_evaluation(c: CountryState, day: int) -> Dictionary:
	var ps := GoalEngine.score_of(term_goals(c, day), GoalEngine.month_index(day))
	var plan := plan_goals(c)
	var done := plan.filter(func(gl: Dictionary) -> bool: return str(gl["status"]) == "achieved").size()
	var risk := plan.filter(func(gl: Dictionary) -> bool: return str(gl["status"]) in ["at_risk", "late"]).size()
	return {"score": float(ps["score"]), "categories": ps["categories"], "plan_n": plan.size(), "achieved": done,
		"at_risk": risk, "credibility": float(st(c)["credibility"]), "approval_factor": approval_factor(c)}


static func score_text(score: float) -> String:
	return "—" if score < 0.0 else "%d/100" % roundi(score)
