extends TestCase
## Procedural events v2 (section 30): data integrity, causal probabilities,
## whitelisted effects and responses.


func _engine() -> ProceduralEvents:
	var e := ProceduralEvents.new()
	check(e.load_data(), "events_v2.json loads")
	return e


func test_catalog_covers_all_categories() -> void:
	var e := _engine()
	var cats := {}
	for d in e.defs:
		cats[d["category"]] = true
		check(d.has("id") and float(d.get("p", 0.0)) > 0.0, "%s has id and probability" % d.get("id"))
		var has_none := false
		for r in ProceduralEvents.responses(d):
			has_none = has_none or r["id"] == "none"
		check(has_none, "%s offers 'no action'" % d["id"])
	check(e.defs.size() >= 30, "at least 30 events")
	for c in ProceduralEvents.CATEGORIES:
		check(cats.has(c), "category " + c)


func test_probability_follows_state() -> void:
	var e := _engine()
	var w := new_world()
	var c := w.country("BRA")
	var d: Dictionary = e.by_id["drought"]
	c.sectors["environment"]["water_stress"] = 0.05
	var low := ProceduralEvents.probability(w, c, d)
	c.sectors["environment"]["water_stress"] = 1.0
	var high := ProceduralEvents.probability(w, c, d)
	check(high > low * 2.0, "water stress raises drought probability")
	var bank: Dictionary = e.by_id["banking_crisis"]
	c.risk_premium = 0.01
	check(not ProceduralEvents.conditions_met(w, c, bank.get("cond", {})), "no banking crisis without financial stress")


func test_effects_are_whitelisted_and_clamped() -> void:
	var w := new_world()
	var c := w.country("BRA")
	var debt := c.debt
	ProceduralEvents.apply_effects(c, {"debt": -1e6, "health.epidemic": 5.0, "meta.tech_level": 9.0}, 1.0)
	check(c.debt == debt, "non-whitelisted macro field untouched")
	check(float(c.sectors["health"]["epidemic"]) <= 1.0, "sector field clamped")
	check(float(c.sectors["meta"]["tech_level"]) < 2.0, "non-whitelisted sector field untouched")


func test_response_mitigates_and_costs() -> void:
	var e := _engine()
	var w := new_world()
	var c := w.country("BRA")
	var d: Dictionary = e.by_id["flood"]
	var a := {"uid": 1, "id": "flood", "country": "BRA", "intensity": 1.0, "months_left": 2, "response": "pending", "mitigation": 0.0}
	var debt := c.debt
	var r := ProceduralEvents.respond(w, a, d, "emergency_relief")
	check(r["ok"] and float(r["cost"]) > 0.0, "response has a cost")
	check(c.debt > debt, "cost charged")
	check(float(a["mitigation"]) > 0.0, "mitigation set")
	check(not ProceduralEvents.respond(w, a, d, "nope")["ok"], "unknown response rejected")


func test_advisor_causes_come_from_state() -> void:
	var w := new_world()
	var c := w.country("BRA")
	c.inflation = c.inflation_target + 0.08
	c.energy_shortage = 0.05
	c.output_gap = -0.02
	var ins := AdvisorService.analyse(w, "BRA")
	var infl: Dictionary = {}
	for i in ins:
		if i["key"] == "advisor.inflation_high":
			infl = i
	check(not infl.is_empty(), "high inflation diagnosed")
	var keys: Array = infl.get("causes", []).map(func(x: Dictionary) -> String: return x["key"])
	check("advisor.cause.energy_shortage" in keys, "energy shortage named as cause")
	check(not "advisor.cause.overheating" in keys, "overheating not claimed with a negative output gap")
	check(infl.get("screen", "") in AdvisorService.SCREENS, "links to a screen")


