class_name BusinessEngine
extends RefCounted
## WORLD BUSINESS (section 5): companies with simplified financial
## statements, employment, financing, distress, state ownership and the link
## to the macro model.
##
## Monthly statements (annualised values, monthly flows = /12):
##   receita            = demanda (drivers da simulação) limitada pela capacidade
##   resultado_operacional = receita - custos_de_producao - despesas_operacionais - depreciacao
##   lucro_antes_impostos  = resultado_operacional - despesas_financeiras + receitas_financeiras
##   lucro_liquido         = lucro_antes_impostos - impostos_sobre_lucro
##   fluxo_caixa = lucro_liquido + depreciacao - investimento - variacao_capital_de_giro
##                 + financiamento_liquido - dividendos
##   valor_adicionado = valor_da_producao - consumo_intermediario
## The balance sheet always balances: ativos (fixos + caixa + giro) =
## patrimonio + divida + outros_passivos (constant). Money is never created:
## cash only moves through the flows above.
##
## Macro link (no double counting): revenue follows the simulated drivers;
## company value added is a micro view of GDP and is never added to it. The
## feedback channels are the existing ones (factory projects, capacity
## closures, efficiency) plus `CountryState.business_revenue_ratio` for
## incentives, state dividends policy and penalties.

const HIST_REAL := 120
const HIST_FICTIONAL := 36


## Monthly equivalent of a compound annual rate (section 23): never r / 12.
static func monthly_rate(annual: float) -> float:
	return pow(1.0 + maxf(annual, -0.99), 1.0 / 12.0) - 1.0


## Effective corporate tax of a company: statutory rate of its headquarters
## with typical deductions (x0.8), bounded.
static func effective_tax(hq: CountryState) -> float:
	return clampf(float(hq.tax_rates.get("corporate", 0.25)) * 0.8, 0.05, 0.4)


# --- Access ------------------------------------------------------------------------------------
static func ensure(w: WorldState) -> Dictionary:
	if w == null:
		return {}
	if not w.globals.has("biz") and w.globals.has("market"):
		init_world(w)
	return w.globals.get("biz", {})


static func companies(w: WorldState) -> Dictionary:
	return ensure(w).get("companies", {})


static func company(w: WorldState, id: String) -> Dictionary:
	return companies(w).get(id, {})


## Companies headquartered in a country (or operating there when `operating`).
static func of_country(w: WorldState, cid: String, operating: bool = false) -> Array:
	var out: Array = []
	var cs := companies(w)
	for id in ensure(w).get("order", []):
		var co: Dictionary = cs[id]
		if co["country"] == cid:
			out.append(co)
		elif operating:
			for op in co["ops"]:
				if op[0] == cid:
					out.append(co)
					break
	return out


## Deterministic random stream for business decisions, independent of the
## world's main RNG (existing systems keep exactly the same sequence).
static func rng_for(w: WorldState, tag: String) -> SimRng:
	var d := SimCalendar.date_of(w.day_index)
	return SimRng.new(absi(("%d|%s|%d|%d" % [w.seed_value, tag, int(d["year"]), int(d["month"])]).hash()) + 1)


# --- Setup -------------------------------------------------------------------------------------
static func init_world(w: WorldState) -> void:
	var biz := {"companies": {}, "order": [], "proposals": [], "incentives": [], "next_proposal": 1,
		"log": [], "started_day": w.day_index, "country_flows": {}}
	w.globals["biz"] = biz
	var recs: Array = []
	for rec in BusinessCatalog.real_companies():
		recs.append(rec)
	for cid in w.country_order:
		recs.append_array(BusinessCatalog.make_fictional(w, cid))
	for rec in recs:
		var co := _init_company(w, rec)
		if not co.is_empty():
			biz["companies"][co["id"]] = co
			biz["order"].append(co["id"])
	MarketEngine.init_world(w)


## Company borrowing rate. A rising stock market makes funding slightly
## cheaper (6.8): lagged through market_confidence_adj, at most ±0.5 pp.
static func _rate(w: WorldState, hq: CountryState) -> float:
	return 0.5 * hq.policy_rate + 0.5 * float(w.world.get("interest_rate", 0.04)) + 0.5 * hq.risk_premium + 0.015 \
		- 0.1 * hq.market_confidence_adj


