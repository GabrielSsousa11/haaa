extends TestCase
## Sector formulas of sections 15–23: social program cost and eligibility,
## market price formula, industrial production formula, energy shortage,
## infrastructure timing and organization votes.


func test_social_program_cost_example() -> void:
	# "5 milhões de beneficiários recebendo R$ 200 mensais → R$ 12 bilhões/ano".
	var w := new_world()
	var c := w.country("BRA")
	var r := SocietyEngine.make_program(c, {
		"type": "cash_transfer", "beneficiaries": 5_000_000.0, "monthly_value": 200.0,
		"months_per_year": 12, "income_max": "poor", "conditionality": "none",
	})
	check(r["ok"], "program accepted (eligible %s)" % str(r.get("eligible", "?")))
	if not r["ok"]:
		return
	var cost: Dictionary = r["cost"]
	check_near(float(cost["direct"]), 12e9, 1.0, "direct cost = beneficiaries * value * months")
	check(float(cost["admin"]) > 0.0, "administrative cost is added")
	check_near(float(cost["total"]), float(cost["direct"]) + float(cost["admin"]), 1e-3, "total = direct + admin")
	# Cost as share of GDP uses the local-currency exchange rate.
	var expected_ratio := float(cost["total"]) / c.lcu_per_usd / 1e9 / c.nominal_gdp()
	check_near(float(r["cost_ratio"]), expected_ratio, 1e-12, "cost ratio in GDP units")


func test_social_program_eligibility_cap() -> void:
	var w := new_world()
	var c := w.country("BRA")
	var probe := {"type": "cash_transfer", "beneficiaries": 1.0, "monthly_value": 100.0, "income_max": "poor"}
	var elig := SocietyEngine.eligible(c, probe)
	check(elig > 0.0 and elig < c.population, "eligible population within total population")
	var too_many := probe.duplicate()
	too_many["beneficiaries"] = elig * 1.5
	var r := SocietyEngine.make_program(c, too_many)
	check(not r["ok"] and r["error"] == "social.err_beneficiaries", "cannot exceed eligible population")
	var bad_age := probe.duplicate()
	bad_age["age_min"] = 70
	bad_age["age_max"] = 20
	check(SocietyEngine.make_program(c, bad_age)["error"] == "social.err_age", "age range validated")
	# A running program never pays more people than are eligible.
	var ok := SocietyEngine.make_program(c, probe)
	var id := SocietyEngine.add_program(c, ok["program"])
	for p in c.sectors["society"]["programs"]:
		if p["id"] == id:
			p["beneficiaries"] = elig * 10.0
	SocietyEngine.step_month(c, c.price_level)
	for p in c.sectors["society"]["programs"]:
		if p["id"] == id:
			check(float(p["beneficiaries"]) <= SocietyEngine.eligible(c, p) + 0.5, "beneficiaries capped monthly")


func test_market_price_formula() -> void:
	# preco_alvo = ref * exp(elasticidade * log(D/S))
	check_near(ResourceMarket.target_price(100.0, 0.5, 100.0, 100.0), 100.0, 1e-9, "balanced market at reference")
	check_near(ResourceMarket.target_price(100.0, 0.5, 120.0, 100.0), 100.0 * exp(0.5 * log(1.2)), 1e-9, "excess demand")
	check(ResourceMarket.target_price(100.0, 0.5, 80.0, 100.0) < 100.0, "excess supply lowers target")
	# Zero supply: finite, capped pressure.
	var z := ResourceMarket.target_price(100.0, 0.5, 100.0, 0.0)
	check_finite(z, "zero-supply target")
	check_near(z, 100.0 * exp(0.5 * log(ResourceMarket.MAX_PRESSURE_RATIO)), 1e-9, "zero supply uses capped pressure")
	check_near(ResourceMarket.target_price(100.0, 0.5, 0.0, 0.0), 100.0, 1e-9, "empty market stays at reference")
	# Smoothing and monthly limit.
	var p1 := ResourceMarket.next_price(100.0, 100.0, 0.5, 100.0, 0.0)
	check(p1 <= 100.0 * (1.0 + ResourceMarket.MAX_MONTHLY_CHANGE) + 1e-9, "monthly change limited")
	var p := 100.0
	for i in 600:
		p = ResourceMarket.next_price(p, 100.0, 0.5, 100.0, 0.0)
	check(p <= 100.0 * ResourceMarket.PRICE_CAP + 1e-9, "price cap respected")


