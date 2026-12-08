class_name CabinetEngine
extends RefCounted
## WORLD CABINET (section 9): fictional procedural ministers as active members
## of the government. Builds on MinistryEngine (names, competence, loyalty,
## scandal risk, appointment) and adds:
##   9.2  the extended profile (derived deterministically, no RNG draws)
##   9.3  competences of each ministry
##   9.8  ministerial efficiency from normalised factors (bounded)
##   9.9  crises with verifiable causes (no frequent random resignations)
##   9.10 periodic evaluation by results per unit of resource
## Proposals and meetings live in MinisterProposalEngine and
## MinisterMeetingEngine; goals in GoalEngine. Ministers never change taxes,
## laws, debt, programmes, companies, monetary policy, treaties or
## megaprojects by themselves (9.7): FORBIDDEN lists those decisions, which
## only the player, through the existing institutions, can take.
##
## State: c.sectors["ministers"][area] (profile) and c.sectors["cabinet"].

## 9.7: decisions that ministers can never take by themselves.
const FORBIDDEN := ["tax", "law", "conflict", "extraordinary_debt", "social_program", "privatization", "monetary",
	"strategic_treaty", "megaproject"]
## 9.7: what a minister may do alone, inside the authorised budget.
const ALLOWED := ["execute_budget", "administrative_priorities", "monitor_goals", "prepare_proposals"]

## 9.3: what each ministry answers for (keys for the interface) and the main
## indicators that measure it (IndicatorCatalog ids).
const COMPETENCES := {
	"economy": {"skills": ["fiscal_policy", "revenue", "debt", "budget", "growth"], "kpi": ["primary", "debt", "growth"], "spend": "administration"},
	"health": {"skills": ["hospital_coverage", "queues", "medicines", "care", "prevention"], "kpi": ["health_coverage", "health_queue"], "spend": "health"},
	"education": {"skills": ["schooling", "dropout", "training", "school_infrastructure"], "kpi": ["education_quality", "dropout"], "spend": "education"},
	"infrastructure": {"skills": ["works", "logistics", "maintenance", "execution"], "kpi": ["transport", "sanitation"], "spend": "infrastructure"},
	"industry": {"skills": ["production", "private_investment", "competitiveness", "supply_chains"], "kpi": ["industry_output", "private_investment"], "spend": "subsidies"},
	"foreign": {"skills": ["trade", "treaties", "relations"], "kpi": ["market_access", "exports"], "spend": "administration"},
	"energy": {"skills": ["generation", "grid", "energy_security"], "kpi": ["energy_capacity", "energy_dependency"], "spend": "infrastructure"},
	"social": {"skills": ["poverty", "transfers", "housing"], "kpi": ["poverty", "housing"], "spend": "social"},
	"science": {"skills": ["research", "innovation", "universities"], "kpi": ["research", "tech_level"], "spend": "science"},
	"environment": {"skills": ["emissions", "forests", "water"], "kpi": ["emissions"], "spend": "environment"},
	"justice": {"skills": ["crime", "courts", "police"], "kpi": ["crime"], "spend": "security"},
	"defense": {"skills": ["readiness", "equipment", "borders"], "kpi": ["military_power"], "spend": "defense"},
}
const PRIORITY_POOL := ["growth", "fiscal_stability", "low_inflation", "energy_security", "industrial_development", "poverty_reduction", "national_security"]
const EVAL_WEIGHTS := {"goals": 0.25, "results": 0.2, "quality": 0.2, "efficiency": 0.15, "response": 0.1, "constraints": 0.1}
const EVAL_MAX := 12
const RESIGN_COOLDOWN_DAYS := 180
const LOW_SATISFACTION := 0.25
const LOW_SATISFACTION_MONTHS := 3


static func cabinet(c: CountryState, create: bool = true) -> Dictionary:
	if not c.sectors.has("cabinet"):
		if not create:
			return {}
		c.sectors["cabinet"] = {"proposals": {}, "order": [], "next": 1, "meetings": [], "appointments": [], "evaluations": {},
			"cooldowns": {}, "events": [], "last_resign_day": -99999, "low_sat": {}, "detected": {}}
	return c.sectors["cabinet"]


