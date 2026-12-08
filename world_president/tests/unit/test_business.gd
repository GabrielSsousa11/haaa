extends TestCase
## WORLD PRESIDENT 3.0 — BEYOND POWER: WORLD BUSINESS and WORLD MARKET.
## Balance-sheet identity, no money creation, determinism, attractiveness
## bounds, fiscal NPV additionality, negotiation, state companies without
## double counting, prices never negative, index continuity and lazy start on
## saves made before the expansion.

static var _base: Dictionary = {}


## One initialised world shared by the read-only tests (init is ~0.6 s).
static func biz_world(seed_v: int = 42) -> WorldState:
	if not _base.has(seed_v):
		var w0 := new_world(seed_v)
		BusinessEngine.ensure(w0)
		_base[seed_v] = w0.to_dict()
	return WorldState.from_dict(_base[seed_v].duplicate(true))


static func run_months(w: WorldState, months: int) -> void:
	for m in months:
		for k in 4:
			MarketEngine.step_week(w)
		w.day_index += 15
		BusinessEngine.step_decisions(w)
		w.day_index += 15
		BusinessEngine.step_month(w)
		MarketEngine.step_month(w)


func test_init_creates_real_and_fictional_companies() -> void:
	var w := biz_world()
	var biz := BusinessEngine.ensure(w)
	check(biz["order"].size() > 300, "hundreds of companies (%d)" % biz["order"].size())
	var real := 0
	for id in biz["order"]:
		var co: Dictionary = biz["companies"][id]
		if co["kind"] == "real":
			real += 1
			check(str(co.get("prov", {}).get("cls", "")) != "", "real company %s has a data classification" % id)
		check(w.country(co["country"]) != null, "company %s has a valid country" % id)
	check(real >= 45, "real companies loaded (%d)" % real)
	check(not BusinessEngine.company(w, "petrobras").is_empty(), "Petrobras present")
	check(not BusinessEngine.company(w, "huawei").is_empty(), "unlisted company (null market value) present")
	check(not bool(BusinessEngine.company(w, "huawei")["listed"]), "Huawei is not listed")
	check(MarketEngine.fin(w)["indices"].has("BRA"), "Brazil has a simulated index")


func test_balance_sheet_identity_and_no_money_creation() -> void:
	var w := biz_world()
	run_months(w, 12)
	var biz := BusinessEngine.ensure(w)
	var worst := 0.0
	for id in biz["order"]:
		var co: Dictionary = biz["companies"][id]
		worst = maxf(worst, absf(BusinessEngine.balance_gap(co)))
		for k in ["rev", "ni", "cash", "debt", "equity", "employees"]:
			check_finite(float(co[k]), "%s.%s" % [id, k])
		check(float(co["debt"]) >= -1e-9, "%s debt not negative" % id)
		check(float(co["employees"]) >= 0.0, "%s employees not negative" % id)
	check(worst < 1e-6, "assets = equity + debt + other liabilities (worst gap %.9f)" % worst)


func test_profit_flows_into_cash_and_equity() -> void:
	# A month of an industrial company: equity changes exactly by profit less
	# dividends (nothing appears from nowhere).
	var w := biz_world()
	var co := BusinessEngine.company(w, "weg")
	var hq := w.country(co["country"])
	var eq0 := float(co["equity"])
	BusinessEngine._step_industrial(w, co, hq)
	check_near(float(co["equity"]), eq0 + float(co["ni"]) / 12.0 - float(co["div"]) / 12.0, 1e-9, "equity += profit - dividends")


func test_determinism() -> void:
	var a := biz_world(7)
	var b := biz_world(7)
	run_months(a, 4)
	run_months(b, 4)
	check(canon(a.globals["biz"]) == canon(b.globals["biz"]), "same seed, same companies")
	check(canon(a.globals["fin"]) == canon(b.globals["fin"]), "same seed, same market")