func test_industry_production_formula() -> void:
	check_near(IndustryEngine.effective_output(100.0, 0.8, 1.1, 1.0, 1.0, 1.0), 88.0, 1e-9, "cap*util*eff")
	check_near(IndustryEngine.effective_output(100.0, 0.8, 1.0, 0.5, 0.9, 0.95), 100.0 * 0.8 * 0.5 * 0.9 * 0.95, 1e-9, "all factors multiply")
	check_near(IndustryEngine.effective_output(100.0, 0.8, 1.0, 0.0, 1.0, 1.0), 0.0, 1e-12, "no inputs, no output")
	check(IndustryEngine.effective_output(100.0, 3.0, 1.0, 5.0, 5.0, 5.0) <= 100.0, "availability factors clamped (no infinite goods)")


func test_input_shortage_cuts_industry() -> void:
	var w := new_world()
	var c := w.country("DEU")
	var g := w.globals
	IndustryEngine.step_month(c, g)
	var steel_before := float(c.sectors["industry"]["steel"]["output"])
	c.sectors["resources"]["iron_ore"]["avail"] = 0.2
	IndustryEngine.step_month(c, g)
	var s: Dictionary = c.sectors["industry"]["steel"]
	check(float(s["input_avail"]) <= 0.2 + 1e-9, "scarcest input limits steel")
	check(float(s["output"]) < steel_before * 0.5, "steel output falls with iron ore shortage")


func test_energy_shortage_hits_production() -> void:
	var w := new_world()
	var c := w.country("BRA")
	var g := w.globals
	IndustryEngine.step_month(c, g)
	var idx_before := float(c.sectors["meta"]["industry_index"])
	c.energy_shortage = 0.3
	var r := IndustryEngine.step_month(c, g)
	check(float(c.sectors["meta"]["industry_index"]) < idx_before, "shortage lowers industrial output")
	check(float(r["supply_shock"]) > 0.0, "shortage creates an inflationary supply shock")
	check(float(r["demand"]) < 0.0, "shortage reduces demand/growth")


func test_infrastructure_not_instant() -> void:
	var w := new_world()
	var c := w.country("BRA")
	var r := InfrastructureEngine.start_project(c, "school", {"units": 1.0}, w.globals)
	check(r["ok"], "project started")
	var res := InfrastructureEngine.step_month(c, w.globals, SimRng.new(1), false)
	check(res["done"].is_empty(), "not completed after one month in normal mode")
	check(c.sectors["infra"]["projects"].size() == 1, "project still active")
	var res2 := InfrastructureEngine.step_month(c, w.globals, SimRng.new(1), true)
	check(res2["done"].size() == 1, "sandbox instant mode completes it")
	check(not InfrastructureEngine.start_project(c, "nope", {}, w.globals)["ok"], "unknown type rejected")


func test_organization_vote() -> void:
	var w := new_world()
	var r := DiplomacyEngine.apply_membership(w, "BRA", "UNSC", SimRng.new(3))
	check(not r["ok"], "UNSC permanent seat is not open")
	var mem := DiplomacyEngine.members(w, "NATO")
	check(mem.has("USA"), "NATO members from data")
	var r2 := DiplomacyEngine.apply_membership(w, "USA", "NATO", SimRng.new(3))
	check(not r2["ok"] and r2["error"] == "org.err_member", "already a member")
	var r3 := DiplomacyEngine.create_org(w, "BRA", "Liga Fictícia", "trade", ["ARG", "URY"], SimRng.new(5))
	check(r3["ok"], "player can create a fictional organization")
	check(w.country("BRA").organizations.has("Liga Fictícia"), "founder is a member")


func test_action_service_rules() -> void:
	var w := new_world()
	var c := w.country("BRA")
	var debt0 := c.debt
	var r := ActionService.perform(w, "BRA", "resource.stock", {"resource": "oil", "days": 30.0}, w.rng)
	check(r["ok"] and float(r["cost"]) > 0.0, "strategic stock has a cost")
	check(c.debt > debt0, "one-off cost financed by debt")
	check(not ActionService.perform(w, "BRA", "industry.modernize", {"industry": "nope"}, w.rng)["ok"], "unknown industry rejected")
	check(ActionService.perform(w, "BRA", "nope", {}, w.rng)["error"] == "act.err_unknown", "unknown action rejected")
	var big := ActionService.perform(w, "BRA", "mil.acquire", {"category": SectorCatalog.EQUIPMENT.keys()[0], "units": 1e6}, w.rng)
	check(not big["ok"], "unaffordable purchase refused")


