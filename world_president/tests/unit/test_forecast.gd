extends TestCase
## WORLD FORECAST (section 8): isolation from the live match, comparable seeds,
## impacts measured with the real engine, social-program cost of 8.8,
## horizons and levels, percentiles only with enough samples, cooperative jobs
## with progress and cancellation, cache, comparison and saved studies.

static var _base: Dictionary = {}


static func world(seed_v: int = 42) -> WorldState:
	if not _base.has(seed_v):
		_base[seed_v] = new_world(seed_v).to_dict()
	return WorldState.from_dict(_base[seed_v].duplicate(true))


static func tax_cut(c: CountryState) -> Dictionary:
	return {"kind": "changes", "title": "corp", "changes": {"tax": {"corporate": float(c.tax_rates["corporate"]) - 0.05}}}


func test_live_match_is_never_modified() -> void:
	ForecastEngine.clear_cache()
	var w := world()
	var c := w.player()
	var before := canon(w.to_dict())
	var rng_before := var_to_bytes(w.rng.get_state())
	var r := ForecastEngine.run_sync(w, {"decision": tax_cut(c), "horizon": 12, "level": "standard"})
	var mega := ForecastEngine.run_sync(w, {"decision": {"kind": "megaproject", "template": "solar_parks", "cfg": {}}, "horizon": 12, "level": "quick"})
	check(r != null and mega != null, "results produced")
	check(canon(w.to_dict()) == before, "world state identical after forecasting")
	check(var_to_bytes(w.rng.get_state()) == rng_before, "main random seed untouched")
	check(not c.sectors.has("mega"), "projected megaproject does not exist in the match")


func test_no_decision_means_zero_impact() -> void:
	ForecastEngine.clear_cache()
	var w := world()
	var r := ForecastEngine.run_sync(w, {"decision": {"kind": "changes", "changes": {}}, "horizon": 6, "level": "standard"})
	for sid in ForecastScenario.IDS:
		for k in ForecastEngine.METRICS:
			check_near(float(r.impacts[sid][k]), 0.0, 1e-12, "%s %s zero with identical seeds" % [sid, k])
	check(r.samples == 8, "eight stochastic pairs at standard level")
	check(r.illustrative, "spread is illustrative with few samples")
	check(r.percentiles.is_empty(), "no percentiles without enough samples")


func test_corporate_tax_cut_uses_the_engine() -> void:
	ForecastEngine.clear_cache()
	var w := world()
	var c := w.player()
	var r := ForecastEngine.run_sync(w, {"decision": tax_cut(c), "horizon": 24, "level": "quick"})
	check(float(r.fiscal["annual_ratio"]) > 0.0, "initial revenue loss is a fiscal cost")
	for sid in ForecastScenario.IDS:
		for k in ForecastEngine.METRICS:
			check_finite(float(r.impacts[sid][k]), sid + " " + k)
	check(float(r.impacts["central"]["debt"]) > 0.0, "lower revenue raises debt in the central case")
	check(r.paths["reference"]["gdp"].size() == 24 and r.paths["policy"]["gdp"].size() == 24, "monthly paths for charts")
	check(not r.advice.is_empty() and str(r.advice[-1][1]) == "forecast.adv.not_guaranteed", "advisor never guarantees")
	check(str(r.institutional["route"]) in ["congress", "decree"], "goes through the existing legislative route")


func test_social_program_cost_formula() -> void:
	ForecastEngine.clear_cache()
	var w := world()
	var c := w.player()
	var elig := SocietyEngine.eligible(c, {"type": "cash_transfer", "income_max": "poor", "age_min": 0, "age_max": 100, "region": "all"})
	var ben := floorf(elig * 0.5)
	var prog := {"type": "cash_transfer", "beneficiaries": ben, "monthly_value": 100.0, "months_per_year": 12, "duration_months": 12, "funding": "debt"}
	var r := ForecastEngine.run_sync(w, {"decision": {"kind": "changes", "changes": {"social_program": prog}}, "horizon": 24, "level": "quick"})
	var s: Dictionary = r.fiscal.get("social", {})
	check(not s.is_empty(), "social cost reported")
	var direct := ben * 100.0 * 12.0 / c.lcu_per_usd / 1e9
	check_near(float(s["direct_year"]), direct, direct * 1e-6, "direct = beneficiaries x monthly value x months")
	check_near(float(s["total_year"]), float(s["direct_year"]) + float(s["admin_year"]), 1e-9, "total = direct + administration")
	check(int(s["months"]) == 12, "cost limited to the program duration")
	check_near(float(r.fiscal["annual_usd"]), float(s["total_year"]), float(s["total_year"]) * 0.05 + 1e-6, "annual fiscal impact includes the programme cost")
	var perm := prog.duplicate()
	perm["duration_months"] = 0
	perm["monthly_value"] = 300.0
	var r2 := ForecastEngine.run_sync(w, {"decision": {"kind": "changes", "changes": {"social_program": perm}}, "horizon": 24, "level": "quick"})
	check(float(r2.impacts["central"]["poverty"]) < 0.0, "transfers reduce poverty (%.5f)" % float(r2.impacts["central"]["poverty"]))
	check(float(r2.impacts["central"]["debt"]) > 0.0, "debt-funded transfers raise debt")