static func ministers(c: CountryState) -> Dictionary:
	return c.sectors.get("ministers", {})


static func minister(c: CountryState, area: String) -> Dictionary:
	var m: Dictionary = ministers(c).get(area, {})
	if not m.is_empty():
		ensure_profile(c, area, m)
	return m


static func spend_key(area: String) -> String:
	return str(COMPETENCES.get(area, {}).get("spend", "administration"))


# --- Profile (9.2) ---------------------------------------------------------------------
## Fills the attributes added by WORLD CABINET. Values are derived from the
## minister's name and area, so old saves and new candidates get the same
## profile without drawing from any RNG stream.
static func ensure_profile(c: CountryState, area: String, m: Dictionary) -> void:
	if m.has("experience"):
		return
	var r := SimRng.new(absi(("%s|%s" % [str(m.get("name", "")), area]).hash()) + 7)
	var comp := float(m.get("competence", 0.5))
	m["experience"] = clampf(0.3 + 0.5 * r.randf() + 0.1 * comp, 0.0, 1.0)
	m["integrity"] = clampf(1.0 - float(m.get("scandal_risk", 0.15)) * 1.8 - 0.1 + 0.2 * r.randf(), 0.05, 1.0)
	m["negotiation"] = clampf(0.3 + 0.6 * r.randf(), 0.0, 1.0)
	m["planning"] = clampf(0.25 + 0.45 * r.randf() + 0.25 * comp, 0.0, 1.0)
	m["execution"] = clampf(0.25 + 0.45 * r.randf() + 0.25 * comp, 0.0, 1.0)
	m["risk_tolerance"] = clampf(0.2 + 0.6 * r.randf(), 0.0, 1.0)
	m["support"] = clampf(0.35 + 0.4 * r.randf(), 0.0, 1.0)
	m["trust"] = 0.6
	m["satisfaction"] = 0.65
	var pool := PRIORITY_POOL.duplicate()
	var pri: Array = []
	for i in 2:
		pri.append(pool.pop_at(mini(int(r.randf() * pool.size()), pool.size() - 1)))
	m["priorities"] = pri
	m["history"] = []
	if not m.has("budget_ref"):
		m["budget_ref"] = float(c.base_spending.get(spend_key(area), c.spending.get(spend_key(area), 0.0)))
	if not m.has("interim"):
		m["interim"] = false


## "Alignment with the government" is the existing loyalty attribute.
static func alignment(m: Dictionary) -> float:
	return float(m.get("loyalty", 0.6))


# --- Efficiency (9.8) ------------------------------------------------------------------------
## Each factor is normalised around 1 and bounded; the product is capped at 1,
## so competence can never become an unlimited bonus. MinistryEngine maps the
## result to the 0.7–1.3 multiplier the sector engines already use.
static func efficiency_parts(c: CountryState, area: String) -> Dictionary:
	var m: Dictionary = ministers(c).get(area, {})
	if m.is_empty():
		return {}
	ensure_profile(c, area, m)
	var comp := clampf(float(m.get("competence", 0.5)), 0.0, 1.0)
	var months := float(m.get("months", 0))
	var f_exp := clampf(0.9 + 0.1 * minf(months / 18.0, 1.0) + 0.1 * (float(m["experience"]) - 0.5), 0.85, 1.1)
	var ref := float(m.get("budget_ref", 0.0))
	var ratio := float(c.spending.get(spend_key(area), ref)) / ref if ref > 1e-9 else 1.0
	var f_res := clampf(0.85 + 0.15 * ratio, 0.85, 1.05)
	var f_stab := clampf(1.0 + 0.15 * (c.stability - 0.6) + 0.06 * (float(m["satisfaction"]) - 0.6), 0.88, 1.06)
	var f_coord := clampf(1.0 + 0.08 * (alignment(m) - 0.6) + 0.05 * (float(m["trust"]) - 0.6) - 0.02 * float(_crises_now(c)), 0.88, 1.06)
	var norm := clampf(comp * f_exp * f_res * f_stab * f_coord, 0.0, 1.0)
	return {"competence": comp, "experience": f_exp, "resources": f_res, "stability": f_stab, "coordination": f_coord,
		"norm": norm, "value": 0.7 + 0.6 * norm, "budget_ratio": ratio}


