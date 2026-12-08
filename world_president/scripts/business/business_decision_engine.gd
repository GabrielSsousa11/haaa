class_name BusinessDecisionEngine
extends RefCounted
## Local Utility AI for companies (section 5.8). Each company evaluates its
## options once a quarter:
##   utilidade = retorno_esperado + oportunidade_de_mercado + beneficio_estrategico
##               - custo_de_capital - risco_financeiro - risco_politico - risco_operacional
## Every component is normalised to 0..1. Options that the company cannot
## pay for (cash + borrowing capacity) are discarded: no company invests
## money it does not have.

const ERP := 0.05   # equity risk premium used in the cost of capital

const OPTIONS := ["maintain", "expand", "reduce", "hire", "layoff", "invest_tech", "automate", "open_plant",
	"close_facility", "request_incentives", "enter_market", "transfer_production", "seek_financing", "deleverage"]


static func wacc(w: WorldState, co: Dictionary, hq: CountryState) -> float:
	var sp := BusinessCatalog.sector(co["sector"])
	var cost_equity := float(w.world.get("interest_rate", 0.04)) + hq.risk_premium + float(sp.get("beta", 1.0)) * ERP
	var cost_debt := BusinessEngine._rate(w, hq) * (1.0 - float(co["tax_rate"]))
	var e := maxf(float(co["equity"]), float(co["rev"]) * 0.1)
	var d := float(co.get("debt", 0.0))
	return (cost_equity * e + cost_debt * d) / maxf(e + d, 1e-9)


static func funding_room(co: Dictionary) -> float:
	return maxf(float(co.get("cash", 0.0)) - float(co["rev"]) * 0.04, 0.0) \
		+ maxf(4.0 * maxf(float(co["ebitda"]), 0.0) + 0.3 * float(co.get("fixed", 0.0)) - float(co.get("debt", 0.0)), 0.0)