func test_business_rng_does_not_touch_world_rng() -> void:
	var w := biz_world()
	var before := w.rng.randf()
	var w2 := biz_world()
	run_months(w2, 2)
	check_near(w2.rng.randf(), before, 0.0, "the main RNG sequence is unchanged by the business systems")


func test_attractiveness_bounds_and_tax_weight() -> void:
	var w := biz_world()
	for cid in w.country_order:
		var c := w.country(cid)
		for prof in BusinessCatalog.profiles():
			var s := InvestmentClimate.score(c, w.globals, prof)
			check(s >= 0.0 and s <= 100.0, "%s/%s in 0..100" % [cid, prof])
	for prof in BusinessCatalog.profiles():
		var tot := 0.0
		for k in BusinessCatalog.profiles()[prof]:
			tot += float(BusinessCatalog.profiles()[prof][k])
		check_near(tot, 1.0, 1e-6, "weights of %s sum to 1" % prof)
	# A tax cut alone moves the score by at most the tax weight.
	var c2 := w.country("BRA")
	var s0 := InvestmentClimate.score(c2, w.globals)
	var w_tax := float(BusinessCatalog.profiles()["default"].get("tax", 0.0))
	c2.tax_rates["corporate"] = 0.0
	var s1 := InvestmentClimate.score(c2, w.globals)
	check(s1 >= s0, "lower tax never lowers attractiveness")
	check(s1 - s0 <= w_tax * 100.0 + 1e-6, "tax cut bounded by its weight")


func _proposal(w: WorldState) -> Dictionary:
	var rng := SimRng.new(5)
	for id in ["volkswagen", "toyota", "byd", "siemens", "samsung"]:
		var co := BusinessEngine.company(w, id)
		var pr := FdiService.build_proposal(w, co, "BRA", rng)
		if not pr.is_empty():
			BusinessEngine.ensure(w)["proposals"].append(pr)
			return pr
	return {}


func test_fiscal_npv_additionality() -> void:
	var w := biz_world()
	var pr := _proposal(w)
	check(not pr.is_empty(), "a proposal can be built")
	if pr.is_empty():
		return
	var f: Dictionary = pr["fiscal"]
	check_near(float(f["incremental"]), float(f["npv_with"]) - float(f["npv_without"]), 1e-9, "incremental = with - without")
	check(float(f["deadweight"]) >= 0.1 and float(f["deadweight"]) <= 0.8, "deadweight bounded")
	var p2 := pr.duplicate(true)
	p2["incentive"]["tax_holiday"] = 0.0
	var f0 := FdiService.fiscal_npv(w, p2)
	p2["incentive"]["tax_holiday"] = 1.0
	p2["incentive"]["years"] = 10
	var f1 := FdiService.fiscal_npv(w, p2)
	check(float(f1["npv_with"]) < float(f0["npv_with"]), "a bigger incentive costs more")
	check_near(float(f0["pv_renuncia"]), 0.0, 1e-12, "no incentive, no tax expenditure")
	check(float(f1["npv_without"]) == float(f0["npv_without"]), "the no-incentive scenario does not depend on the incentive")


func test_acceptance_follows_terms() -> void:
	var w := biz_world()
	var pr := _proposal(w)
	if pr.is_empty():
		return
	var generous := pr.duplicate(true)
	generous["incentive"]["tax_holiday"] = 1.0
	generous["incentive"]["years"] = 12
	var tough := pr.duplicate(true)
	tough["incentive"]["tax_holiday"] = 0.0
	tough["incentive"]["years"] = 0
	tough["obligations"]["jobs_min"] = float(pr["jobs_direct"]) * 1.5
	var pg := FdiService.acceptance(w, generous)
	var pt := FdiService.acceptance(w, tough)
	check(pg > pt, "more incentive, more likely to accept (%.3f > %.3f)" % [pg, pt])
	check(pg <= 0.97 and pt >= 0.03, "never certain")