static func efficiency_value(c: CountryState, area: String) -> float:
	var e := efficiency_parts(c, area)
	return 1.0 if e.is_empty() else float(e["value"])


static func _crises_now(c: CountryState) -> int:
	return int(c.sectors.get("cabinet", {}).get("crises_now", 0))


## 9.8 "Desperdícios": share of the ministry's budget that does not turn into
## results, shown as an indicator. The loss itself already happens through the
## efficiency multiplier in the sector engines, so it is not charged again.
static func waste_usd(c: CountryState, area: String) -> float:
	var e := efficiency_parts(c, area)
	if e.is_empty():
		return 0.0
	return float(c.spending.get(spend_key(area), 0.0)) * c.gdp_usd_bn() * (1.0 - float(e["norm"])) * 0.08


# --- Appointments ---------------------------------------------------------------------------
static func record_appointment(c: CountryState, area: String, person: Dictionary, previous: String, day: int, reason: String) -> void:
	var cab := cabinet(c)
	cab["appointments"].append({"day": day, "area": area, "name": str(person.get("name", "")), "previous": previous, "reason": reason,
		"competence": float(person.get("competence", 0.0))})
	if cab["appointments"].size() > 120:
		cab["appointments"].pop_front()


## Appointment by the government (player or WORLD AI through ActionService).
static func appoint(c: CountryState, area: String, person: Dictionary, day: int, reason: String = "player") -> void:
	var old: Dictionary = ministers(c).get(area, {})
	MinistryEngine.appoint(c, area, person)
	var m: Dictionary = ministers(c)[area]
	m.erase("experience")  # rebuild the extended profile for the new person
	ensure_profile(c, area, m)
	m["budget_ref"] = float(c.spending.get(spend_key(area), 0.0))
	m["interim"] = reason == "interim"
	if m["interim"]:
		m["competence"] = float(m["competence"]) * 0.85
	cabinet(c)["low_sat"].erase(area)
	record_appointment(c, area, m, str(old.get("name", "")), day, reason)


static func candidates(c: CountryState, area: String, day: int) -> Array:
	var out: Array = MinistryEngine.candidates(c, int(day / 30) * 31 + MinistryEngine.MINISTRIES.find(area))
	for cand in out:
		ensure_profile(c, area, cand)
	return out


