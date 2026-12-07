extends TestCase
## Whole-world behaviour: determinism, long-run stability, policy responses.


func _run_days(w: WorldState, days: int) -> void:
	var r := SimulationRunner.new()
	for i in days:
		r.advance_day(w)


func test_determinism_same_seed() -> void:
	var a := new_world(123)
	var b := new_world(123)
	_run_days(a, 200)
	_run_days(b, 200)
	check(canon(a.to_dict()) == canon(b.to_dict()), "same seed, same world")
	var c := new_world(124)
	_run_days(c, 200)
	check(canon(a.to_dict()) != canon(c.to_dict()), "different seed, different world")


func test_determinism_across_save_load() -> void:
	var a := new_world(77)
	_run_days(a, 100)
	var b := WorldState.from_dict(bytes_to_var(var_to_bytes(a.to_dict())))
	_run_days(a, 100)
	_run_days(b, 100)
	check(canon(a.to_dict()) == canon(b.to_dict()), "resume after load is identical")


func test_long_run_stability_all_countries() -> void:
	var w := new_world(2026)
	w.player_id = ""  # pure AI world, 20 years
	var r := SimulationRunner.new()
	for i in 365 * 20:
		r.advance_day(w)
	var bad := 0
	for id in w.country_order:
		var c := w.country(id)
		for v in [c.real_gdp, c.inflation, c.unemployment, c.debt, c.fx, c.approval, c.hdi, c.population]:
			if is_nan(v) or is_inf(v):
				bad += 1
		check(c.inflation > -0.06 and c.inflation <= 50.0, id + " inflation bounded: %.3f" % c.inflation)
		check(c.unemployment >= 0.01 and c.unemployment <= 0.5, id + " unemployment bounded")
		check(c.potential_growth > -0.031 and c.potential_growth < 0.081, id + " potential growth bounded")
		check(c.real_gdp > 0.0, id + " GDP positive")
	check(bad == 0, "no NaN/Inf in 195 countries after 20 years")
	var g := float(w.world["growth"])
	check(g > -0.03 and g < 0.07, "world growth plausible: %.3f" % g)


func _months(w: WorldState, id: String, changes: Dictionary, months: int) -> CountryState:
	var c := w.country(id).clone()
	PolicyService.apply_changes(c, changes)
	for m in months:
		SimulationRunner.step_country_month(c, w.world, SimulationRunner.anchor_rate(w, c), null)
	return c


func test_rate_hike_lowers_inflation_and_activity() -> void:
	var w := new_world(5, "TUR")
	var base := w.country("TUR").clone()
	var hawk := w.country("TUR").clone()
	hawk.cb_independence = 0.1
	base.cb_independence = 0.1
	base.player_rate_request = base.policy_rate
	hawk.player_rate_request = base.policy_rate + 0.10
	for m in 24:
		SimulationRunner.step_country_month(base, w.world, 0.0, null)
		SimulationRunner.step_country_month(hawk, w.world, 0.0, null)
	check(hawk.inflation < base.inflation, "higher rates reduce inflation (lagged)")
	check(hawk.real_gdp < base.real_gdp, "higher rates cost output")
	check(hawk.unemployment > base.unemployment, "higher rates raise unemployment")


func test_fiscal_expansion_tradeoffs() -> void:
	var w := new_world(5)
	var sp: Dictionary = w.country("BRA").spending.duplicate()
	sp["infrastructure"] = float(sp["infrastructure"]) + 0.02
	var base := _months(w, "BRA", {}, 36)
	var exp := _months(w, "BRA", {"spending": sp}, 36)
	check(exp.debt_ratio() > base.debt_ratio(), "more spending raises debt")
	check(exp.infrastructure > base.infrastructure, "infrastructure stock grows")
	check(exp.inflation >= base.inflation - 0.001, "stimulus does not lower inflation")


func test_tax_cut_tradeoffs() -> void:
	var w := new_world(5)
	var tr: Dictionary = w.country("USA").tax_rates.duplicate()
	tr["corporate"] = float(tr["corporate"]) - 0.08
	var base := _months(w, "USA", {}, 36)
	var cut := _months(w, "USA", {"tax": tr}, 36)
	check(cut.investment_rate > base.investment_rate, "lower corporate tax stimulates investment")
	check(cut.revenue_ratio() < base.revenue_ratio(), "but reduces revenue (no free lunch)")


func test_projection_service() -> void:
	var w := new_world(9)
	var sp: Dictionary = w.player().spending.duplicate()
	sp["education"] = float(sp["education"]) + 0.01
	var proj := ProjectionService.project(w, "BRA", {"spending": sp}, 24)
	check(proj["central"]["debt"] > 0.0, "projection shows higher debt")
	check(proj["low"]["debt"] <= proj["central"]["debt"] and proj["high"]["debt"] >= proj["central"]["debt"], "band contains central")
	check(proj["probability"] > 0.0 and proj["probability"] < 1.0, "democracy: uncertain vote")
	check(absf(float(proj["fiscal_cost_ratio"]) - 0.01) < 0.002, "fiscal cost ~1% GDP")


func test_legislature_and_decree() -> void:
	var w := new_world(3, "SAU")
	var bill := LegislativeEngine.submit(w, "SAU", "t", "", {"tax": {"consumption": 0.2}})
	check(bill["status"] == "decreed", "absolute monarchy enacts by decree")
	check_near(float(w.country("SAU").tax_rates["consumption"]), 0.2, 1e-9, "decree applied")
	var b2 := LegislativeEngine.submit(w, "BRA", "t", "", {"tax": {"income": 0.6}})
	check(b2["status"] == "pending", "democracy needs a vote")
	check(float(b2["probability"]) < 0.3, "sweeping tax hike is hard to pass")