func test_accepting_fdi_starts_a_real_factory_project() -> void:
	var w := biz_world()
	var pr := _proposal(w)
	if pr.is_empty():
		return
	var c := w.country("BRA")
	var n0: int = c.sectors["infra"]["projects"].size()
	var debt0 := c.debt
	var r := FdiService._execute(w, pr)
	check(r["result"] == "accepted", "accepted")
	check(c.sectors["infra"]["projects"].size() == n0 + 1, "a factory project starts")
	var proj: Dictionary = c.sectors["infra"]["projects"][-1]
	check(proj["funding"] == "foreign" and proj["type"] == "factory", "foreign-funded factory")
	check_near(c.debt, debt0, 0.0, "the plant is not paid by the state")
	var co := BusinessEngine.company(w, pr["company"])
	check(co["plants"].size() >= 1, "the company records the plant")


func test_respond_reject_and_counter() -> void:
	var w := biz_world()
	var pr := _proposal(w)
	if pr.is_empty():
		return
	var r := FdiService.respond(w, pr["id"], "reject")
	check(r["result"] == "rejected" and FdiService.proposal(w, pr["id"])["status"] == "rejected", "rejected")
	check(not FdiService.respond(w, pr["id"], "accept")["ok"], "closed proposals cannot be answered")
	var p2 := _proposal(w)
	var r2 := FdiService.respond(w, p2["id"], "counter", {"tax_holiday": 0.0, "years": 0})
	check(str(r2["result"]) in ["accepted", "withdrawn", "refused_counter"], "counter answered (%s)" % r2["result"])


func test_soe_dividends_not_double_counted() -> void:
	var w := biz_world()
	BusinessEngine.apply_country_flows(w)
	check_near(w.country("BRA").business_revenue_ratio, 0.0, 1e-12, "base payout: no extra revenue (already in the macro model)")
	var r := BusinessEngine.set_payout(w, "petrobras", 0.9)
	check(r["ok"], "payout set")
	BusinessEngine.apply_country_flows(w)
	check(w.country("BRA").business_revenue_ratio > 0.0, "only the extra dividend is new revenue")


func test_privatization_moves_debt_by_sale_value() -> void:
	var w := biz_world()
	var c := w.country("BRA")
	var co := BusinessEngine.company(w, "petrobras")
	var value := MarketEngine.equity_value(w, co)
	var st := float(co["state_share"])
	var debt0 := c.debt
	var r := BusinessEngine.set_state_share(w, "petrobras", st - 0.1)
	check(r["ok"], "privatisation ok")
	check_near(c.debt, debt0 - 0.1 * value * c.fx, 1e-6, "proceeds reduce public debt")
	check(not BusinessEngine.set_state_share(w, "apple", 0.5)["ok"], "cannot nationalise a foreign company")


func test_prices_positive_and_index_continuity() -> void:
	var w := biz_world()
	run_months(w, 18)
	var f := MarketEngine.fin(w)
	for id in f["assets"]:
		var a: Dictionary = f["assets"][id]
		check(float(a["price"]) > 0.0, "%s price positive" % id)
		check_finite(float(a["price"]), id)
	var ix: Dictionary = f["indices"]["BRA"]
	var before := float(ix["value"])
	MarketEngine._rebalance(w, ix, "BRA", [ix["members"][0]])
	var after := MarketEngine._cap(w, ix["members"]) / float(ix["divisor"])
	check_near(after, before, before * 1e-9, "rebalancing keeps the index level")
	# Delisting a member keeps the level too.
	var co := BusinessEngine.company(w, ix["members"][0])
	MarketEngine.delist(w, co)
	check_near(MarketEngine._cap(w, ix["members"]) / float(ix["divisor"]), before, before * 1e-9, "delisting keeps the index level")