# --- Monthly step (9.9) -------------------------------------------------------------------
## Satisfaction, support and trust move towards targets that come from the
## simulation; crises need a cause that can be checked in the state.
## Returns events [{kind, area, cause, args}].
static func step_country(c: CountryState, g: Dictionary, day: int, is_player: bool) -> Array:
	var cab := cabinet(c)
	var mins := ministers(c)
	if mins.is_empty():
		return []
	var out: Array = []
	var month := GoalEngine.month_index(day)
	var crises := 0
	for area in MinistryEngine.MINISTRIES:
		if not mins.has(area):
			continue
		var m: Dictionary = mins[area]
		ensure_profile(c, area, m)
		var e := efficiency_parts(c, area)
		var ratio := float(e["budget_ratio"])
		var at_risk := 0
		for gl in GoalEngine.goals(c, area, ["at_risk", "late"]):
			at_risk += 1
		var rejected := float(cab["cooldowns"].get("rejected:" + area, 0.0))
		var target := 0.62 + 0.3 * clampf(ratio - 1.0, -0.5, 0.3) + 0.15 * (float(m["trust"]) - 0.6) \
			- 0.06 * float(at_risk) - 0.12 * rejected + 0.1 * (c.approval - 0.45)
		m["satisfaction"] = clampf(float(m["satisfaction"]) + (clampf(target, 0.0, 1.0) - float(m["satisfaction"])) * 0.2, 0.0, 1.0)
		var sup_target := clampf(0.35 + 0.5 * c.approval + 0.2 * (float(m.get("popularity", 0.5)) - 0.5) + 0.1 * (float(m["integrity"]) - 0.5), 0.0, 1.0)
		var sup_before := float(m["support"])
		m["support"] = clampf(sup_before + (sup_target - sup_before) * 0.15, 0.0, 1.0)
		m["trust"] = clampf(float(m["trust"]) + (0.6 - float(m["trust"])) * 0.03, 0.0, 1.0)
		cab["cooldowns"]["rejected:" + area] = rejected * 0.8
		if sup_before >= 0.3 and float(m["support"]) < 0.3:
			out.append({"kind": "support_lost", "area": area, "cause": "low_support", "args": {"value": float(m["support"])}})
		# Sustained dissatisfaction (verifiable: budget cuts, rejections, goals at risk).
		if float(m["satisfaction"]) < LOW_SATISFACTION:
			cab["low_sat"][area] = int(cab["low_sat"].get(area, 0)) + 1
			crises += 1
		else:
			cab["low_sat"].erase(area)
		var cause := _resign_cause(c, area, m, ratio, at_risk, rejected)
		if cause != "" and day - int(cab["last_resign_day"]) >= RESIGN_COOLDOWN_DAYS:
			cab["last_resign_day"] = day
			out.append({"kind": "resigned", "area": area, "cause": cause, "args": {"name": str(m["name"])}})
			var interim := MinistryEngine.candidate(c, SimRng.new(absi(("%s|interim|%d" % [area, day]).hash()) + 3))
			appoint(c, area, interim, day, "interim")
			continue
		# Requests with a cause: more resources, revision of goals.
		if is_player:
			if at_risk > 0 and ratio < 0.95 and _cool(cab, "res:" + area, day, 180):
				out.append({"kind": "request_resources", "area": area, "cause": "budget_below_reference", "args": {"value": ratio}})
			for gl in GoalEngine.goals(c, area, ["late"]):
				if GoalEngine.elapsed(gl, month) >= 0.5 and not bool(gl["revision_requested"]) and _cool(cab, "rev:" + str(gl["id"]), day, 365):
					gl["revision_requested"] = true
					out.append({"kind": "request_revision", "area": area, "cause": "goal_late", "args": {"goal": str(gl["id"])}})
	cab["crises_now"] = crises
	if month % 3 == 0 and int(cab.get("last_eval_month", -1)) != month:
		cab["last_eval_month"] = month
		for area in MinistryEngine.MINISTRIES:
			if mins.has(area):
				evaluate(c, area, day, g)
		if is_player:
			out.append({"kind": "evaluation", "area": "", "cause": "quarter", "args": {}})
	return out


static func _cool(cab: Dictionary, key: String, day: int, days: int) -> bool:
	if day - int(cab["cooldowns"].get(key, -99999)) < days:
		return false
	cab["cooldowns"][key] = day
	return true


## A resignation needs a cause visible in the state. Returns "" when none.
static func _resign_cause(c: CountryState, area: String, m: Dictionary, ratio: float, at_risk: int, rejected: float) -> String:
	var cab := cabinet(c)
	if bool(m.get("interim", false)) or int(m.get("months", 0)) < 4:
		return ""
	if int(cab["low_sat"].get(area, 0)) >= LOW_SATISFACTION_MONTHS:
		if ratio < 0.85:
			return "budget_cuts"
		if rejected > 0.5:
			return "proposals_rejected"
		if at_risk > 0:
			return "goals_failing"
		return "low_satisfaction"
	if float(m.get("popularity", 0.5)) < 0.15 and float(m["integrity"]) < 0.35:
		return "scandal"
	return ""