func test_social_program_through_legislature() -> void:
	var w := new_world()
	var c := w.country("BRA")
	var n0: int = c.sectors["society"]["programs"].size()
	PolicyService.apply_changes(c, {"social_program": {"type": "school_meals", "beneficiaries": 1_000_000.0, "monthly_value": 50.0, "income_max": "lower"}})
	check(c.sectors["society"]["programs"].size() == n0 + 1, "enacted package creates the program")


func test_v1_save_gets_sectors() -> void:
	var w := new_world()
	var d := w.to_dict()
	for cid in d["countries"]:
		d["countries"][cid]["sectors"] = {}
	d["globals"] = {"needs_sector_init": true}
	var w2 := WorldState.from_dict(d)
	check(repo().ensure_sectors(w2), "migration ran")
	check(w2.country("BRA").sectors.has("industry"), "sector state rebuilt")
	check(w2.globals.has("market"), "world sector state rebuilt")
	check(not repo().ensure_sectors(w2), "migration is idempotent")


func test_world_ai_utility_and_memory() -> void:
	var o := WorldAI._cand("energy.rationing", {"share": 0.1}, {"energy_security": 1.0}, 1.0, 0.0, 0.0, "ration_on", "ration", 6)
	var needs := {"energy_security": 1.0, "fiscal_stability": 0.0}
	var u := WorldAI.utility(o, {"energy_security": 1.0, "fiscal_stability": 1.0}, needs)
	check(u > 0.0 and u <= 1.0, "utility normalised to 0..1")
	check(WorldAI.utility(o, {"energy_security": 1.0}, {"energy_security": 0.0}) == 0.0, "no need, no utility")
	var costly := o.duplicate()
	costly["cost_ratio"] = 0.05
	check(WorldAI.utility(costly, {"energy_security": 1.0, "fiscal_stability": 1.0}, needs) < u, "costs reduce utility")
	var ai := {"memory": [], "cooldowns": {}}
	WorldAI._remember(ai, o, u, 100)
	check(not WorldAI._allowed(ai, o, 101), "cooldown respected")
	var off := WorldAI._cand("energy.rationing", {"share": 0.0}, {"growth": 1.0}, 1.0, 0.0, 0.0, "ration_off", "ration2", 6)
	check(not WorldAI._allowed(ai, off, 105), "no contradictory decision within 12 months")
	check(WorldAI._allowed(ai, off, 113), "allowed after 12 months")


func test_world_ai_runs_without_artificial_wars() -> void:
	var w := new_world()
	var r := SimulationRunner.new()
	for d in 200:
		r.advance_day(w)
	var decisions := 0
	for cid in w.country_order:
		decisions += int(w.country(cid).sectors["ai"].get("decisions", 0))
	check(decisions > 20, "AI countries act (%d decisions)" % decisions)
	check(int(w.player().sectors["ai"].get("decisions", 0)) == 0, "player country is not driven by the AI")
	check(w.globals["conflicts"].is_empty(), "no conflicts without escalation")


func test_long_run_substitution_of_expensive_energy() -> void:
	var oil: Dictionary = SectorCatalog.RESOURCES["oil"]
	check_near(ResourceMarket.substitution_after(0.0, 1.1, oil), 0.0, 1e-12, "a normal price teaches nothing")
	var sub := 0.0
	for i in 120:
		sub = ResourceMarket.substitution_after(sub, 2.0, oil)
	check(sub > 0.5 and sub <= ResourceMarket.SUBSTITUTION_MAX, "ten years at twice the price replace a large share of demand")
	check_near(ResourceMarket.substitution_after(0.4, 0.8, oil), 0.4, 1e-12, "the stock never shrinks")
	check_near(ResourceMarket.substitution_after(0.0, 3.0, SectorCatalog.RESOURCES["wheat"]), 0.0, 1e-12, "food and renewables are not substituted")