## Scores every option and returns them sorted (best first). Pure: does not
## change the company (used by the interface to explain a decision too).
static func evaluate(w: WorldState, co: Dictionary) -> Array:
	var hq := w.country(co["country"])
	var sp := BusinessCatalog.sector(co["sector"])
	var industrial: bool = co["model"] == "industrial"
	var k := wacc(w, co, hq)
	var invested := maxf(float(co.get("fixed", 0.0)) + float(co.get("wc", 0.0)), float(co["rev"]) * 0.1)
	var roic := float(co["ebit"]) * (1.0 - float(co["tax_rate"])) / invested
	var util := float(co.get("util", 0.85))
	var hist: Array = co["hist"]["d"]
	var trend := 0.0
	if hist.size() >= 6:
		trend = clampf((float(co["demand_idx"]) / maxf(float(hist[hist.size() - 6]), 1e-6) - 1.0) * 2.0, -1.0, 1.0)
	var lev := float(co.get("debt", 0.0)) / maxf(float(co["ebitda"]), 1e-6) if float(co["ebitda"]) > 0.0 else 6.0
	var fin_risk := clampf(lev / 6.0, 0.0, 1.0)
	var pol_risk := clampf(1.0 - hq.stability + hq.risk_premium * 3.0, 0.0, 1.0)
	var en: Dictionary = hq.sectors.get("energy", {})
	var op_risk := clampf(3.0 * float(en.get("shortage", 0.0)) + float(sp.get("energy_dep", 0.2)) * 0.2, 0.0, 1.0)
	var spread := clampf((roic - k) * 5.0 + 0.5, 0.0, 1.0)            # retorno esperado
	var opportunity := clampf(0.5 + trend * 0.5 + (util - 0.85) * 2.0, 0.0, 1.0)
	var cost_cap := clampf(k / 0.2, 0.0, 1.0)
	var room := funding_room(co)
	var rev := float(co["rev"])
	var wage_pressure := clampf(float(co.get("wage", 0.0)) / maxf(float(co["productivity"]), 1e-9), 0.0, 1.0)
	var labour_tight := clampf((hq.natural_unemployment * 0.9 - hq.unemployment) * 20.0, 0.0, 1.0)
	var out: Array = []
	# [option, return, opportunity, strategic, capital, fin, pol, op, cost]
	out.append(["maintain", 0.5, 0.3, 0.3, cost_cap * 0.5, fin_risk * 0.5, pol_risk * 0.5, op_risk * 0.5, 0.0])
	if industrial:
		var expand_cost := rev * 0.08
		out.append(["expand", spread, opportunity, clampf(float(co["momentum"]) * 4.0 + 0.3, 0.0, 1.0), cost_cap, fin_risk, pol_risk, op_risk, expand_cost])
		out.append(["reduce", clampf(1.0 - spread, 0.0, 1.0) * clampf((0.7 - util) * 4.0, 0.0, 1.0), 1.0 - opportunity, 0.2, 0.0, fin_risk * 0.3, 0.0, 0.0, 0.0])
		out.append(["invest_tech", clampf(0.4 + float(sp.get("rd", 0.02)) * 3.0, 0.0, 1.0), opportunity * 0.6, 0.6, cost_cap, fin_risk, pol_risk * 0.5, 0.0, rev * 0.02])
		out.append(["automate", clampf(wage_pressure * 1.5 + labour_tight * 0.5, 0.0, 1.0), 0.3, 0.4, cost_cap, fin_risk, pol_risk * 0.3, op_risk * 0.3, rev * 0.03])
		var best := _best_destination(w, co)
		if not best.is_empty():
			var attr_gain := clampf((float(best[0]) - InvestmentClimate.score_for_sector(hq, w.globals, co["sector"])) / 30.0 + 0.5, 0.0, 1.0)
			out.append(["open_plant", spread * 0.7 + attr_gain * 0.3, clampf(opportunity * 1.1, 0.0, 1.0), attr_gain, cost_cap,
				fin_risk, clampf(1.0 - float(best[0]) / 100.0, 0.0, 1.0), op_risk, rev * 0.06, best[1]])
			out.append(["transfer_production", attr_gain * clampf(1.0 - spread, 0.2, 1.0), 0.4, attr_gain, cost_cap, fin_risk,
				clampf(1.0 - float(best[0]) / 100.0, 0.0, 1.0), op_risk, rev * 0.04, best[1]])
			out.append(["enter_market", clampf(float(best[0]) / 100.0, 0.0, 1.0) * 0.8, opportunity * 0.7, 0.4, cost_cap * 0.6, fin_risk * 0.6,
				clampf(1.0 - float(best[0]) / 100.0, 0.0, 1.0), 0.1, rev * 0.01, best[1]])
		if co["ops"].size() > 1 and util < 0.6:
			out.append(["close_facility", clampf((0.6 - util) * 3.0, 0.0, 1.0), 0.2, 0.2, 0.0, fin_risk * 0.2, 0.3, 0.0, 0.0])
		if co["country"] == w.player_id and spread < 0.45 and util < 0.85 and co["kind"] != "real":
			out.append(["request_incentives", clampf(0.6 - spread, 0.0, 1.0), 0.4, 0.3, 0.0, 0.0, pol_risk, 0.0, 0.0])
		if float(co.get("cash", 0.0)) < rev * 0.05 and float(co["ebitda"]) > 0.0:
			out.append(["seek_financing", 0.6, 0.5, 0.4, cost_cap, fin_risk * 0.5, 0.0, 0.0, 0.0])
		if lev > 3.0 and float(co.get("cash", 0.0)) > rev * 0.1:
			out.append(["deleverage", clampf(lev / 6.0, 0.0, 1.0), 0.3, 0.5, 0.0, 0.0, 0.0, 0.0, 0.0])
	out.append(["hire", clampf((util - 0.85) * 4.0 + 0.3, 0.0, 1.0), opportunity, 0.3, 0.0, fin_risk * 0.3, pol_risk * 0.2, 0.0, 0.0])
	out.append(["layoff", clampf((0.75 - util) * 3.0, 0.0, 1.0) + clampf(-float(co["ni"]) / maxf(rev, 1e-6) * 5.0, 0.0, 0.5), 0.2, 0.1, 0.0, fin_risk * 0.2, 0.2, 0.0, 0.0])
	var scored: Array = []
	for o in out:
		var cost := float(o[8])
		if cost > room:
			continue  # cannot be financed
		var u := float(o[1]) + float(o[2]) + float(o[3]) - float(o[4]) - float(o[5]) - float(o[6]) - float(o[7])
		scored.append({"option": o[0], "utility": u, "cost": cost, "target": str(o[9]) if o.size() > 9 else "",
			"parts": {"return": o[1], "opportunity": o[2], "strategic": o[3], "capital": o[4], "financial": o[5], "political": o[6], "operational": o[7]}})
	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["utility"]) > float(b["utility"]) if a["utility"] != b["utility"] else str(a["option"]) < str(b["option"]))
	return scored