static func _init_company(w: WorldState, rec: Dictionary) -> Dictionary:
	var hq := w.country(str(rec["country"]))
	if hq == null:
		return {}
	var sid := str(rec["sector"])
	var sp := BusinessCatalog.sector(sid)
	var model := str(sp.get("model", "industrial"))
	var rev := maxf(float(rec["rev"]), 0.01)
	var ni := float(rec["ni"])
	var ops: Array = []
	for op in rec["ops"]:
		var cid := str(op[0])
		if w.country(cid) == null:
			continue
		var drv := BusinessCatalog.driver_kind(w, cid, str(op[1]))
		ops.append([cid, drv, float(op[2]), maxf(BusinessCatalog.driver_value(w, cid, drv), 1e-9)])
	if ops.is_empty():
		ops.append([hq.id, "gdp", 1.0, maxf(BusinessCatalog.driver_value(w, hq.id, "gdp"), 1e-9)])
	var tax_rate := effective_tax(hq)
	var rate := _rate(w, hq)
	var co := {
		"id": str(rec["id"]), "name": str(rec["name"]), "kind": str(rec.get("kind", "fictional")),
		"country": hq.id, "sector": sid, "subsector": str(rec.get("subsector", "")), "model": model,
		"ownership": str(rec.get("ownership", "private")), "state_share": float(rec.get("state_share", 0.0)),
		"base_state_share": float(rec.get("state_share", 0.0)),
		"listed": bool(rec.get("listed", false)), "ticker": str(rec.get("ticker", "")), "exchange": str(rec.get("exchange", "")),
		"fy": str(rec.get("fy", "")), "mcap0": float(rec["mcap"]) if rec.get("mcap") != null else 0.0, "note": str(rec.get("note", "")), "prov": rec.get("prov", {}),
		"ops": ops, "status": "active", "goal": "profit", "share": 1.0, "momentum": float(rec.get("momentum", 0.0)),
		"base_rev": rev, "rev": rev, "prev_rev": rev, "ni": ni, "ebit": 0.0, "ebitda": 0.0, "va": 0.0,
		"equity": float(rec["equity"]), "cash": maxf(float(rec.get("cash", 0.0)), 0.0), "debt": maxf(float(rec.get("debt", 0.0)), 0.0),
		"employees": maxf(float(rec["emp_k"]), 0.05), "base_employees": maxf(float(rec["emp_k"]), 0.05),
		"tax_rate": tax_rate, "spread": 0.0, "payout": float(sp.get("payout", 0.3)), "base_payout": float(sp.get("payout", 0.3)),
		"rd_rate": clampf(float(rec.get("rd", 0.0)) / rev, 0.0, 0.3), "automation": 0.0, "wage_mult": 1.0,
		"confidence": 0.5, "distress": 0.0, "distress_months": 0, "calm_months": 0, "neg_fcf": 0,
		"base_usd": BusinessCatalog.usd_price(hq), "demand_idx": 1.0, "util": 0.88,
		"decisions": [], "plants": [], "fdi_done": 0, "scenario": false,
		"hist": {"rev": [], "ni": [], "emp": [], "d": []},
	}
	if model == "bank":
		_calibrate_bank(co, rec, rate)
	else:
		_calibrate_industrial(co, rec, sp, rate, float(w.world.get("interest_rate", 0.04)))
	co["base_div"] = float(co["payout"]) * maxf(ni, 0.0)
	return co


static func _calibrate_industrial(co: Dictionary, rec: Dictionary, sp: Dictionary, rate: float, world_rate: float) -> void:
	var rev: float = co["base_rev"]
	var ni: float = co["ni"]
	var dep_rate := float(sp.get("dep", 0.08))
	var capex := maxf(float(rec.get("capex", rev * 0.05)), 0.0)
	var fixed := clampf(capex / (dep_rate + 0.03), rev * 0.05, rev / maxf(float(sp.get("turnover", 1.0)), 0.1))
	var wc := rev * float(sp.get("wc", 0.1))
	var dep := dep_rate * fixed
	var fin_exp := float(co["debt"]) * rate
	var fin_inc := float(co["cash"]) * maxf(world_rate - 0.01, 0.0)
	var tax: float = co["tax_rate"]
	var pbt := ni / (1.0 - tax) if ni > 0.0 else ni
	var ebit := pbt + fin_exp - fin_inc
	var rd := float(co["rd_rate"]) * rev
	var costs := rev - ebit - dep - rd
	costs = maxf(costs, rev * 0.05)  # extreme margins: keep some operating costs
	var labour := costs * float(sp.get("labour", 0.3))
	var rest := costs - labour
	co["fixed"] = fixed
	co["dep_rate"] = dep_rate
	co["wc"] = wc
	co["wc_ratio"] = float(sp.get("wc", 0.1))
	co["mat_ratio"] = rest * 0.75 / rev
	co["base_overhead"] = rest * 0.25
	co["base_wage"] = labour / maxf(float(co["employees"]), 0.01)   # USD bn per thousand employees per year
	co["productivity"] = rev / maxf(float(co["employees"]), 0.01)
	co["capacity"] = rev * 1.12
	co["cap_per_fixed"] = rev * 1.12 / maxf(fixed, 1e-6)
	co["growth_capex"] = maxf(capex - dep, 0.0)
	co["other_liab"] = fixed + wc + float(co["cash"]) - float(co["equity"]) - float(co["debt"])
	co["base_capacity"] = co["capacity"]


static func _calibrate_bank(co: Dictionary, rec: Dictionary, rate: float) -> void:
	var rev: float = co["base_rev"]
	var ni: float = co["ni"]
	var assets := maxf(float(rec.get("assets", rev * 12.0)), rev)
	var loans := clampf(float(rec.get("loans", assets * 0.5)), assets * 0.2, assets * 0.8)
	var tax: float = co["tax_rate"]
	var pbt := ni / (1.0 - tax) if ni > 0.0 else ni
	var fees := rev * 0.25
	var nii := rev - fees
	var cor := 0.02
	var prov := loans * cor
	var opex := rev - prov - pbt
	if opex < rev * 0.25:
		prov = maxf(rev - pbt - rev * 0.25, 0.0)
		cor = prov / loans
		opex = rev - prov - pbt
	co["assets"] = assets
	co["loans"] = loans
	co["loan_share"] = loans / assets
	co["deposits"] = clampf(float(rec.get("deposits", assets * 0.6)), 0.0, assets - float(co["equity"]))
	co["nim"] = nii / loans
	co["base_nim"] = nii / loans
	co["fee_ratio"] = fees / assets
	co["base_cor"] = cor
	co["base_opex"] = opex
	co["base_rate"] = rate
	co["fixed"] = assets * 0.01
	co["dep_rate"] = 0.1
	co["productivity"] = rev / maxf(float(co["employees"]), 0.01)
	co["capacity"] = rev * 10.0
	co["capital_ratio"] = float(co["equity"]) / maxf(loans * 0.8 + (assets - loans) * 0.2, 1e-6)


