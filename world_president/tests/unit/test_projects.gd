extends TestCase
## WORLD PROJECTS (section 7): catalog, life cycle, progress limited to the
## stage, no completion by elapsed time, cost factors without double counting,
## commitments not booked as spending, benefits through existing channels in
## proportion to operational capital, maintenance and depreciation, actions
## (revise, expand, suspend, resume, cancel), evaluation and persistence.

static var _base: Dictionary = {}


static func world(seed_v: int = 42) -> WorldState:
	if not _base.has(seed_v):
		_base[seed_v] = new_world(seed_v).to_dict()
	return WorldState.from_dict(_base[seed_v].duplicate(true))


## Runs only the megaproject step for `months` (fast; the macro model is idle).
static func months(w: WorldState, c: CountryState, n: int, rng: SimRng = null) -> float:
	var spend := 0.0
	for i in n:
		spend += float(MegaprojectEngine.step_country(c, w.globals, rng)["spending"])
		w.day_index += 30
	return spend


static func started(w: WorldState, c: CountryState, tid: String, cfg: Dictionary = {}) -> Dictionary:
	var full := MegaprojectEngine.default_cfg(c, tid)
	for k in cfg:
		full[k] = cfg[k]
	var r := MegaprojectEngine.propose(w, c, tid, full)
	if not r["ok"]:
		return {}
	var id := str(r["id"])
	MegaprojectEngine.start_study(w, c, id)
	var guard := 0
	while MegaprojectEngine.project(c, id)["status"] == "study" and guard < 60:
		months(w, c, 1)
		guard += 1
	MegaprojectEngine.approve(w, c, id)
	return MegaprojectEngine.project(c, id)


func test_catalog_covers_the_five_categories() -> void:
	var t := MegaprojectEngine.templates()
	check(t.size() == 30, "30 megaprojects (%d)" % t.size())
	for cat in MegaprojectEngine.CATEGORIES:
		check(MegaprojectEngine.templates_of(cat).size() >= 5, "%s has projects" % cat)
	for id in ["rail_network", "high_speed_rail", "nuclear_program", "energy_independence", "semiconductor_hub", "space_program",
			"ai_development", "hospital_network", "sanitation_universal", "housing_program"]:
		check(t.has(id), "has " + id)
	var cs := 0.0
	var ts := 0.0
	for s in MegaprojectEngine.STAGES:
		cs += float(s[1])
		ts += float(s[2])
	check_near(cs, 1.0, 1e-9, "stage costs add up")
	check_near(ts, 1.0, 1e-9, "stage times add up")
	check(MegaprojectEngine.STAGES.size() == 8, "eight stages")


func test_life_cycle_and_no_completion_by_time() -> void:
	var w := world()
	var c := w.player()
	var r := MegaprojectEngine.propose(w, c, "rail_network", MegaprojectEngine.default_cfg(c, "rail_network"))
	check(r["ok"], "rail network proposed")
	var id := str(r["id"])
	check(not MegaprojectEngine.approve(w, c, id)["ok"], "cannot approve without the feasibility study")
	MegaprojectEngine.start_study(w, c, id)
	var p := MegaprojectEngine.project(c, id)
	months(w, c, 1)
	check(float(p["stage_prog"][1]) == 0.0, "progress limited to the current stage")
	var guard := 0
	while p["status"] == "study" and guard < 40:
		months(w, c, 1)
		guard += 1
	check(p["status"] == "awaiting", "study ends awaiting approval (%s)" % p["status"])
	check(bool(p["revealed"]), "study reveals site conditions")
	check(MegaprojectEngine.approve(w, c, id)["ok"], "approved")
	months(w, c, 1)
	check(p["status"] == "planning", "planning after approval")
	# A very slow administration does not finish just because the planned time passed.
	c.sectors["meta"]["admin_efficiency"] = 0.15
	months(w, c, int(p["months_plan"]) + 2)
	check(p["status"] != "done", "not finished by elapsed time")
	check(float(p["progress"]) < 0.9, "progress follows the pace (%.2f)" % float(p["progress"]))
	check(int(p["months_late"]) > 0, "delay recorded")
	c.sectors["meta"]["admin_efficiency"] = 0.9
	guard = 0
	while p["status"] != "done" and guard < 400:
		months(w, c, 1)
		guard += 1
	check(p["status"] == "done", "eventually done")
	check_near(float(p["progress"]), 1.0, 1e-6, "fully built")
	check(float(p["spent_usd"]) > float(p["cost_base"]) * 0.95, "cost spent")


