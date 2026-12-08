extends TestCase
## BEYOND POWER integration scenarios (section 26), through the real monthly
## loop (SimulationRunner.advance_day), not isolated engine calls.
##  1 tax cut -> companies -> market -> fiscal
##  2 FDI -> negotiation -> installation consumes resources -> production/jobs
##  3 megaproject -> financing -> construction -> stages
##  4 financial crisis -> risk -> market -> investment -> alerts
##  5 full term: covered by test_agenda.test_real_loop_election_closes_term
##    (plan -> goals -> election -> LEGACY) to keep the suite short
##  6 migration of a pre-expansion (schema 2) save
##  7 isolated simulation: forecasting never changes the match
## Plus: domain events are recorded only for the live match.

const DIR := "user://test_saves_bp3"
const BP3_SECTORS := ["cabinet", "agenda", "legacy", "mega", "goals"]

static var _base: Dictionary = {}


static func biz_world(seed_v: int = 42) -> WorldState:
	if not _base.has(seed_v):
		var w0 := new_world(seed_v)
		BusinessEngine.ensure(w0)
		_base[seed_v] = w0.to_dict()
	return WorldState.from_dict(_base[seed_v].duplicate(true))


static func days(w: WorldState, n: int) -> void:
	var r := SimulationRunner.new()
	for i in n:
		r.advance_day(w)


static func companies_of(w: WorldState, cid: String) -> Array:
	var out: Array = []
	var cos := BusinessEngine.companies(w)
	for id in cos:
		if str(cos[id]["country"]) == cid and str(cos[id].get("status", "active")) != "bankrupt":
			out.append(cos[id])
	return out


static func total(list: Array, key: String) -> float:
	var s := 0.0
	for co in list:
		s += float(co.get(key, 0.0))
	return s


# --- 1 -----------------------------------------------------------------------------------------
func test_tax_cut_reaches_companies_market_and_budget() -> void:
	var base := biz_world()
	var cut := biz_world()
	var c := cut.player()
	PolicyService.apply_changes(c, {"tax": {"corporate": float(c.tax_rates["corporate"]) - 0.08}})
	days(base, 120)
	days(cut, 120)
	var cb := base.player()
	var cc := cut.player()
	check(cc.revenue_ratio() < cb.revenue_ratio(), "lower corporate tax lowers revenue")
	check(cc.debt > cb.debt, "the revenue loss is financed with debt")
	var tax_b := total(companies_of(base, "BRA"), "tax_paid")
	var tax_c := total(companies_of(cut, "BRA"), "tax_paid")
	check(tax_c < tax_b, "companies pay less tax (%.3f < %.3f)" % [tax_c, tax_b])
	var ni_b := total(companies_of(base, "BRA"), "ni")
	var ni_c := total(companies_of(cut, "BRA"), "ni")
	check(ni_c > ni_b, "after-tax profit rises")
	var ix_b := float(MarketEngine.index_of(base, "BRA").get("value", 0.0))
	var ix_c := float(MarketEngine.index_of(cut, "BRA").get("value", 0.0))
	check(ix_c > 0.0 and ix_b > 0.0, "indices alive")
	check(ix_c >= ix_b * 0.98, "the market does not punish higher after-tax earnings (%.1f vs %.1f)" % [ix_c, ix_b])


# --- 2 -----------------------------------------------------------------------------------------
func test_fdi_from_proposal_to_jobs() -> void:
	var w := biz_world()
	var c := w.player()
	var rng := SimRng.new(5)
	var pr := {}
	var accepted := false
	# Acceptance is negotiated (a company may still withdraw): try candidates.
	for id in ["volkswagen", "toyota", "byd", "siemens", "samsung", "stellantis", "ford", "hyundai"]:
		var co0 := BusinessEngine.company(w, id)
		if co0.is_empty():
			continue
		pr = FdiService.build_proposal(w, co0, "BRA", rng)
		if pr.is_empty():
			continue
		BusinessEngine.ensure(w)["proposals"].append(pr)
		check(float(pr["fiscal"].get("annual_renuncia", 0.0)) >= 0.0, "the negotiation shows its fiscal cost")
		if str(FdiService.respond(w, pr["id"], "accept").get("result", "")) == "accepted":
			accepted = true
			break
	check(accepted, "an investment is accepted")
	if not accepted:
		return
	var co := BusinessEngine.company(w, pr["company"])
	var plant: Dictionary = co["plants"][-1]
	var left0 := int(plant["months_left"])
	var proj_id := str(pr["project_id"])
	days(w, 95)
	var proj := {}
	for p in c.sectors["infra"]["projects"]:
		if str(p.get("id", "")) == proj_id:
			proj = p
	check(not proj.is_empty(), "the factory is a real construction project")
	check(int(plant["months_left"]) < left0, "installation advances month by month")
	# Production starts only when the plant is ready.
	var cap0 := float(co["capacity"])
	var emp0 := float(co["employees"])
	plant["months_left"] = 1
	BusinessEngine.step_month(w)
	check(float(co["capacity"]) > cap0, "capacity grows when the plant opens")
	check(float(co["employees"]) >= emp0, "jobs follow capacity")