# --- Monthly step ------------------------------------------------------------------------------
static func step_month(w: WorldState) -> Array:
	var biz := ensure(w)
	if biz.is_empty():
		return []
	var notes: Array = []
	var rng := rng_for(w, "biz")
	InvestmentClimate.begin_batch()
	var cs: Dictionary = biz["companies"]
	for id in biz["order"]:
		var co: Dictionary = cs[id]
		if co["status"] == "bankrupt":
			continue
		var hq := w.country(co["country"])
		# The headquarters' current corporate tax (it used to be frozen at
		# creation, so tax changes never reached company results).
		co["tax_rate"] = effective_tax(hq)
		match str(co["model"]):
			"bank":
				_step_bank(w, co, hq)
			"insurance":
				_step_insurance(w, co, hq, rng)
			_:
				_step_industrial(w, co, hq)
		_step_plants(w, co)
		notes.append_array(_distress(w, co, hq, rng))
		_record(co)
	notes.append_array(_entries(w))
	notes.append_array(FdiService.step_month(w, rng))
	InvestmentClimate.end_batch()
	apply_country_flows(w)
	return notes


const ENTRY_DELAY_DAYS := 730
const ENTRY_SCALE := 0.5

## Firm entry: two years after a fictional company fails, a new fictional
## company enters the same country and sector (smaller, freshly calibrated to
## the country's current economy). Without it the company universe only
## shrank (about 20% in 25 years in long runs). Real companies are never
## replaced or renamed.
static func _entries(w: WorldState) -> Array:
	var biz := ensure(w)
	var notes: Array = []
	var cs: Dictionary = biz["companies"]
	var new_ids: Array = []
	for id in biz["order"]:
		var co: Dictionary = cs[id]
		if co["status"] != "bankrupt" or str(co["kind"]) != "fictional" or co.has("successor"):
			continue
		if not co.has("bankrupt_day"):
			co["bankrupt_day"] = w.day_index  # failed before this rule existed
		if w.day_index - int(co["bankrupt_day"]) < ENTRY_DELAY_DAYS:
			continue
		var cid := str(co["country"])
		var c := w.country(cid)
		var sid := str(co["sector"])
		var sz := BusinessCatalog.sector_size(w, cid, sid)
		var gen := int(co.get("generation", 1)) + 1
		co["successor"] = ""
		if c == null or c.sectors.is_empty() or float(sz["size"]) <= 0.05:
			continue
		var listed_market := c.gdp_usd_bn() >= 150.0 and c.income_group != "LIC"
		var rec := BusinessCatalog.fictional_record(w, cid, sid, str(sz["driver"]), float(sz["size"]) * ENTRY_SCALE, 100 + gen, listed_market)
		rec["id"] = "f_%s_%s_g%d" % [cid.to_lower(), sid, gen]
		if cs.has(rec["id"]):
			continue
		var nco := _init_company(w, rec)
		if nco.is_empty():
			continue
		nco["generation"] = gen
		nco["predecessor"] = id
		co["successor"] = nco["id"]
		cs[nco["id"]] = nco
		new_ids.append(nco["id"])
		MarketEngine.list_company(w, nco)
		DomainEvents.emit_w(w, "company_operations_changed", {"company": str(nco["id"]), "country": cid, "change": "entered"})
		if cid == w.player_id:
			notes.append(_note("biz.entered", nco, "info"))
	biz["order"].append_array(new_ids)
	return notes


## Mid-month (day 15): decisions of a third of the companies, so every
## company decides once a quarter (staggered; split from the monthly step to
## keep each simulated day light on phones).
static func step_decisions(w: WorldState) -> Array:
	var biz := ensure(w)
	if biz.is_empty():
		return []
	var notes: Array = []
	var rng := rng_for(w, "decide")
	var month := int(SimCalendar.date_of(w.day_index)["month"])
	var cs: Dictionary = biz["companies"]
	InvestmentClimate.begin_batch()
	for i in biz["order"].size():
		if (i + month) % 3 != 0:
			continue
		var co: Dictionary = cs[biz["order"][i]]
		if co["status"] == "bankrupt":
			continue
		notes.append_array(BusinessDecisionEngine.decide(w, co, rng))
	InvestmentClimate.end_batch()
	return notes


static func _demand(w: WorldState, co: Dictionary) -> float:
	var d := 0.0
	for op in co["ops"]:
		d += float(op[2]) * BusinessCatalog.driver_value(w, op[0], op[1]) / maxf(float(op[3]), 1e-9)
	return d