func test_news_enriched_and_searchable() -> void:
	var w := new_world()
	var r := SimulationRunner.new()
	for d in 95:
		r.advance_day(w)
	check(not w.news.is_empty(), "news generated")
	for n in w.news:
		check(str(n.get("category", "")) in NewsService.CATEGORIES, "category for %s" % n.get("key"))
	var econ := NewsService.search(w, "economy")
	for n in econ:
		check(n["category"] == "economy", "filter by category")
	var mine := NewsService.search(w, "", "BRA")
	check(not mine.is_empty(), "player news found")


func test_approval_smoothing_formula() -> void:
	check_near(ElectionEngine.smooth(0.5, 0.3, 0.9), 0.48, 1e-12, "aprovacao_nova = ant*p + atual*(1-p)")


func test_election_with_runoff_and_term_limit() -> void:
	var w := new_world()
	var c := w.country("BRA")
	var k := ElectionEngine.campaign(c)
	check(c.gov_system == "presidential", "Brazil is presidential")
	c.months_to_election = 1
	k["terms_served"] = 0
	k["term_limit"] = 2
	var out := ElectionEngine.step_month(w, c, SimRng.new(3), 1, {})
	check(out in ["election_won", "election_lost", "runoff"], "election held (%s)" % out)
	if out == "runoff":
		var out2 := ElectionEngine.step_month(w, c, SimRng.new(4), 2, {})
		check(out2 in ["election_won", "election_lost"], "runoff decides")
		check(int(k["last_result"]["round"]) == 2, "second round recorded")
	# Term limit reached.
	c.months_to_election = 1
	k["terms_served"] = 1
	k["runoff"] = {}
	check(ElectionEngine.step_month(w, c, SimRng.new(5), 3, {}) == "term_limit", "term limit applies")
	c.months_to_election = 1
	k["terms_served"] = 5
	var lifetime := ElectionEngine.step_month(w, c, SimRng.new(5), 4, {"unlimited_terms": true})
	check(lifetime != "term_limit", "vitalicio removes term limits")


func test_promises_tracked() -> void:
	var w := new_world()
	var c := w.country("BRA")
	check(ElectionEngine.make_promise(c, "lower_inflation", 0)["ok"], "promise made")
	c.inflation += 0.05
	check(ElectionEngine.promise_balance(c) < 0.0, "broken promise counts against")
	check(not ElectionEngine.make_promise(c, "lower_inflation", 0)["ok"], "no duplicate promise")


func test_modes_and_challenge() -> void:
	var w := new_world()
	GameModes.setup(w, "observador")
	check(w.player().ai_controlled, "observer: AI governs the chosen country")
	var w2 := new_world()
	GameModes.setup(w2, "desafios", {}, "hyperinflation")
	check(w2.player().inflation > 1.0, "challenge scenario applied")
	check(GameModes.check_challenge(w2) == "", "challenge active")
	w2.player().inflation = 0.05
	check(GameModes.check_challenge(w2) == "challenge_won", "goal reached")
	var w3 := new_world()
	GameModes.setup(w3, "sandbox", {"instant_construction": true})
	check(GameModes.rules(w3)["instant_construction"] and not GameModes.rules(w3)["game_over_on_defeat"], "sandbox rules")
	check(GameModes.rules(new_world())["game_over_on_defeat"], "realista default")


func test_unlimited_terms_option_in_any_mode() -> void:
	var w := new_world()
	GameModes.setup(w, "realista", {"unlimited_terms": true})
	check(GameModes.has_unlimited_terms(w), "option lifts the term limit in the realistic mode")
	check(bool(GameModes.rules(w)["unlimited_terms"]), "rules expose it")
	check(bool(GameModes.rules(w)["player_elections"]), "elections still happen (unlike lifetime president)")
	check(int(ElectionEngine.campaign(w.player())["term_limit"]) == 0, "the player's term limit is removed")
	var w2 := new_world()
	GameModes.setup(w2, "realista")
	check(not GameModes.has_unlimited_terms(w2), "off by default")
	var w3 := new_world()
	GameModes.setup(w3, "observador", {"unlimited_terms": true})
	check(not GameModes.has_unlimited_terms(w3), "the observer never runs for office")