## Candidate destination for a new plant or market (best attractiveness
## for the sector among large economies and where the company already is).
static func _best_destination(w: WorldState, co: Dictionary) -> Array:
	# Best of the large economies for the sector (the same for every company
	# of the sector this month), then the countries where the company is.
	var key := "dest|" + str(co["sector"])
	var top: Array = InvestmentClimate.batch_get(key, [])
	if top.is_empty():
		var rank := InvestmentClimate.ranking(w, co["sector"], ensure_big(w))
		top = rank[0] if not rank.is_empty() else []
		InvestmentClimate.batch_set(key, top)
	var cands: Array = []
	for op in co["ops"]:
		if not op[0] in cands:
			cands.append(op[0])
	var best := top
	for r in InvestmentClimate.ranking(w, co["sector"], cands).slice(0, 1):
		if best.is_empty() or float(r[0]) > float(best[0]) or (float(r[0]) == float(best[0]) and str(r[1]) < str(best[1])):
			best = r
	return best


## The 40 largest economies at the moment (cached per month).
static func ensure_big(w: WorldState) -> Array:
	var biz := BusinessEngine.ensure(w)
	if int(biz.get("big_day", -1)) == w.day_index and biz.has("big"):
		return biz["big"]
	var arr: Array = []
	for cid in w.country_order:
		arr.append([w.country(cid).gdp_usd_bn(), cid])
	arr.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var out: Array = []
	for i in mini(40, arr.size()):
		out.append(arr[i][1])
	biz["big"] = out
	biz["big_day"] = w.day_index
	return out


## Picks and executes the best option. Returns notes for the news.
static func decide(w: WorldState, co: Dictionary, rng: SimRng) -> Array:
	var options := evaluate(w, co)
	if options.is_empty():
		return []
	var best: Dictionary = options[0]
	# A little randomness among near-equal options (bounded rationality).
	if options.size() > 1 and absf(float(options[1]["utility"]) - float(best["utility"])) < 0.05 and rng.chance(0.3):
		best = options[1]
	var opt := str(best["option"])
	co["decisions"].append({"day": w.day_index, "option": opt, "utility": best["utility"], "target": best["target"]})
	while co["decisions"].size() > 12:
		co["decisions"].pop_front()
	return execute(w, co, opt, str(best["target"]), rng)