static func _step_industrial(w: WorldState, co: Dictionary, hq: CountryState) -> void:
	var d := _demand(w, co)
	co["demand_idx"] = d
	co["share"] = float(co["share"]) * (1.0 + monthly_rate(float(co["momentum"])))
	co["momentum"] = float(co["momentum"]) * 0.985
	var price_f := 0.97 if co["goal"] == "social" else 1.0
	var demand_rev := float(co["base_rev"]) * d * float(co["share"]) * price_f
	# Capacity follows fixed assets with a lag (plants take time to build).
	var target_cap := float(co["fixed"]) * float(co["cap_per_fixed"])
	co["capacity"] = float(co["capacity"]) + (target_cap - float(co["capacity"])) * 0.05
	var cap := maxf(float(co["capacity"]), 1e-6)
	var rev := minf(demand_rev, cap * 0.97)
	co["util"] = rev / cap
	var usd_idx := BusinessCatalog.usd_price(hq) / maxf(float(co["base_usd"]), 1e-9)
	var en: Dictionary = hq.sectors.get("energy", {})
	var energy_idx := float(en.get("cost", 75.0)) / maxf(float(en.get("base_cost", en.get("cost", 75.0))), 1e-6)
	var sp := BusinessCatalog.sector(co["sector"])
	var materials := float(co["mat_ratio"]) * rev * (1.0 + 0.3 * float(sp.get("energy_dep", 0.2)) * (energy_idx - 1.0))
	var wage := float(co["base_wage"]) * usd_idx * float(co["wage_mult"])
	var labour := float(co["employees"]) * wage
	var overhead := float(co["base_overhead"]) * usd_idx * sqrt(cap / maxf(float(co["base_capacity"]), 1e-6))
	var rd := float(co["rd_rate"]) * rev
	var dep := float(co["dep_rate"]) * float(co["fixed"])
	var ebit := rev - materials - labour - overhead - rd - dep
	var rate := _rate(w, hq) + float(co["spread"])
	var fin_exp := float(co["debt"]) * rate
	var fin_inc := float(co["cash"]) * maxf(float(w.world.get("interest_rate", 0.04)) - 0.01, 0.0)
	var pbt := ebit - fin_exp + fin_inc
	var tax := maxf(pbt, 0.0) * float(co["tax_rate"])
	var ni := pbt - tax
	co["rev"] = rev
	co["ebit"] = ebit
	co["ebitda"] = ebit + dep
	co["ni"] = ni
	co["fin_exp"] = fin_exp
	co["tax_paid"] = tax
	co["costs"] = materials + labour + overhead + rd
	co["va"] = rev - materials
	co["wage"] = wage
	# Monthly cash flow.
	var m := 1.0 / 12.0
	var capex := (dep + float(co["growth_capex"])) * m
	var dwc := float(co["wc_ratio"]) * rev - float(co["wc"])
	var min_cash := rev * 0.04
	var div := 0.0
	if ni > 0.0 and float(co["cash"]) > min_cash:
		div = float(co["payout"]) * ni * m
	var cash := float(co["cash"]) + ni * m + dep * m - capex - dwc - div
	co["fixed"] = float(co["fixed"]) + capex - dep * m
	co["wc"] = float(co["wc"]) + dwc
	co["equity"] = float(co["equity"]) + ni * m - div
	co["div"] = div * 12.0
	co["fcf"] = (ni + dep) * m - capex - dwc
	co["neg_fcf"] = int(co["neg_fcf"]) + 1 if float(co["fcf"]) < 0.0 else 0
	# Financing: borrow within limits, otherwise cut investment and dividends.
	if cash < min_cash:
		var need := min_cash * 1.5 - cash
		var limit := 4.0 * maxf(float(co["ebitda"]), 0.0) + 0.3 * float(co["fixed"])
		if float(co["debt"]) + need <= limit and hq.risk_premium < 0.12:
			co["debt"] = float(co["debt"]) + need
			cash += need
		else:
			co["growth_capex"] = 0.0
			co["payout"] = 0.0
	elif cash > min_cash * 4.0 and float(co["debt"]) > 2.5 * maxf(float(co["ebitda"]), 0.0):
		var repay := minf(cash - min_cash * 2.0, float(co["debt"]) * 0.02)
		co["debt"] = float(co["debt"]) - repay
		cash -= repay
	co["cash"] = cash
	settle_cash(co, min_cash)
	_labour(w, co, hq, rev)


## Section 23: cash is a stock and never goes below zero. A shortfall the
## company cannot finance becomes arrears to suppliers (a liability inside
## other_liab, so the balance sheet still balances and no money is created);
## arrears are paid first when cash is available again. Distress uses them.
static func settle_cash(co: Dictionary, min_cash: float = 0.0) -> void:
	var cash := float(co["cash"])
	var arrears := float(co.get("arrears", 0.0))
	if cash < 0.0:
		co["arrears"] = arrears - cash
		co["other_liab"] = float(co["other_liab"]) - cash
		co["cash"] = 0.0
	elif arrears > 0.0 and cash > min_cash:
		var pay := minf(arrears, cash - min_cash)
		co["arrears"] = arrears - pay
		co["other_liab"] = float(co["other_liab"]) - pay
		co["cash"] = cash - pay


## Workforce follows production needs, limited by labour availability;
## productivity grows with R&D and automation.
static func _labour(w: WorldState, co: Dictionary, hq: CountryState, rev: float) -> void:
	co["productivity"] = float(co["productivity"]) * (1.0 + monthly_rate(0.008 + float(co["rd_rate"]) * 0.1))
	var usd_idx := BusinessCatalog.usd_price(hq) / maxf(float(co["base_usd"]), 1e-9)
	var need := rev / maxf(float(co["productivity"]) * usd_idx, 1e-6) * (1.0 - float(co["automation"]))
	if co["goal"] == "social":
		need *= 1.05
	var emp: float = co["employees"]
	var avail := clampf((hq.unemployment - 0.6 * hq.natural_unemployment) / maxf(0.4 * hq.natural_unemployment, 1e-4), 0.2, 1.0)
	if need > emp:
		emp += minf(need - emp, emp * 0.02 * avail)
	elif need < emp * 0.95:
		emp -= minf(emp - need, emp * 0.015)
	co["employees"] = maxf(emp, 0.01)