func test_progress_depends_on_funding_inputs_and_capacity() -> void:
	var w := world()
	var c := w.player()
	var p := started(w, c, "logistics_corridors")
	var w2 := world()
	var c2 := w2.player()
	var p2 := started(w2, c2, "logistics_corridors")
	c2.debt = c2.nominal_gdp() * (c2.debt_tolerance + 0.4)  # no budget room
	c2.energy_shortage = 0.4  # inputs scarce
	months(w, c, 12)
	months(w2, c2, 12)
	check(float(p2["progress"]) < float(p["progress"]) * 0.8, "fiscal stress and shortages slow the work (%.3f vs %.3f)" % [float(p2["progress"]), float(p["progress"])])
	check(MegaprojectEngine.financial_availability(c2, w2.globals, p2, 1.0) < 0.6, "financial availability drops")


func test_commitments_are_not_spending() -> void:
	var w := world()
	var c := w.player()
	var p := started(w, c, "hydro_complex")
	check(p["status"] == "approved", "approved")
	var cm := MegaprojectEngine.commitments(c, p)
	check(not cm.is_empty() and float(cm[0]) > 0.0, "multi-year commitment recorded")
	var spent0 := float(p["spent_usd"])
	var ratio := months(w, c, 1)
	var built_usd := float(p["spent_usd"]) - spent0
	check(built_usd < float(cm[0]), "only the work done is spent, not the commitment")
	check_near(ratio / 12.0 * c.nominal_gdp() / c.fx, built_usd, built_usd * 0.05 + 1e-6, "spending equals the work done this month")


func test_cost_factors_no_double_counting() -> void:
	var w := world()
	var c := w.player()
	var p := started(w, c, "solar_parks")
	var f0 := MegaprojectEngine.cost_factors(c, w.globals, p, 5)
	check_near(float(f0["inflation"]) * float(f0["fx"]), 1.0, 1e-9, "no change, no factor")
	c.price_level *= 1.2
	c.fx *= 1.5
	var f := MegaprojectEngine.cost_factors(c, w.globals, p, 5)
	var m := clampf(float(MegaprojectEngine.template("solar_parks")["imp"]) * float(MegaprojectEngine.STAGES[5][4]), 0.0, 0.95)
	check_near(float(f["inflation"]) * float(f["fx"]), (1.0 - m) * 1.2 + m * 1.5, 1e-9, "domestic share follows CPI, imported share follows the exchange rate")
	check(float(f["fx"]) > 1.0, "imported projects are sensitive to the exchange rate")
	check_near(float(f["inputs"]), 1.0, 1e-9, "input factor only moves with relative commodity prices")


func test_benefits_follow_operational_capital() -> void:
	var w := world()
	var c := w.player()
	var gw0 := float(c.sectors["energy"]["sources"]["solar"]["gw"])
	var p := started(w, c, "solar_parks")
	var guard := 0
	while p["status"] != "done" and guard < 200:
		months(w, c, 1)
		guard += 1
	check(p["status"] == "done", "solar parks done")
	var added := float(c.sectors["energy"]["sources"]["solar"]["gw"]) - gw0
	var planned := 0.0
	for e in p["effects"]:
		if e[0] == "gw":
			planned += float(e[2])
	check(planned > 0.0, "solar parks deliver capacity")
	check_near(added, planned * float(p["op"]), planned * 0.02, "capacity in the energy system = operational share")
	# No maintenance: capacity depreciates and is withdrawn from the grid.
	MegaprojectEngine.revise(w, c, str(p["id"]), {"maint": 0.0})
	months(w, c, 24)
	check(float(p["op"]) < 0.95, "capacity depreciates without maintenance (%.3f)" % float(p["op"]))
	var added2 := float(c.sectors["energy"]["sources"]["solar"]["gw"]) - gw0
	check(added2 < added, "less operational capacity reaches the energy system")
	MegaprojectEngine.revise(w, c, str(p["id"]), {"maint": 1.5})
	var op_low := float(p["op"])
	months(w, c, 24)
	check(float(p["op"]) > op_low, "extra maintenance recovers capacity")
	check(float(p["benefit_now"]) > 0.0, "effective benefit reported")


func test_phased_network_operates_partially() -> void:
	var w := world()
	var c := w.player()
	var p := started(w, c, "sanitation_universal")
	var partial := false
	var guard := 0
	while p["status"] != "done" and guard < 300:
		months(w, c, 1)
		if p["status"] == "partial":
			partial = true
		guard += 1
	check(partial, "network was partially operational before completion")


