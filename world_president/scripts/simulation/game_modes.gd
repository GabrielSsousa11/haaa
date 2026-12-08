class_name GameModes
extends RefCounted
## Game modes (section 33). Stored in WorldState.globals["mode"] and
## globals["options"]; every rule difference is read from here.
##
## - realista: national institutions, budget constraints, elections, fiscal
##   rules, full consequences. Defeat, impeachment or regime collapse ends it.
## - sandbox: configurable resources, optional restrictions (instant
##   construction, no elections, no random events), free experimentation.
##   The match continues after a defeat.
## - vitalicio: unlimited terms as a fictional rule of the scenario; the
##   government continues, economic and social consequences remain.
## - desafios: a realistic match with a measurable goal (CHALLENGES).
## - observador: every country, including the chosen one, is governed by the
##   WORLD AI; the player watches and compares.

const MODES := ["realista", "sandbox", "vitalicio", "desafios", "observador"]
const SANDBOX_OPTIONS := {
	"instant_construction": false, "elections": true, "random_events": true, "budget_limits": true,
	"extra_reserves_usd_bn": 0.0,
}

## Challenges: start condition (applied as a scenario on the chosen country)
## and goal checked monthly. Deadlines in months.
const CHALLENGES := {
	"recession": {"months": 36, "goal": {"growth_yoy": [">=", 0.025], "unemployment_drop": [">=", 0.02]},
		"setup": {"demand_shock": -0.05, "confidence_business": -0.2, "unemployment_add": 0.04}},
	"hyperinflation": {"months": 48, "goal": {"inflation": ["<=", 0.10]},
		"setup": {"inflation": 1.2, "inflation_expected": 1.0, "credibility": 0.1}},
	"debt": {"months": 96, "goal": {"debt_drop": [">=", 0.15]}, "setup": {"debt_ratio_add": 0.3}},
	"industrialize": {"months": 120, "goal": {"industry_index": [">=", 1.5]}, "setup": {}},
	"energy_independence": {"months": 96, "goal": {"energy_imports_share": ["<=", 0.0], "energy_shortage": ["<=", 0.0]}, "setup": {}},
	"poverty": {"months": 96, "goal": {"poverty_drop_rel": [">=", 0.4]}, "setup": {}},
	"economic_power": {"months": 240, "goal": {"gdp_rank": ["<=", 10]}, "setup": {}},
}


static func mode(w: WorldState) -> String:
	var m := str(w.globals.get("mode", "realista"))
	return m if m in MODES else "realista"


static func options(w: WorldState) -> Dictionary:
	if not w.globals.has("options"):
		w.globals["options"] = {}
	return w.globals["options"]


## Unlimited terms: the "Lifetime President" mode, or the option offered at
## the country selection for any other mode (elections still happen, the
## incumbent is simply never barred from running again).
static func has_unlimited_terms(w: WorldState) -> bool:
	var m := mode(w)
	return m == "vitalicio" or (m != "observador" and bool(options(w).get("unlimited_terms", false)))


## Rule switches read by the simulation.
static func rules(w: WorldState) -> Dictionary:
	var m := mode(w)
	var o := options(w)
	return {
		"game_over_on_defeat": m in ["realista", "desafios"],
		"unlimited_terms": has_unlimited_terms(w),
		"player_elections": m != "vitalicio" and not (m == "sandbox" and not bool(o.get("elections", true))),
		"instant_construction": m == "sandbox" and bool(o.get("instant_construction", false)),
		"random_events": not (m == "sandbox" and not bool(o.get("random_events", true))),
		"budget_limits": not (m == "sandbox" and not bool(o.get("budget_limits", true))),
		"observer": m == "observador",
	}