static func _step_bank(w: WorldState, co: Dictionary, hq: CountryState) -> void:
	var d := _demand(w, co)
	var prev_d := float(co["demand_idx"])
	co["demand_idx"] = d
	var real_rate := hq.policy_rate - hq.inflation_expected
	var credit := clampf(1.0 + 0.5 * (hq.confidence_business - 0.5) - 1.5 * maxf(0.0, real_rate - 0.04), 0.8, 1.2)
	co["loans"] = float(co["loans"]) * (d / maxf(prev_d, 1e-9)) * pow(credit, 1.0 / 12.0)
	co["assets"] = float(co["loans"]) / maxf(float(co["loan_share"]), 0.05)
	var rate := _rate(w, hq)
	co["nim"] = maxf(float(co["base_nim"]) + 0.1 * (rate - float(co["base_rate"])), 0.005)
	var nii := float(co["loans"]) * float(co["nim"])
	var fees := float(co["fee_ratio"]) * float(co["assets"])
	var cor := float(co["base_cor"]) * (1.0 + 8.0 * maxf(0.0, hq.unemployment - hq.reference_unemployment)
		+ 4.0 * maxf(0.0, -hq.output_gap) + 2.0 * maxf(0.0, rate - float(co["base_rate"])) + (1.5 if hq.in_default else 0.0))
	var prov := float(co["loans"]) * cor
	var usd_idx := BusinessCatalog.usd_price(hq) / maxf(float(co["base_usd"]), 1e-9)
	var opex := float(co["base_opex"]) * usd_idx * sqrt(float(co["assets"]) / maxf(float(co["loans"]) / float(co["loan_share"]), 1e-9))
	var pbt := nii + fees - prov - opex
	var tax := maxf(pbt, 0.0) * float(co["tax_rate"])
	var ni := pbt - tax
	co["rev"] = nii + fees
	co["ebit"] = pbt
	co["ebitda"] = pbt
	co["ni"] = ni
	co["provisions"] = prov
	co["va"] = nii + fees - opex * 0.4
	co["tax_paid"] = tax
	var m := 1.0 / 12.0
	var div := float(co["payout"]) * maxf(ni, 0.0) * m if float(co.get("capital_ratio", 0.1)) > 0.09 else 0.0
	co["equity"] = float(co["equity"]) + ni * m - div
	co["div"] = div * 12.0
	co["deposits"] = minf(float(co["deposits"]) * (d / maxf(prev_d, 1e-9)), float(co["assets"]) - float(co["equity"]))
	co["capital_ratio"] = float(co["equity"]) / maxf(float(co["loans"]) * 0.8 + (float(co["assets"]) - float(co["loans"])) * 0.2, 1e-6)
	co["fcf"] = ni * m - div
	var target := float(co["rev"]) / maxf(float(co["productivity"]) * usd_idx, 1e-6)
	co["employees"] = maxf(float(co["employees"]) + (target - float(co["employees"])) * 0.01, 0.01)


## Insurance: premiums follow nominal demand, claims rise with shocks,
## the float earns interest.
static func _step_insurance(w: WorldState, co: Dictionary, hq: CountryState, rng: SimRng) -> void:
	var d := _demand(w, co)
	co["demand_idx"] = d
	var premiums := float(co["base_rev"]) * d
	var claims_ratio := clampf(0.62 + 4.0 * hq.supply_shock + 0.5 * maxf(0.0, hq.inflation - hq.inflation_target) + rng.normal(0.02), 0.4, 1.2)
	var invest := premiums * 1.5 * maxf(hq.policy_rate - 0.005, 0.0)
	var usd_idx := BusinessCatalog.usd_price(hq) / maxf(float(co["base_usd"]), 1e-9)
	var expenses := float(co["base_rev"]) * 0.25 * usd_idx
	var pbt := premiums * (1.0 - claims_ratio) + invest - expenses
	var tax := maxf(pbt, 0.0) * float(co["tax_rate"])
	var ni := pbt - tax
	co["rev"] = premiums
	co["ni"] = ni
	co["ebit"] = pbt
	co["ebitda"] = pbt
	co["va"] = premiums * (1.0 - claims_ratio) + invest
	co["tax_paid"] = tax
	var m := 1.0 / 12.0
	var div := float(co["payout"]) * maxf(ni, 0.0) * m
	co["equity"] = float(co["equity"]) + ni * m - div
	co["cash"] = float(co["cash"]) + ni * m - div
	co["div"] = div * 12.0
	co["fcf"] = ni * m - div
	settle_cash(co)