static func execute(w: WorldState, co: Dictionary, opt: String, target: String, rng: SimRng) -> Array:
	var notes: Array = []
	var rev := float(co["rev"])
	var hq := w.country(co["country"])
	var visible: bool = co["country"] == w.player_id or target == w.player_id
	match opt:
		"expand":
			co["growth_capex"] = float(co.get("growth_capex", 0.0)) + rev * 0.03
			if visible and co["kind"] == "real" or (visible and rev > 1.0):
				notes.append(BusinessEngine._note("biz.expand", co, "good"))
		"reduce":
			co["growth_capex"] = float(co.get("growth_capex", 0.0)) * 0.5
		"invest_tech":
			co["rd_rate"] = minf(float(co["rd_rate"]) + 0.004, 0.3)
		"automate":
			var gain := 0.04
			co["automation"] = minf(float(co["automation"]) + gain, 0.5)
			co["fixed"] = float(co.get("fixed", 0.0)) + rev * 0.03
			co["cash"] = float(co.get("cash", 0.0)) - rev * 0.03
			BusinessEngine.settle_cash(co)
			_industry_efficiency(w, co, 0.004)
			if visible:
				notes.append(BusinessEngine._note("biz.automation", co, "info"))
		"open_plant", "transfer_production":
			if target != "":
				notes.append_array(FdiService.company_plans_plant(w, co, target, opt == "transfer_production", rng))
		"enter_market":
			if target != "" and not _has_op(co, target, "gdp"):
				co["ops"].append([target, "gdp", 0.02, maxf(BusinessCatalog.driver_value(w, target, "gdp"), 1e-9)])
				co["cash"] = float(co.get("cash", 0.0)) - rev * 0.01
				BusinessEngine.settle_cash(co)
				co["fixed"] = float(co.get("fixed", 0.0)) + rev * 0.01
				if target == w.player_id:
					notes.append(BusinessEngine._note("biz.enter_market", co, "info", {"target": target}))
		"close_facility":
			notes.append_array(close_worst(w, co))
		"request_incentives":
			FdiService.add_incentive_request(w, co)
		"seek_financing":
			var amount := rev * 0.05
			co["debt"] = float(co.get("debt", 0.0)) + amount
			co["cash"] = float(co.get("cash", 0.0)) + amount
		"deleverage":
			var repay := minf(float(co["cash"]) - rev * 0.05, float(co["debt"]) * 0.1)
			if repay > 0.0:
				co["cash"] = float(co["cash"]) - repay
				co["debt"] = float(co["debt"]) - repay
		"hire":
			co["employees"] = float(co["employees"]) * 1.01
		"layoff":
			var cut := float(co["employees"]) * 0.03
			co["employees"] = float(co["employees"]) - cut
			if cut > 1.0:
				BusinessEngine.labour_shock(hq, cut * 0.5)   # half are absorbed by the normal churn
				if visible:
					notes.append(BusinessEngine._note("biz.layoffs", co, "warn", {"jobs": cut * 1000.0}))
	return notes


static func _has_op(co: Dictionary, cid: String, driver: String) -> bool:
	for op in co["ops"]:
		if op[0] == cid and op[1] == driver:
			return true
	return false


## Automation raises the efficiency of the company's industries a little.
static func _industry_efficiency(w: WorldState, co: Dictionary, gain: float) -> void:
	for op in co["ops"]:
		if str(op[1]).begins_with("industry:"):
			var c := w.country(op[0])
			var s: Dictionary = c.sectors["industry"].get(str(op[1]).substr(9), {})
			if not s.is_empty():
				s["eff"] = minf(1.6, float(s["eff"]) * (1.0 + gain * clampf(float(op[2]), 0.0, 1.0)))


## Closes the operation in the least attractive country (not the home one):
## industry capacity closes and the jobs are lost there.
static func close_worst(w: WorldState, co: Dictionary) -> Array:
	var worst := -1
	var worst_score := 1e9
	for i in co["ops"].size():
		var op: Array = co["ops"][i]
		if op[0] == co["country"] or not str(op[1]).begins_with("industry:"):
			continue
		var sc := InvestmentClimate.score_for_sector(w.country(op[0]), w.globals, co["sector"])
		if sc < worst_score:
			worst_score = sc
			worst = i
	if worst < 0:
		return []
	var op2: Array = co["ops"][worst]
	var c := w.country(op2[0])
	DomainEvents.emit_w(w, "company_operations_changed", {"company": str(co["id"]), "country": c.id, "change": "facility_closed"})
	var share := float(op2[2]) / maxf(BusinessEngine._total_share(co), 1e-9)
	var iid := str(op2[1]).substr(9)
	var s: Dictionary = c.sectors["industry"].get(iid, {})
	if not s.is_empty():
		var out_usd := float(co["rev"]) * share / maxf(BusinessCatalog.usd_price(c), 1e-9)
		IndustryEngine.decommission(c, iid, clampf(out_usd / maxf(float(s["cap"]), 1e-9), 0.0, 0.3))
	var jobs := float(co["employees"]) * share
	BusinessEngine.labour_shock(c, jobs)
	co["employees"] = float(co["employees"]) - jobs
	co["ops"].remove_at(worst)
	var n := BusinessEngine._note("biz.closure", co, "bad", {"target": c.id, "jobs": jobs * 1000.0})
	n["country"] = c.id
	return [n]