# --- 3 -----------------------------------------------------------------------------------------
func test_megaproject_financing_construction_stages() -> void:
	var w := new_world(42)
	var c := w.player()
	var tid := "university_expansion"
	var r := MegaprojectEngine.propose(w, c, tid, MegaprojectEngine.default_cfg(c, tid))
	check(r["ok"], "proposed")
	var id := str(r["id"])
	MegaprojectEngine.start_study(w, c, id)
	var guard := 0
	while MegaprojectEngine.project(c, id)["status"] == "study" and guard < 24:
		days(w, 30)
		guard += 1
	var ap := MegaprojectEngine.approve(w, c, id)
	check(ap.get("ok", false), "approved after the study")
	var p := MegaprojectEngine.project(c, id)
	var spent0 := float(p["spent_usd"])
	var debt0 := c.debt
	days(w, 120)
	p = MegaprojectEngine.project(c, id)
	check(float(p["spent_usd"]) > spent0, "construction consumes money")
	check(c.debt != debt0, "the budget feels it")
	check(str(p["status"]) != "operating" or int(p.get("stage", 0)) > 0, "no instant completion")
	check(not MegaprojectEngine.commitments(c, p).is_empty(), "inputs and commitments are tracked")


# --- 4 -----------------------------------------------------------------------------------------
func test_financial_crisis_propagates() -> void:
	var calm := biz_world()
	var crisis := biz_world()
	# The same shape the event system uses (financial_turmoil, events.json).
	crisis.active_world_events.append({"id": "financial_turmoil", "months_left": 9, "world": {"risk_aversion": 1.0}})
	days(calm, 60)
	days(crisis, 60)
	var pc := calm.player()
	var px := crisis.player()
	check(px.risk_premium > pc.risk_premium, "risk premium rises")
	var ix_c := float(MarketEngine.index_of(calm, "BRA").get("value", 0.0))
	var ix_x := float(MarketEngine.index_of(crisis, "BRA").get("value", 0.0))
	check(ix_x < ix_c, "the market falls (%.1f < %.1f)" % [ix_x, ix_c])
	check(px.real_gdp <= pc.real_gdp * 1.001, "no boom from a crisis")
	var alerts := AdvisorService.analyse(crisis, "BRA")
	check(not alerts.is_empty(), "advisors raise alerts")


# --- 6 -----------------------------------------------------------------------------------------
static func old_save(w: WorldState) -> Dictionary:
	var d := w.to_dict()
	d["schema_version"] = 2
	d["globals"].erase("biz")
	d["globals"].erase("fin")
	d["globals"].erase("legacy_weights")
	for id in d["countries"]:
		for k in BP3_SECTORS:
			d["countries"][id]["sectors"].erase(k)
	return d


func test_migration_of_a_pre_expansion_save() -> void:
	var s := SaveService.new(DIR)
	s.delete_slot("old")
	var w := new_world(21)
	days(w, 80)
	var d := old_save(w)
	var p0: Dictionary = d["countries"]["BRA"]
	check(s.save("old", d, {"country": "BRA"}) == OK, "old save written")
	var loaded := s.load_slot("old")
	check(loaded["ok"], "old save loads")
	check(FileAccess.file_exists(DIR.path_join("old.pre_v2")), "original file kept before migrating")
	var data: Dictionary = loaded["data"]
	check(int(data["schema_version"]) == WorldState.SCHEMA_VERSION, "migrated to the current schema")
	check(int(data["day_index"]) == 80, "date not reset")
	var w2 := WorldState.from_dict(data)
	var c2 := w2.player()
	for f in ["real_gdp", "inflation", "unemployment", "debt", "approval", "price_level"]:
		check_near(float(c2.get(f)), float(p0[f]), 1e-12, f + " unchanged by migration")
	# Simulate after migration: new systems start lazily, no money appears.
	var debt0 := c2.debt
	days(w2, 35)
	check(not BusinessEngine.companies(w2).is_empty(), "companies created on first use")
	check(absf(c2.debt - debt0) < 0.2 * maxf(debt0, 1.0), "no jump in public debt")
	check(c2.sectors.has("legacy"), "legacy started")
	check(bool(LegacyEngine.st(c2)["current"].get("limited", false)), "the running term is marked as partially observed")
	# Save the migrated match and reload: identical.
	check(s.save("old", w2.to_dict(), {"country": "BRA"}) == OK, "migrated save written")
	var again := s.load_slot("old")
	check(again["ok"] and canon(WorldState.from_dict(again["data"]).to_dict()) == canon(w2.to_dict()), "reload is identical")
	check(SaveService.validate({"countries": {}}) != "", "empty worlds are refused")
	s.delete_slot("old")
	check(not FileAccess.file_exists(DIR.path_join("old.pre_v2")), "deleting the slot removes the kept copy")


