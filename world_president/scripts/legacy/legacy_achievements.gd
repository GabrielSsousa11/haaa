class_name LegacyAchievements
extends RefCounted
## Presidential achievements (11.8). Each one has objective criteria checked
## every month, a minimum period the condition must hold without interruption
## (sustainability: a streak resets when it fails), prerequisites relative to
## the start of the term (a result must be earned, not inherited) and the
## date it was obtained. Temporary artificial results do not count because
## the streak must last.
##
## RULES: id -> {months, min_term_months, text keys}; check(...) below.

const RULES := {
	"energy_independence": {"months": 12, "min_term": 12},
	"rapid_industrialization": {"months": 12, "min_term": 24},
	"economic_stability": {"months": 24, "min_term": 24},
	"sustainable_debt_reduction": {"months": 12, "min_term": 24},
	"poverty_reduction": {"months": 12, "min_term": 18},
	"infrastructure_expansion": {"months": 6, "min_term": 12},
	"private_investment_growth": {"months": 12, "min_term": 18},
	"technology_leadership": {"months": 12, "min_term": 12},
	"plan_fulfilment": {"months": 1, "min_term": 12},
	"economic_recovery": {"months": 12, "min_term": 12},
	"efficient_management": {"months": 12, "min_term": 12},
	"sustainable_development": {"months": 12, "min_term": 24},
}


static func _v(w: WorldState, c: CountryState, k: String, fallback: float = NAN) -> float:
	var v := IndicatorCatalog.value(c, w.globals, k)
	return fallback if is_nan(v) else v


## Prerequisite (relative to the start of the term) and the monthly condition.
static func check(w: WorldState, c: CountryState, id: String, cur: Dictionary) -> bool:
	var s0: Dictionary = cur["snap"]
	match id:
		"energy_independence":
			return float(s0.get("energy_dependency", 0.0)) > 0.15 and _v(w, c, "energy_dependency", 1.0) <= 0.05
		"rapid_industrialization":
			var i0 := float(s0.get("industry_output", 0.0))
			return i0 > 0.0 and _v(w, c, "industry_output", 0.0) >= i0 * 1.2
		"economic_stability":
			return absf(c.inflation - c.inflation_target) <= 0.015 and c.growth_yoy > 0.0 \
				and c.unemployment <= float(s0.get("unemployment", c.unemployment)) + 0.01
		"sustainable_debt_reduction":
			var d0 := float(s0.get("debt", 0.0))
			return d0 > 0.3 and c.debt_ratio() <= d0 - 0.08 and LegacyEngine.average(cur, "primary", -1.0) >= 0.0
		"poverty_reduction":
			var p0 := float(s0.get("poverty", 0.0))
			return p0 > 0.02 and _v(w, c, "poverty", 1.0) <= p0 * 0.75
		"infrastructure_expansion":
			var t0 := float(s0.get("transport", 0.0))
			return LegacyEngine.projects_completed(c, cur).size() >= 2 and _v(w, c, "transport", 0.0) >= t0 * 1.05
		"private_investment_growth":
			return _v(w, c, "private_investment", 0.0) >= float(s0.get("private_investment", 1.0)) + 0.02
		"technology_leadership":
			return _tech_rank(w, c) <= maxi(roundi(w.country_order.size() * 0.1), 3) \
				and _v(w, c, "tech_level", 0.0) > float(s0.get("tech_level", 0.0))
		"plan_fulfilment":
			var plan := AgendaEngine.plan_goals(c) if c.sectors.has("agenda") else []
			if plan.size() < 4:
				return false
			var done := plan.filter(func(gl: Dictionary) -> bool: return str(gl["status"]) == "achieved").size()
			return float(done) / float(plan.size()) >= 0.75
		"economic_recovery":
			# Prerequisite recorded when a recession happens during the term.
			if c.growth_yoy < -0.01:
				cur["recession_seen"] = true
				cur["pre_peak"] = maxf(float(cur.get("pre_peak", 0.0)), float(s0.get("real_gdp", c.real_gdp)))
			return bool(cur.get("recession_seen", false)) and c.growth_yoy >= 0.02 and c.real_gdp >= float(cur.get("pre_peak", INF))
		"efficient_management":
			var perf: Array = cur.get("cab_perf", [])
			if perf.size() < 3:
				return false
			var avg := 0.0
			for x in perf.slice(maxi(perf.size() - 3, 0)):
				avg += float(x) / 3.0
			return avg >= 65.0 and c.expenditure_ratio() <= float(cur.get("spend0", 1.0)) + 0.02
		"sustainable_development":
			var e0 := float(s0.get("emissions", 0.0))
			return e0 > 0.0 and _v(w, c, "emissions", INF) <= e0 * 0.9 and LegacyEngine.average(cur, "growth", 0.0) >= 0.015
	return false


static func _tech_rank(w: WorldState, c: CountryState) -> int:
	var mine := _v(w, c, "tech_level", 0.0)
	var better := 0
	for cid in w.country_order:
		if cid == c.id:
			continue
		if _v(w, w.country(cid), "tech_level", 0.0) > mine:
			better += 1
	return better + 1


## Monthly: updates streaks and unlocks achievements (once per match per id).
static func step(w: WorldState, c: CountryState, s: Dictionary) -> Array:
	var cur: Dictionary = s["current"]
	var out: Array = []
	for id in RULES:
		if s["achievements"].has(id):
			continue
		var ok := check(w, c, id, cur)
		s["streaks"][id] = int(s["streaks"].get(id, 0)) + 1 if ok else 0
		if int(s["streaks"][id]) >= int(RULES[id]["months"]) and int(cur["months"]) >= int(RULES[id]["min_term"]):
			s["achievements"][id] = {"day": w.day_index, "term": s["terms"].size() + 1}
			out.append({"kind": "achievement", "id": id})
	return out