func test_split_keeps_market_value() -> void:
	var w := biz_world()
	var a := MarketEngine.asset(w, "nvidia")
	a["price"] = MarketEngine.SPLIT_AT * 0.999
	a["fund"] = float(a["shares"]) * MarketEngine.SPLIT_AT * 2.0
	var mc0 := float(a["price"]) * float(a["shares"])
	for i in 6:
		MarketEngine.step_week(w)
		if int(a["splits"]) > 0:
			break
	check(int(a["splits"]) > 0, "split happens above the threshold")
	check(float(a["price"]) < MarketEngine.SPLIT_AT, "price back below threshold")
	check(float(a["price"]) * float(a["shares"]) > mc0 * 0.5, "market value preserved through the split")


func test_market_confidence_channel_bounded() -> void:
	var w := biz_world()
	run_months(w, 8)
	for cid in w.country_order:
		var c := w.country(cid)
		check(absf(c.market_confidence_adj) <= 0.05 + 1e-12, "%s market effect bounded" % cid)
		check(absf(c.business_revenue_ratio) <= 0.03 + 1e-12, "%s business revenue bounded" % cid)


func test_old_save_starts_lazily() -> void:
	var w := new_world(9)
	var d := w.to_dict()
	check(not d["globals"].has("biz"), "pre-expansion state has no business data")
	var w2 := WorldState.from_dict(d)
	check(not BusinessEngine.ensure(w2).is_empty(), "business starts on first use")
	check(w2.globals.has("fin"), "market starts with it")
	var d2 := w2.to_dict()
	var w3 := WorldState.from_dict(d2)
	check(canon(w3.globals["biz"]) == canon(w2.globals["biz"]), "business data survives save/load")


func test_fictional_companies_carry_no_real_names() -> void:
	var w := biz_world()
	var real_names := {}
	for rec in BusinessCatalog.real_companies():
		real_names[str(rec["name"]).to_lower()] = true
	for co in BusinessEngine.companies(w).values():
		if co["kind"] != "real":
			check(not real_names.has(str(co["name"]).to_lower()), "fictional %s does not reuse a real name" % co["name"])
			check(str(co.get("prov", {}).get("cls", "")) == "simulada", "fictional data is classified simulada")


func test_daily_prices_and_history_ranges() -> void:
	var w := biz_world()
	var a := MarketEngine.asset(w, "petrobras")
	var ix: Dictionary = MarketEngine.fin(w)["indices"]["BRA"]
	var d0: int = a.get("dhist", []).size()
	var h0: int = a["hist"].size()
	var ih0: int = ix["hist"].size()
	MarketEngine.step_week(w)
	check(a["dhist"].size() == mini(d0 + 5, MarketEngine.HIST_DAYS), "five trading days per week")
	check(a["hist"].size() == h0 + 1 or a["hist"].size() == MarketEngine.HIST_WEEKS, "one weekly close per week")
	check(ix["hist"].size() == ih0 + 1 or ix["hist"].size() == MarketEngine.HIST_WEEKS, "index weekly close")
	check_near(float(a["dhist"][-1]), float(a["price"]), 1e-9, "last daily point is the current price")
	run_months(w, 8)
	check(a["dhist"].size() <= MarketEngine.HIST_DAYS, "daily history capped")
	check(a["mhist"].size() >= 8, "monthly history kept for long ranges")
	var q: Dictionary = MarketEngine.quote(w, "petrobras")
	check(q.has("change_d") and q.has("change_w"), "quote has daily and weekly change")


func test_capital_flows_and_advisor_are_indicators_only() -> void:
	var w := biz_world()
	var c := w.country("BRA")
	run_months(w, 6)
	var debt := c.debt
	var flows: Array = MarketEngine.flows_of(w, "BRA")
	check(not flows.is_empty(), "flows recorded monthly")
	for e in flows:
		check(absf(float(e[1])) <= c.gdp_usd_bn() * 0.05 + 1e-9, "portfolio flow bounded by 5% of GDP")
	var found: Array = MarketAnalysis.findings(w, "BRA")
	check(found.size() >= 2, "advisor gives several findings")
	for f in found:
		check(str(f[1]).begins_with("market.an.") and f[2] is Dictionary, "advisor finding %s well formed" % f[1])
	check_near(c.debt, debt, 1e-12, "reading flows and analysis changes nothing")
	var secs: Array = MarketAnalysis.sectors(w, "BRA")
	check(not secs.is_empty(), "sector performance computed")