## Plants under construction (own expansion or FDI): when complete they add
## capacity to the company and an operation in that country.
static func _step_plants(w: WorldState, co: Dictionary) -> void:
	if co["plants"].is_empty():
		return
	var keep: Array = []
	for p in co["plants"]:
		# The investment is paid during construction, from cash or new debt
		# (it becomes fixed assets: the balance sheet stays consistent).
		var spend := float(p["invest"]) / maxf(float(p["months_total"]), 1.0)
		var from_cash := minf(spend, maxf(float(co["cash"]) - float(co["rev"]) * 0.04, 0.0))
		co["cash"] = float(co["cash"]) - from_cash
		co["debt"] = float(co["debt"]) + (spend - from_cash)
		co["fixed"] = float(co.get("fixed", 0.0)) + spend
		p["months_left"] = int(p["months_left"]) - 1
		if int(p["months_left"]) > 0:
			keep.append(p)
			continue
		var add_rev := float(p["cap_add"]) * 0.85
		var found := false
		for op in co["ops"]:
			if op[0] == p["country"] and op[1] == p["driver"]:
				op[2] = float(op[2]) + add_rev / maxf(float(co["base_rev"]) * float(co["demand_idx"]), 1e-6)
				found = true
		if not found:
			var share := add_rev / maxf(float(co["base_rev"]) * maxf(float(co["demand_idx"]), 0.1), 1e-6)
			co["ops"].append([p["country"], p["driver"], share, maxf(BusinessCatalog.driver_value(w, p["country"], p["driver"]), 1e-9)])
		co["fdi_done"] = int(co["fdi_done"]) + 1
		DomainEvents.emit_w(w, "company_operations_changed", {"company": str(co["id"]), "country": str(p["country"]), "change": "plant_opened"})
	co["plants"] = keep


# --- Distress, restructuring and bankruptcy (5.13) ---------------------------------------------
static func distress_score(co: Dictionary, hq: CountryState) -> float:
	if co["model"] == "bank":
		return clampf((0.1 - float(co.get("capital_ratio", 0.1))) / 0.05, 0.0, 1.0)
	var costs_m := maxf(float(co.get("costs", co["rev"])) / 12.0, 1e-6)
	var liquidity := clampf(1.0 - float(co["cash"]) / (costs_m * 3.0), 0.0, 1.0)
	var ebitda := float(co["ebitda"])
	var lev := 1.0 if ebitda <= 0.0 else clampf((float(co["debt"]) / ebitda - 3.0) / 5.0, 0.0, 1.0)
	var cov := 1.0
	if float(co.get("fin_exp", 0.0)) > 1e-6:
		cov = clampf((2.0 - float(co["ebit"]) / float(co["fin_exp"])) / 2.0, 0.0, 1.0)
	elif float(co["ebit"]) > 0.0:
		cov = 0.0
	var fcf := clampf(float(co["neg_fcf"]) / 12.0, 0.0, 1.0)
	var hist: Array = co["hist"]["d"]
	var drop := 0.0
	if hist.size() >= 12:
		var old := float(hist[hist.size() - 12])
		drop = clampf((old - float(co["demand_idx"])) / maxf(old, 1e-6) * 3.0, 0.0, 1.0)
	var refi := clampf(hq.risk_premium * 5.0, 0.0, 1.0)
	return 0.25 * liquidity + 0.2 * lev + 0.2 * cov + 0.15 * fcf + 0.1 * drop + 0.1 * refi


static func _distress(w: WorldState, co: Dictionary, hq: CountryState, rng: SimRng) -> Array:
	var notes: Array = []
	var s := distress_score(co, hq)
	co["distress"] = float(co["distress"]) + (s - float(co["distress"])) * 0.3
	var dv: float = co["distress"]
	var important: bool = co["country"] == w.player_id or co["kind"] == "real"
	match str(co["status"]):
		"active":
			co["distress_months"] = int(co["distress_months"]) + 1 if dv > 0.6 else 0
			if int(co["distress_months"]) >= 3:
				co["status"] = "restructuring"
				co["growth_capex"] = 0.0
				co["payout"] = 0.0
				co["spread"] = maxf(float(co["spread"]) - 0.01, 0.0)   # debt renegotiated
				co["calm_months"] = 0
				co["scenario"] = co["kind"] == "real"
				if important:
					notes.append(_note("biz.restructuring", co, "warn"))
		"restructuring":
			co["employees"] = float(co["employees"]) * (0.985 if float(co["util"]) < 0.75 else 1.0)
			# New investors when the business still makes operating cash.
			if float(co["ebitda"]) > 0.0 and float(co["cash"]) < float(co["rev"]) * 0.03 and rng.chance(0.15 * (1.0 + 4.0 * hq.market_confidence_adj)):
				var amount := float(co["rev"]) * 0.08
				co["cash"] = float(co["cash"]) + amount
				co["equity"] = float(co["equity"]) + amount
				MarketEngine.issue_equity(w, co, amount)
				if important:
					notes.append(_note("biz.recapitalized", co, "info", {"amount": amount}))
			co["calm_months"] = int(co["calm_months"]) + 1 if dv < 0.35 else 0
			if int(co["calm_months"]) >= 3:
				co["status"] = "active"
				co["payout"] = float(co["base_payout"]) * 0.5
				co["distress_months"] = 0
				if important:
					notes.append(_note("biz.recovered", co, "good"))
			elif dv > 0.85 and float(co.get("arrears", 0.0)) > 0.0:
				co["distress_months"] = int(co["distress_months"]) + 1
				if int(co["distress_months"]) >= 9:
					notes.append_array(_bankruptcy(w, co, hq))
	return notes