## Applies the mode when a match starts (after build/initialize).
static func setup(w: WorldState, m: String, opts: Dictionary = {}, challenge: String = "") -> void:
	if not m in MODES:
		m = "realista"
	w.globals["mode"] = m
	var o := SANDBOX_OPTIONS.duplicate()
	o.merge(opts, true)
	w.globals["options"] = o
	var p := w.player()
	if p == null:
		return
	if m == "observador":
		p.ai_controlled = true
	if has_unlimited_terms(w):
		ElectionEngine.campaign(p)["term_limit"] = 0
	if m == "sandbox" and float(o.get("extra_reserves_usd_bn", 0.0)) > 0.0:
		p.reserves_usd += clampf(float(o["extra_reserves_usd_bn"]), 0.0, p.gdp_usd_bn())
	if m == "desafios" and CHALLENGES.has(challenge):
		_apply_challenge(w, p, challenge)


static func _apply_challenge(w: WorldState, c: CountryState, id: String) -> void:
	var spec: Dictionary = CHALLENGES[id]
	var s: Dictionary = spec["setup"]
	for k in s:
		match str(k):
			"unemployment_add":
				c.unemployment += float(s[k])
			"debt_ratio_add":
				c.debt += float(s[k]) * c.nominal_gdp()
			"demand_shock", "confidence_business":
				EventManager.apply_country_effects(c, {k: s[k]})
			_:
				c.set(k, float(s[k]))
	w.globals["challenge"] = {"id": id, "start_month": int(w.day_index / 30), "deadline": int(w.day_index / 30) + int(spec["months"]),
		"start": snapshot(w, c), "status": "active"}


## Values used by challenge goals.
static func snapshot(w: WorldState, c: CountryState) -> Dictionary:
	var e: Dictionary = c.sectors.get("energy", {})
	var rank := 1
	for cid in w.country_order:
		if w.country(cid).gdp_usd_bn() > c.gdp_usd_bn():
			rank += 1
	return {
		"growth_yoy": c.growth_yoy, "unemployment": c.unemployment, "inflation": c.inflation, "debt_ratio": c.debt_ratio(),
		"industry_index": float(c.sectors.get("meta", {}).get("industry_index", 1.0)), "poverty": c.poverty,
		"energy_imports_share": float(e.get("imports", 0.0)) / maxf(float(e.get("demand", 1.0)), 1e-9),
		"energy_shortage": c.energy_shortage, "gdp_rank": rank,
	}


## Progress of each goal (current value vs. target) for the UI.
static func goal_values(w: WorldState) -> Dictionary:
	var ch: Dictionary = w.globals.get("challenge", {})
	if ch.is_empty():
		return {}
	var c := w.player()
	var now := snapshot(w, c)
	var start: Dictionary = ch["start"]
	var vals := {}
	for g in CHALLENGES[ch["id"]]["goal"]:
		match str(g):
			"unemployment_drop":
				vals[g] = float(start["unemployment"]) - float(now["unemployment"])
			"debt_drop":
				vals[g] = float(start["debt_ratio"]) - float(now["debt_ratio"])
			"poverty_drop_rel":
				vals[g] = 1.0 - float(now["poverty"]) / maxf(float(start["poverty"]), 1e-6)
			_:
				vals[g] = float(now[g])
	return vals


## Monthly check. Returns "", "challenge_won" or "challenge_failed".
static func check_challenge(w: WorldState) -> String:
	var ch: Dictionary = w.globals.get("challenge", {})
	if ch.is_empty() or str(ch.get("status", "")) != "active":
		return ""
	var vals := goal_values(w)
	var ok := true
	for g in CHALLENGES[ch["id"]]["goal"]:
		var rule: Array = CHALLENGES[ch["id"]]["goal"][g]
		var v := float(vals[g])
		var t := float(rule[1])
		ok = ok and (v >= t if rule[0] == ">=" else v <= t)
	if ok:
		ch["status"] = "won"
		return "challenge_won"
	if int(w.day_index / 30) >= int(ch["deadline"]):
		ch["status"] = "failed"
		return "challenge_failed"
	return ""