# --- 7 -----------------------------------------------------------------------------------------
func test_forecast_never_changes_the_match() -> void:
	ForecastEngine.clear_cache()
	var w := biz_world()
	var twin := biz_world()
	var c := w.player()
	var before := canon(w.to_dict())
	var req := {"decision": {"kind": "changes", "title": "corp", "changes": {"tax": {"corporate": float(c.tax_rates["corporate"]) - 0.05}}}, "horizon": 6, "level": "quick"}
	ForecastEngine.run_sync(w, req)
	var job := ForecastEngine.plan(w, {"decision": req["decision"], "horizon": 12, "level": "quick", "salt": 3})
	ForecastEngine.step(job, 1)
	ForecastEngine.cancel(job)
	check(canon(w.to_dict()) == before, "state hash unchanged after a finished and a cancelled forecast")
	days(w, 31)
	days(twin, 31)
	check(canon(w.to_dict()) == canon(twin.to_dict()), "the match continues exactly as if no forecast had run")


# --- Domain events -----------------------------------------------------------------------------
func test_domain_events_only_for_the_live_match() -> void:
	var live := biz_world()
	var copy := WorldState.from_dict(live.to_dict())
	var prev := DomainEvents.live_world
	DomainEvents.live_world = live
	DomainEvents.drain()
	days(copy, 31)
	check(DomainEvents.drain().is_empty(), "copies (forecasts, tests) emit nothing")
	days(live, 31)
	var names: Array = []
	for e in DomainEvents.drain():
		names.append(str(e["name"]))
		check(str(e["name"]) in DomainEvents.NAMES, "known event name")
	check("market_index_updated" in names, "the live market publishes its monthly update")
	DomainEvents.live_world = prev


# --- Advisor (section 14) ----------------------------------------------------------------------
static func keys_of(list: Array) -> Array:
	return list.map(func(i: Dictionary) -> String: return str(i["key"]))


func test_advisor_business_market_and_megaproject_alerts() -> void:
	var w := biz_world()
	var c := w.player()
	var calm := keys_of(AdvisorService.analyse(w, "BRA"))
	check(not "advisor.market_fall" in calm, "no false market alarm")
	check(not c.sectors.has("mega"), "the advisor never creates lazy state")
	var ix := MarketEngine.index_of(w, "BRA")
	ix["peak"] = float(ix["value"]) * 1.5
	var co: Dictionary = companies_of(w, "BRA")[0]
	co["arrears"] = float(co["rev"]) * 0.05
	var tid := "university_expansion"
	var r := MegaprojectEngine.propose(w, c, tid, MegaprojectEngine.default_cfg(c, tid))
	var p := MegaprojectEngine.project(c, str(r["id"]))
	p["status"] = "construction"
	p["months_late"] = int(p["months_plan"])
	var found := {}
	for i in AdvisorService.analyse(w, "BRA"):
		found[str(i["key"])] = i
	check(found.has("advisor.market_fall") and str(found["advisor.market_fall"]["screen"]) == "market", "market fall with shortcut")
	check_near(float(found.get("advisor.market_fall", {}).get("value", 0.0)), 1.0 / 3.0, 1e-6, "drawdown measured")
	check(found.has("advisor.company_distress") and str(found["advisor.company_distress"]["screen"]).begins_with("company:"), "company in distress")
	check(found.has("advisor.mega_delayed") and str(found["advisor.mega_delayed"]["screen"]) == "mproject:" + str(r["id"]), "late megaproject")
	var pt: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/translations/pt_BR.json"))
	for k in ["advisor.market_fall", "advisor.company_distress", "advisor.mega_delayed"]:
		check(not found.get(k, {}).get("causes", []).is_empty(), k + " carries measured causes")
		check(pt.has(k) and pt.has(k + ".action"), k + " translated with an action")