## A company that cannot be saved closes: its plants close (industry
## capacity), the jobs are lost (unemployment), its shares are delisted.
## State companies are rescued by AI governments; the player is asked.
static func _bankruptcy(w: WorldState, co: Dictionary, hq: CountryState) -> Array:
	if float(co["state_share"]) >= 0.5:
		if hq.id == w.player_id:
			if not FdiService.has_rescue_request(w, co["id"]):
				FdiService.add_rescue_request(w, co)
			return []
		var need := float(co["rev"]) * 0.1 - float(co["cash"])
		hq.debt += need * hq.fx
		co["cash"] = float(co["cash"]) + need
		co["equity"] = float(co["equity"]) + need
		co["distress_months"] = 0
		return []
	co["status"] = "bankrupt"
	co["bankrupt_day"] = w.day_index
	co["scenario"] = co["kind"] == "real"
	DomainEvents.emit_w(w, "company_operations_changed", {"company": str(co["id"]), "country": hq.id, "change": "bankrupt"})
	var jobs := float(co["employees"])
	for op in co["ops"]:
		var c := w.country(op[0])
		if c == null:
			continue
		var share := float(op[2]) / maxf(_total_share(co), 1e-9)
		if str(op[1]).begins_with("industry:") and not c.sectors.is_empty():
			var iid := str(op[1]).substr(9)
			var s: Dictionary = c.sectors["industry"].get(iid, {})
			if not s.is_empty():
				var company_out := float(co["rev"]) * share / maxf(BusinessCatalog.usd_price(c), 1e-9)
				IndustryEngine.decommission(c, iid, clampf(company_out / maxf(float(s["cap"]), 1e-9), 0.0, 0.5))
		labour_shock(c, jobs * share)
	co["rev"] = 0.0
	co["employees"] = 0.0
	MarketEngine.delist(w, co)
	return [_note("biz.bankrupt", co, "bad")]


static func _total_share(co: Dictionary) -> float:
	var t := 0.0
	for op in co["ops"]:
		t += float(op[2])
	return t


## Direct, one-off effect of a mass layoff on unemployment (thousand jobs).
## The macro labour model then pulls unemployment back toward its own
## equilibrium, as it does after any shock.
static func labour_shock(c: CountryState, jobs_k: float) -> void:
	var lf := c.population * clampf(1.0 - c.share_young - c.share_old, 0.3, 0.8) * 0.65 / 1000.0
	if lf > 0.0:
		c.unemployment = clampf(c.unemployment + clampf(jobs_k / lf, -0.02, 0.02), 0.01, 0.5)


static func _record(co: Dictionary) -> void:
	var cap := HIST_REAL if co["kind"] == "real" else HIST_FICTIONAL
	var h: Dictionary = co["hist"]
	for pair in [["rev", co["rev"]], ["ni", co["ni"]], ["emp", co["employees"]], ["d", co["demand_idx"]]]:
		var arr: Array = h[pair[0]]
		arr.append(float(pair[1]))
		while arr.size() > cap:
			arr.pop_front()
	co["prev_rev"] = co["rev"]


static func _note(key: String, co: Dictionary, sev: String, args: Dictionary = {}) -> Dictionary:
	var a := args.duplicate()
	a["company"] = co["name"]
	a["company_id"] = co["id"]
	a["simulated"] = co["kind"] == "real"
	return {"type": "business", "key": key, "country": co["country"], "severity": sev, "args": a}


# --- Fiscal flows into the country (no double counting) ----------------------------------------
## Annual USD flows that the macro model does not already contain:
##   - tax incentives granted to investment contracts (revenue given up);
##   - the change of state-company dividends decided by the government
##     (the base dividend is already inside non-tax revenue).
## Written to CountryState.business_revenue_ratio (share of nominal GDP).
static func apply_country_flows(w: WorldState) -> void:
	var biz := ensure(w)
	var flows := {}
	for inc in biz.get("incentives", []):
		if int(inc.get("months_left", 0)) > 0 and bool(inc.get("active", false)):
			flows[inc["country"]] = float(flows.get(inc["country"], 0.0)) - float(inc["annual_cost"])
	for id in biz["order"]:
		var co: Dictionary = biz["companies"][id]
		if float(co["state_share"]) > 0.0 and co["status"] != "bankrupt":
			var delta := float(co["state_share"]) * (float(co["payout"]) - float(co["base_payout"])) * maxf(float(co["ni"]), 0.0)
			if absf(delta) > 1e-9:
				flows[co["country"]] = float(flows.get(co["country"], 0.0)) + delta
	biz["country_flows"] = flows
	for cid in w.country_order:
		var c := w.country(cid)
		var usd := float(flows.get(cid, 0.0))
		c.business_revenue_ratio = clampf(usd * c.fx / maxf(c.nominal_gdp(), 1e-6), -0.03, 0.03) if usd != 0.0 else 0.0
	for inc in biz.get("incentives", []):
		if bool(inc.get("active", false)):
			inc["months_left"] = int(inc["months_left"]) - 1


# --- State-owned companies (5.12) --------------------------------------------------------------
## Every action returns {"ok", "fiscal" (USD bn, + revenue / - cost), "key"}.
## Capital movements change the public debt directly (financial operations).
static func can_manage(w: WorldState, co: Dictionary) -> bool:
	return co["country"] == w.player_id and co["status"] != "bankrupt"


static func inject_capital(w: WorldState, id: String, usd_bn: float) -> Dictionary:
	var co := company(w, id)
	if co.is_empty() or not can_manage(w, co) or usd_bn <= 0.0:
		return {"ok": false}
	var c := w.country(co["country"])
	var value := MarketEngine.equity_value(w, co)
	co["cash"] = float(co["cash"]) + usd_bn
	co["equity"] = float(co["equity"]) + usd_bn
	co["state_share"] = (float(co["state_share"]) * value + usd_bn) / maxf(value + usd_bn, 1e-9)
	if co["ownership"] == "private" and float(co["state_share"]) > 0.0:
		co["ownership"] = "mixed"
	MarketEngine.issue_equity(w, co, usd_bn)
	c.debt += usd_bn * c.fx
	if co["status"] == "restructuring":
		co["distress"] = float(co["distress"]) * 0.6
	_log(w, co, "inject", usd_bn)
	return {"ok": true, "fiscal": -usd_bn}