# --- Evaluation (9.10) --------------------------------------------------------------------
## Score 0..100 from goals, results per unit of resource (spending more for
## the same result lowers the score), quality of services, efficiency,
## response to problems and respect for limits.
static func evaluate(c: CountryState, area: String, day: int, g: Dictionary = {}) -> Dictionary:
	var m := minister(c, area)
	if m.is_empty():
		return {}
	var month := GoalEngine.month_index(day)
	var kpis: Array = COMPETENCES.get(area, {}).get("kpi", [])
	var snap: Dictionary = m.get("kpi_ref", {})
	var quarter: Dictionary = m.get("kpi_q", {})
	var res_sum := 0.0
	var qual_sum := 0.0
	var n := 0
	var now := {}
	for k in kpis:
		var v := IndicatorCatalog.value(c, g, k) if not g.is_empty() or not k in ["market_access", "energy_dependency"] else NAN
		if is_nan(v):
			continue
		now[k] = v
		if not snap.has(k):
			snap[k] = v
		var q0 := float(quarter.get(k, v))
		res_sum += IndicatorCatalog.normalized_change(k, q0, v, 0.25)
		qual_sum += IndicatorCatalog.normalized_change(k, float(snap[k]), v, maxf(float(m.get("months", 0)) / 12.0, 0.5))
		n += 1
	m["kpi_ref"] = snap
	m["kpi_q"] = now
	var e := efficiency_parts(c, area)
	var ratio := maxf(float(e.get("budget_ratio", 1.0)), 0.6)
	var results := 0.5 + 0.5 * (res_sum / maxf(float(n), 1.0))
	results = clampf(results / sqrt(ratio), 0.0, 1.0)
	var quality := clampf(0.5 + 0.5 * (qual_sum / maxf(float(n), 1.0)), 0.0, 1.0)
	var goals_list := GoalEngine.goals(c, area)
	var gsum := 0.0
	for gl in goals_list:
		gsum += GoalEngine.performance(gl, month)
	var goals_s := gsum / float(goals_list.size()) if not goals_list.is_empty() else 0.5
	var planning := float(m.get("planning", 0.5))
	var response := clampf(0.4 + 0.6 * planning - 0.1 * float(cabinet(c)["low_sat"].get(area, 0)), 0.0, 1.0)
	var constraints := clampf(1.0 - (0.5 if float(m.get("popularity", 0.5)) < 0.2 else 0.0) - 0.3 * maxf(0.0, ratio - 1.15), 0.0, 1.0)
	var parts := {"goals": goals_s, "results": results, "quality": quality, "efficiency": float(e.get("norm", 0.5)),
		"response": response, "constraints": constraints}
	var score := 0.0
	for k in EVAL_WEIGHTS:
		score += float(EVAL_WEIGHTS[k]) * float(parts[k])
	var ev := {"day": day, "score": score * 100.0, "parts": parts}
	var cab := cabinet(c)
	if not cab["evaluations"].has(area):
		cab["evaluations"][area] = []
	cab["evaluations"][area].append(ev)
	if cab["evaluations"][area].size() > EVAL_MAX:
		cab["evaluations"][area].pop_front()
	m["history"].append(snappedf(score * 100.0, 0.1))
	if m["history"].size() > EVAL_MAX:
		m["history"].pop_front()
	# Trust follows results, not spending.
	m["trust"] = clampf(float(m["trust"]) + 0.08 * (score - 0.5), 0.0, 1.0)
	return ev


static func performance(c: CountryState, area: String) -> float:
	var evs: Array = cabinet(c, false).get("evaluations", {}).get(area, [])
	return float(evs[-1]["score"]) if not evs.is_empty() else -1.0


## Called when the player turns down a minister's proposal or cuts the budget.
static func disagree(c: CountryState, area: String, cause: String, day: int) -> Dictionary:
	var m := minister(c, area)
	if m.is_empty():
		return {}
	var cab := cabinet(c)
	m["satisfaction"] = clampf(float(m["satisfaction"]) - 0.08, 0.0, 1.0)
	m["trust"] = clampf(float(m["trust"]) - 0.02, 0.0, 1.0)
	cab["cooldowns"]["rejected:" + area] = float(cab["cooldowns"].get("rejected:" + area, 0.0)) + 0.5
	var ev := {"kind": "disagreed", "area": area, "cause": cause, "args": {}, "day": day}
	log_event(c, ev)
	return ev


static func log_event(c: CountryState, ev: Dictionary) -> void:
	var cab := cabinet(c)
	cab["events"].append(ev)
	if cab["events"].size() > 60:
		cab["events"].pop_front()