func test_actions_show_consequences_and_keep_state() -> void:
	var w := world()
	var c := w.player()
	var p := started(w, c, "rail_network")
	months(w, c, 20)
	var id := str(p["id"])
	var snap := canon(c.sectors["mega"])
	var pv := MegaprojectEngine.preview(w, c, id, "expand", {"extra": 0.5})
	check(float(pv["cost_delta"]) > 0.0, "expanding costs more")
	check(int(pv["months_delta"]) >= 0, "expanding does not shorten the project")
	var pc := MegaprojectEngine.preview(w, c, id, "cancel")
	check(float(pc["penalty"]) > 0.0, "cancelling has a penalty")
	check(canon(c.sectors["mega"]) == snap, "previews change nothing")
	var cost0 := float(p["cost_base"])
	check(MegaprojectEngine.expand(w, c, id, 0.5)["ok"], "expanded")
	check(float(p["cost_base"]) > cost0, "larger project")
	check(MegaprojectEngine.suspend(w, c, id)["ok"], "suspended")
	var prog := float(p["progress"])
	months(w, c, 3)
	check_near(float(p["progress"]), prog, 1e-12, "no progress while suspended")
	check(MegaprojectEngine.resume(w, c, id)["ok"], "resumed")
	months(w, c, 2)
	check(float(p["progress"]) > prog, "progress after resuming")
	var spent := float(p["spent_usd"])
	check(MegaprojectEngine.cancel(w, c, id)["ok"], "cancelled")
	months(w, c, 1)
	check(float(p["spent_usd"]) > spent, "termination penalty paid")
	check(p["status"] == "cancelled", "stays cancelled")


func test_evaluation_distinguishes_returns() -> void:
	var w := world()
	var c := w.player()
	var neg := 0
	var pos := 0
	for tid in MegaprojectEngine.templates():
		var q := MegaprojectEngine.quote(c, w.globals, tid, MegaprojectEngine.default_cfg(c, tid))
		var ev: Dictionary = q["eval"]
		for k in ["econ_npv", "fin_npv", "fiscal_npv", "bcr"]:
			check_finite(float(ev[k]), tid + " " + k)
		if float(ev["econ_npv"]) < 0.0:
			neg += 1
		else:
			pos += 1
		if float(ev["fin_npv"]) <= 0.0:
			check(not MegaprojectEngine.funding_allowed(c, w.globals, "private", ev), tid + ": no private funding without financial return")
	check(pos > 0, "some projects pay off (%d)" % pos)
	check(neg > 0, "not every project pays off (%d)" % neg)


func test_energy_independence_is_configurable() -> void:
	var w := world()
	var c := w.player()
	var cfg := MegaprojectEngine.default_cfg(c, "energy_independence")
	var q1 := MegaprojectEngine.quote(c, w.globals, "energy_independence", cfg)
	cfg["components"] = {"generation": 1.0}
	cfg["source"] = "wind"
	var q2 := MegaprojectEngine.quote(c, w.globals, "energy_independence", cfg)
	var kinds1 := {}
	for e in q1["effects"]:
		kinds1[e[0]] = true
	var only_wind := true
	for e in q2["effects"]:
		if e[0] == "gw" and e[1] != "wind":
			only_wind = false
	check(kinds1.has("ind") and kinds1.has("eff") and kinds1.has("storage"), "default mix covers refining, efficiency and storage")
	check(only_wind, "configured generation source used")
	var ind := MegaprojectEngine.energy_indicators(c, w.globals)
	for k in ["elec_import", "oil_dependency", "capacity_gw", "refining_cap", "demand_twh", "oil_stock_days", "cost", "new_cost", "oil_import_price"]:
		check(ind.has(k), "indicator " + k)


func test_full_simulation_pays_and_persists() -> void:
	var w := world()
	var c := w.player()
	var p := started(w, c, "university_expansion")
	var id := str(p["id"])
	var r := SimulationRunner.new()
	var spent0 := float(p["spent_usd"])
	for i in 70:
		r.advance_day(w)
	check(float(MegaprojectEngine.project(c, id)["spent_usd"]) > spent0, "runs inside the monthly sector step")
	var w2 := WorldState.from_dict(w.to_dict())
	check(canon(w2.player().sectors["mega"]) == canon(c.sectors["mega"]), "megaprojects survive save/load")
	# Countries without megaprojects have no state at all.
	check(not w.country("ARG").sectors.has("mega"), "lazy state")