func test_horizons_levels_and_percentiles() -> void:
	ForecastEngine.clear_cache()
	var w := world()
	var c := w.player()
	var q := ForecastEngine.plan(w, {"decision": tax_cut(c), "horizon": 120, "level": "quick"})
	check(int(q["horizon"]) == 48, "ten years only in advanced mode")
	var a := ForecastEngine.plan(w, {"decision": tax_cut(c), "horizon": 120, "level": "advanced"})
	check(int(a["horizon"]) == 120, "advanced mode allows ten years")
	var r := ForecastEngine.run_sync(w, {"decision": tax_cut(c), "horizon": 6, "level": "advanced"})
	check(r.samples >= ForecastEngine.MIN_SAMPLES and not r.illustrative, "advanced has enough samples")
	check(r.percentiles.has("gdp") and float(r.percentiles["gdp"][0]) <= float(r.percentiles["gdp"][2]), "documented percentiles")
	var band: Array = r.fiscal["band"]["gdp"]
	check(float(band[0]) <= r.central("gdp") and float(band[1]) >= r.central("gdp"), "band contains the central case")


func test_jobs_progress_cancel_and_cache() -> void:
	ForecastEngine.clear_cache()
	var w := world()
	var c := w.player()
	var req := {"decision": tax_cut(c), "horizon": 6, "level": "quick"}
	var job := ForecastEngine.plan(w, req)
	var last := 0.0
	var guard := 0
	while not ForecastEngine.step(job, 1) and guard < 1000:
		var pr := ForecastEngine.progress(job)
		check(pr >= last, "progress never goes back")
		last = pr
		guard += 1
	check(job["status"] == "done", "job finishes step by step")
	var sync := ForecastEngine.run_sync(w, req)
	check(canon(sync.impacts) == canon((job["result"] as ForecastResult).impacts), "same result in steps or at once (deterministic)")
	var cached := ForecastEngine.plan(w, req)
	check(cached["status"] == "done", "cached result reused")
	var other := ForecastEngine.plan(w, {"decision": tax_cut(c), "horizon": 12, "level": "quick", "salt": 7})
	ForecastEngine.step(other, 1)
	ForecastEngine.cancel(other)
	check(other["status"] == "cancelled" and other["runs"].is_empty(), "cancellation drops the copies")


func test_compare_and_studies() -> void:
	ForecastEngine.clear_cache()
	var w := world()
	var c := w.player()
	var before := canon(w.to_dict())
	var a := ForecastEngine.run_sync(w, {"decision": tax_cut(c), "horizon": 6, "level": "quick"})
	var b := ForecastEngine.run_sync(w, {"decision": {"kind": "changes", "changes": {"spending": {"infrastructure": float(c.spending.get("infrastructure", 0.02)) + 0.01}}}, "horizon": 6, "level": "quick"})
	var cc := ForecastEngine.run_sync(w, {"decision": {"kind": "package", "items": [tax_cut(c), {"kind": "changes", "changes": {"spending": {"administration": float(c.spending.get("administration", 0.05)) * 0.9}}}]}, "horizon": 6, "level": "quick"})
	var cmp := ForecastEngine.compare([a, b, cc])
	check(cmp["rows"]["gdp"].size() == 3, "three proposals side by side")
	check(not cmp.has("best") and not cmp.has("winner"), "never picks a policy for the player")
	check(cmp["notes"].size() == 3, "pros, cons and cost for each")
	ForecastEngine.studies_path = "user://test_forecast_studies.json"
	if FileAccess.file_exists(ForecastEngine.studies_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ForecastEngine.studies_path))
	ForecastEngine.save_study(w, "A", a)
	ForecastEngine.save_study(w, "B", b)
	var list := ForecastEngine.studies(w)
	check(list.size() == 2, "studies saved")
	var back := ForecastResult.from_dict(list[0]["result"])
	check_near(back.central("gdp"), a.central("gdp"), 1e-9, "study keeps the impacts")
	ForecastEngine.delete_study(w, 0)
	check(ForecastEngine.studies(w).size() == 1, "study deleted")
	check(canon(w.to_dict()) == before, "studies live outside the match")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ForecastEngine.studies_path))