static func set_payout(w: WorldState, id: String, payout: float) -> Dictionary:
	var co := company(w, id)
	if co.is_empty() or not can_manage(w, co) or float(co["state_share"]) <= 0.0:
		return {"ok": false}
	co["payout"] = clampf(payout, 0.0, 1.0)
	_log(w, co, "payout", payout)
	return {"ok": true, "fiscal": float(co["state_share"]) * (float(co["payout"]) - float(co["base_payout"])) * maxf(float(co["ni"]), 0.0)}


static func set_goal(w: WorldState, id: String, goal: String) -> Dictionary:
	var co := company(w, id)
	if co.is_empty() or not can_manage(w, co) or float(co["state_share"]) < 0.5 or not goal in ["profit", "social"]:
		return {"ok": false}
	co["goal"] = goal
	_log(w, co, "goal_" + goal, 0.0)
	return {"ok": true, "fiscal": 0.0}


## Modernisation or expansion paid by the company (its cash or new debt).
static func invest(w: WorldState, id: String, kind: String, usd_bn: float) -> Dictionary:
	var co := company(w, id)
	if co.is_empty() or not can_manage(w, co) or float(co["state_share"]) < 0.5 or usd_bn <= 0.0:
		return {"ok": false}
	var room := float(co["cash"]) + maxf(4.0 * maxf(float(co["ebitda"]), 0.0) - float(co["debt"]), 0.0)
	if usd_bn > room:
		return {"ok": false, "key": "biz.err_no_funds"}
	var from_cash := minf(usd_bn, maxf(float(co["cash"]) - float(co["rev"]) * 0.04, 0.0))
	co["cash"] = float(co["cash"]) - from_cash
	co["debt"] = float(co["debt"]) + (usd_bn - from_cash)
	co["fixed"] = float(co.get("fixed", 0.0)) + usd_bn
	if kind == "modernize":
		co["productivity"] = float(co["productivity"]) * (1.0 + clampf(usd_bn / maxf(float(co["rev"]), 1e-6), 0.0, 0.3) * 0.5)
	_log(w, co, kind, usd_bn)
	return {"ok": true, "fiscal": 0.0}


## Privatisation (share below the current one) or nationalisation (above).
## Price: market value when listed, book value otherwise; nationalisations
## pay a 15% premium. Proceeds reduce the debt, purchases raise it.
static func set_state_share(w: WorldState, id: String, share: float) -> Dictionary:
	var co := company(w, id)
	if co.is_empty() or not can_manage(w, co):
		return {"ok": false}
	var target := clampf(share, 0.0, 1.0)
	var delta := target - float(co["state_share"])
	if absf(delta) < 0.005:
		return {"ok": false}
	var c := w.country(co["country"])
	var value := MarketEngine.equity_value(w, co)
	var amount := absf(delta) * value * (1.15 if delta > 0.0 else 1.0)
	c.debt += (amount if delta > 0.0 else -amount) * c.fx
	co["state_share"] = target
	co["ownership"] = "state" if target >= 0.999 else ("mixed" if target > 0.0 else ("private" if co["ownership"] != "multinational" else co["ownership"]))
	if target <= 0.0:
		co["goal"] = "profit"
		co["payout"] = co["base_payout"]
	_log(w, co, "nationalize" if delta > 0.0 else "privatize", amount)
	return {"ok": true, "fiscal": -amount if delta > 0.0 else amount}


static func _log(w: WorldState, co: Dictionary, action: String, value: float) -> void:
	var biz := ensure(w)
	biz["log"].append({"day": w.day_index, "company": co["id"], "action": action, "value": value})
	while biz["log"].size() > 200:
		biz["log"].pop_front()
	w.add_action_log({"type": "business", "action": action, "company": co["id"], "value": value})


# --- Aggregates for the interface --------------------------------------------------------------
static func overview(w: WorldState, cid: String) -> Dictionary:
	var hq := 0
	var rev := 0.0
	var emp := 0.0
	var va := 0.0
	var invest := 0.0
	var state_n := 0
	for co in of_country(w, cid):
		if co["status"] == "bankrupt":
			continue
		hq += 1
		rev += float(co["rev"])
		emp += float(co["employees"])
		va += float(co["va"])
		invest += float(co.get("growth_capex", 0.0)) + float(co.get("dep_rate", 0.0)) * float(co.get("fixed", 0.0))
		if float(co["state_share"]) >= 0.5:
			state_n += 1
	var c := w.country(cid)
	return {"companies": hq, "revenue": rev, "employees": emp, "va": va, "investment": invest, "state": state_n,
		"va_gdp": va / maxf(c.gdp_usd_bn(), 1e-6) if c != null else 0.0,
		"attractiveness": InvestmentClimate.score(c, w.globals) if c != null else 0.0}


## Value of a balance-sheet identity check (0 = consistent). Used by tests.
static func balance_gap(co: Dictionary) -> float:
	if co["model"] != "industrial" and co["model"] != "finance":
		return 0.0
	var assets := float(co["fixed"]) + float(co["cash"]) + float(co["wc"])
	return assets - (float(co["equity"]) + float(co["debt"]) + float(co["other_liab"]))