## Average efficiency and counts for the hub.
static func summary(c: CountryState) -> Dictionary:
	var mins := ministers(c)
	var eff := 0.0
	var perf := 0.0
	var np := 0
	for area in mins:
		eff += float(efficiency_parts(c, area).get("norm", 0.5))
		var pf := performance(c, area)
		if pf >= 0.0:
			perf += pf
			np += 1
	return {"efficiency": eff / maxf(float(mins.size()), 1.0), "performance": perf / float(np) if np > 0 else -1.0,
		"crises": int(cabinet(c, false).get("crises_now", 0))}


# --- World step (monthly, after companies and markets) ---------------------------------------
## Every cabinet moves; only the player's ministers present proposals (other
## governments decide through the WORLD AI). Goals of any country with a plan
## are updated here too (10.5). Returns news items.
static func step_world(w: WorldState) -> Array:
	var out: Array = []
	var day := w.day_index
	for cid in w.country_order:
		var c := w.country(cid)
		if c == null or c.sectors.is_empty() or not c.sectors.has("ministers"):
			continue
		var is_player := cid == w.player_id
		var evs := step_country(c, w.globals, day, is_player)
		if is_player:
			evs.append_array(MinisterProposalEngine.step_month(c, w.globals, day))
		var gevs := GoalEngine.step_month(c, w.globals, day)
		for gev in gevs:
			gev["area"] = str(GoalEngine.goal(c, str(gev["id"])).get("owner", ""))
			evs.append(gev)
		if c.sectors.has("agenda"):
			evs.append_array(AgendaEngine.step_month(w, c, gevs))
			# Governments without elections review their plan every 4 years.
			if not c.has_elections() and is_player:
				var t := AgendaEngine.term(c, day)
				if GoalEngine.month_index(day) - GoalEngine.month_index(int(t["start_day"])) >= AgendaEngine.term_months(c):
					var rec := TermService.end_term(w, c, "cycle")
					evs.append({"kind": "term_closed", "area": "", "cause": "cycle", "args": {"score": AgendaEngine.score_text(float(rec["legacy"]["score"]))}})
		if not is_player:
			_ai_fill_interims(w, c)
		for ev in evs:
			if not ev.has("day"):
				ev["day"] = day
			if is_player:
				log_event(c, ev)
				var n := news_for(c, ev)
				if not n.is_empty():
					out.append(n)
	return out


## Other governments replace an interim minister after a month through the same
## action the player uses (WORLD AI rule: the most competent candidate).
static func _ai_fill_interims(w: WorldState, c: CountryState) -> void:
	for area in ministers(c):
		var m: Dictionary = ministers(c)[area]
		if bool(m.get("interim", false)) and int(m.get("months", 0)) >= 1:
			var best: Dictionary = {}
			for cand in candidates(c, area, w.day_index):
				if best.is_empty() or float(cand["competence"]) > float(best["competence"]):
					best = cand
			ActionService.perform(w, c.id, "minister.appoint", {"area": area, "person": best}, null)


static func news_for(c: CountryState, ev: Dictionary) -> Dictionary:
	var kind := str(ev["kind"])
	var sev := "info"
	match kind:
		"resigned", "support_lost", "goal_failed", "goal_at_risk":
			sev = "bad" if kind in ["resigned", "goal_failed"] else "warn"
		"goal_achieved", "promise_achieved":
			sev = "good"
		"promise_failed":
			sev = "bad"
		"promise_partial", "term_closed":
			sev = "info"
		"goal_partial", "request_resources", "request_revision", "proposal_created", "proposal_revised", "evaluation":
			sev = "info"
		_:
			return {}
	var args := {"area": str(ev.get("area", "")), "cause": str(ev.get("cause", ""))}
	for k in ev.get("args", {}):
		args[k] = ev["args"][k]
	if ev.has("id"):
		args["id"] = str(ev["id"])
	var typ := "agenda" if kind.begins_with("goal_") or kind.begins_with("promise_") or kind == "term_closed" else "cabinet"
	return SimulationRunner.note(typ, "news.cab_" + kind, c.id, sev, args)