func test_firm_entry_replaces_failed_fictional_companies() -> void:
	var w := biz_world()
	var cos := BusinessEngine.companies(w)
	var failed := {}
	var real := {}
	for id in cos:
		var co: Dictionary = cos[id]
		if failed.is_empty() and str(co["kind"]) == "fictional" and str(co["country"]) == "BRA" and bool(co["listed"]):
			failed = co
		elif real.is_empty() and str(co["kind"]) == "real":
			real = co
	check(not failed.is_empty() and not real.is_empty(), "candidates found")
	for co in [failed, real]:
		MarketEngine.delist(w, co)
		co["status"] = "bankrupt"
		co["bankrupt_day"] = w.day_index - 800
	var ix_before := float(MarketEngine.index_of(w, "BRA")["value"])
	var n0 := cos.size()
	BusinessEngine.step_month(w)
	check(cos.size() == n0 + 1, "exactly one entrant (real companies are never replaced)")
	check(str(failed.get("successor", "")) != "" and not real.has("successor") or str(real.get("successor", "")) == "", "only the fictional company has a successor")
	var nco := BusinessEngine.company(w, str(failed["successor"]))
	check(str(nco["status"]) == "active" and str(nco["sector"]) == str(failed["sector"]) and str(nco["country"]) == "BRA", "same country and sector")
	check(str(nco["name"]) != str(failed["name"]), "a new name")
	check(float(nco["cash"]) >= 0.0 and float(nco["employees"]) > 0.0, "valid start")
	check(not MarketEngine.asset(w, str(nco["id"])).is_empty(), "listed on the exchange")
	check_near(float(MarketEngine.index_of(w, "BRA")["value"]), ix_before, 1e-9, "the listing does not move the index")
	BusinessEngine.step_month(w)
	check(cos.size() == n0 + 1, "no second entrant for the same failure")


func test_accepting_rescue_and_incentive_requests_does_not_fail() -> void:
	# Regression: accept on a rescue or incentive request valued it as a
	# foreign plant (cap_add, months) and crashed the Android release build.
	var w := biz_world()
	var biz := BusinessEngine.ensure(w)
	biz["proposals"] = []
	var mine: Array = BusinessEngine.companies(w).values().filter(func(x: Dictionary) -> bool:
		return str(x["country"]) == w.player_id and FdiService.industry_for(str(x["sector"])) != "")
	check(mine.size() >= 2, "the player's country has companies")
	if mine.size() < 2:
		return
	FdiService.add_rescue_request(w, mine[0])
	FdiService.add_incentive_request(w, mine[1])
	var open := FdiService.proposals(w, true)
	check(open.size() == 2, "both requests are open (%d)" % open.size())
	for pr in open:
		check(FdiService.acceptance(w, pr) > 0.0, "%s has an acceptance probability" % pr["kind"])
		var r := FdiService.respond(w, str(pr["id"]), "accept")
		check(r.get("ok", false) and str(r["result"]) in ["accepted", "withdrawn", "rejected"], "%s answered (%s)" % [pr["kind"], r.get("result", "")])


func test_accepting_after_the_company_failed_withdraws() -> void:
	var w := biz_world()
	var pr := _proposal(w)
	if pr.is_empty():
		return
	BusinessEngine.company(w, pr["company"])["status"] = "bankrupt"
	var r := FdiService.respond(w, str(pr["id"]), "accept")
	check(r.get("ok", false) and r["result"] == "withdrawn", "a failed company withdraws its proposal (%s)" % r.get("result", ""))
