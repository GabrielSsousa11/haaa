class_name MarketEngine
extends RefCounted
## WORLD MARKET (section 6): listed shares, national indices and financial
## events, all derived from the simulation state.
##
## Prices are normalised: every listed share starts at 100 (the real market
## value at the start is kept as "mcap0" and shares = mcap0 / 100). Weekly
## price model (deterministic seeds, never negative):
##   r = deriva + beta*mercado + surpresa_lucro - choque_juros - choque_risco
##       + choque_setorial + kappa*ln(valor_fundamental/preco) + ruido
##   preco = preco_anterior * exp(r)
## Fundamental value: Gordon/DCF on normalised earnings with
## custo_capital = juro_livre + beta*premio + risco_pais and g < custo_capital
## (residual income for banks), anchored to the value at the start:
##   valor_fundamental_t = mcap0 * DCF_t / DCF_0.
## Indices are cap-weighted with a divisor (continuity on entries, exits and
## rebalancing), price and total return versions, base 1000. All indices and
## events are simulated: they are never presented as real market quotes.
##
## The player cannot set prices. The market affects the economy only through
## `CountryState.market_confidence_adj` (lagged one month, bounded ±0.05).

const BASE_PRICE := 100.0
const INDEX_BASE := 1000.0
const MAX_CONSTITUENTS := 30
const MIN_CONSTITUENTS := 3
const KAPPA := 0.04
const ERP := 0.05
const SPLIT_AT := 600.0
const HIST_WEEKS := 260
const REAL_INDEX := {"BRA": "Ibovespa", "USA": "S&P 500", "DEU": "DAX", "JPN": "Nikkei 225", "GBR": "FTSE 100",
	"FRA": "CAC 40", "CHN": "Shanghai Composite", "IND": "Nifty 50", "KOR": "KOSPI"}


static func fin(w: WorldState) -> Dictionary:
	if w == null:
		return {}
	if not w.globals.has("fin"):
		BusinessEngine.ensure(w)
		if not w.globals.has("fin") and w.globals.has("biz"):
			init_world(w)
	return w.globals.get("fin", {})


static func asset(w: WorldState, id: String) -> Dictionary:
	return fin(w).get("assets", {}).get(id, {})


static func index_of(w: WorldState, cid: String) -> Dictionary:
	return fin(w).get("indices", {}).get(cid, {})


# --- Setup -------------------------------------------------------------------------------------
static func init_world(w: WorldState) -> void:
	var f := {"assets": {}, "indices": {}, "events": [], "week": 0, "sector_shock": {}, "world_factor": 0.0, "flags": {}}
	w.globals["fin"] = f
	var biz: Dictionary = w.globals["biz"]
	for id in biz["order"]:
		var co: Dictionary = biz["companies"][id]
		if not bool(co["listed"]):
			continue
		var mcap := float(co.get("mcap0", 0.0))
		if mcap <= 0.0:
			mcap = maxf(float(co["ni"]) * 12.0, float(co["rev"]) * 0.3)
		co["mcap0"] = mcap
		var hq := w.country(co["country"])
		var d0 := dcf(w, co, hq)
		f["assets"][id] = {"id": id, "country": co["country"], "sector": co["sector"], "shares": mcap / BASE_PRICE,
			"price": BASE_PRICE, "prev": BASE_PRICE, "fund": mcap, "dcf0": maxf(d0, 1e-6), "listed": true,
			"exp_e": norm_earnings(co), "surprise": 0.0, "div_ps": 0.0, "splits": 0, "peak": BASE_PRICE,
			"hist": [BASE_PRICE], "rate0": hq.policy_rate, "risk0": hq.risk_premium}
	for cid in w.country_order:
		_build_index(w, cid)
	_build_index(w, "WORLD")


static func norm_earnings(co: Dictionary) -> float:
	# Normalised earnings: current profit blended with the margin of the start
	# (one bad month does not erase a company's value).
	var base_margin := float(co["base_div"]) / maxf(float(co["base_payout"]), 0.05) / maxf(float(co["base_rev"]), 1e-6)
	var trend := float(co["rev"]) * clampf(base_margin, 0.0, 0.4)
	return 0.5 * float(co["ni"]) + 0.5 * trend


static func cost_of_equity(w: WorldState, co: Dictionary, hq: CountryState) -> float:
	var sp := BusinessCatalog.sector(co["sector"])
	var rf := 0.5 * hq.policy_rate + 0.5 * float(w.world.get("interest_rate", 0.04))
	return clampf(rf + float(sp.get("beta", 1.0)) * ERP + hq.risk_premium * 0.7, 0.05, 0.4)


static func growth(co: Dictionary, hq: CountryState, k: float) -> float:
	return clampf(0.5 * hq.potential_growth + 0.02, -0.02, k - 0.03)


## DCF value (USD bn) of a company's equity. Banks: residual income on book.
static func dcf(w: WorldState, co: Dictionary, hq: CountryState) -> float:
	var k := cost_of_equity(w, co, hq)
	var g := growth(co, hq, k)
	var book := maxf(float(co["equity"]), 0.0)
	if co["model"] == "bank" or co["model"] == "insurance":
		var roe := clampf(norm_earnings(co) / maxf(book, 1e-6), -0.2, 0.4)
		return maxf(book + (roe - k) * book / (k - g), 0.2 * book)
	var e := norm_earnings(co)
	var v := maxf(e, 0.0) * (1.0 - g / maxf(k, 1e-6) * 1.5) * (1.0 + g) / (k - g)
	return maxf(v, 0.3 * book + 0.05 * float(co["rev"]))


# --- Equity operations (called by BusinessEngine) -----------------------------------------------
static func equity_value(w: WorldState, co: Dictionary) -> float:
	var a := asset(w, co["id"])
	if not a.is_empty() and bool(a["listed"]):
		return float(a["price"]) * float(a["shares"])
	return maxf(float(co["equity"]), 0.0)


## New shares sold at the market price (capital injections, recapitalisations).
static func issue_equity(w: WorldState, co: Dictionary, usd_bn: float) -> void:
	var a := asset(w, co["id"])
	if a.is_empty() or not bool(a["listed"]) or usd_bn <= 0.0:
		return
	var p := maxf(float(a["price"]), 0.01)
	a["shares"] = float(a["shares"]) + usd_bn / p
	# The fundamental anchor grows with the new capital (no dilution gain/loss).
	co["mcap0"] = float(co["mcap0"]) * (float(a["fund"]) + usd_bn) / maxf(float(a["fund"]), 1e-6)
	a["fund"] = float(a["fund"]) + usd_bn


static func delist(w: WorldState, co: Dictionary) -> void:
	var a := asset(w, co["id"])
	if a.is_empty() or not bool(a["listed"]):
		return
	a["price"] = maxf(float(a["price"]) * 0.03, 0.01)
	a["listed"] = false
	co["listed"] = false
	for key in [co["country"], "WORLD"]:
		var ix := index_of(w, key)
		if not ix.is_empty() and a["id"] in ix["members"]:
			# Removed at its last price: the divisor keeps the index continuous.
			_rebalance(w, ix, key, [a["id"]])


# --- Indices -----------------------------------------------------------------------------------
static func _eligible(w: WorldState, key: String, exclude: Array = []) -> Array:
	var out: Array = []
	for id in fin(w)["assets"]:
		var a: Dictionary = fin(w)["assets"][id]
		if bool(a["listed"]) and (key == "WORLD" or a["country"] == key) and not id in exclude:
			out.append(a)
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		return float(x["price"]) * float(x["shares"]) > float(y["price"]) * float(y["shares"]))
	return out.slice(0, MAX_CONSTITUENTS if key != "WORLD" else 100)


static func _cap(w: WorldState, members: Array) -> float:
	var t := 0.0
	for id in members:
		var a := asset(w, id)
		if not a.is_empty():
			t += float(a["price"]) * float(a["shares"])
	return t


static func _build_index(w: WorldState, key: String) -> void:
	var el := _eligible(w, key)
	if el.size() < MIN_CONSTITUENTS:
		return
	var members: Array = []
	for a in el:
		members.append(a["id"])
	var cap := _cap(w, members)
	fin(w)["indices"][key] = {"id": key, "members": members, "divisor": cap / INDEX_BASE, "value": INDEX_BASE,
		"tr": INDEX_BASE, "peak": INDEX_BASE, "hist": [INDEX_BASE], "tr_hist": [INDEX_BASE],
		"ref": REAL_INDEX.get(key, ""), "fund_ratio": 1.0, "state": "normal"}


## New constituents at the current level: the divisor changes so that the
## index value is the same just before and just after the change.
static func _rebalance(w: WorldState, ix: Dictionary, key: String, exclude: Array = []) -> void:
	var before := float(ix["value"])
	var members: Array = []
	for a in _eligible(w, key, exclude):
		members.append(a["id"])
	if members.size() < MIN_CONSTITUENTS:
		ix["members"] = members
		ix["inactive"] = true
		return
	ix["members"] = members
	ix["inactive"] = false
	ix["divisor"] = _cap(w, members) / maxf(before, 1e-9)


static func index_name_key(key: String) -> String:
	return "market.index_world" if key == "WORLD" else "market.index_country"


# --- Monthly: fundamentals and earnings surprises -----------------------------------------------
static func step_month(w: WorldState) -> Array:
	var f := fin(w)
	if f.is_empty():
		return []
	for id in f["assets"]:
		var a: Dictionary = f["assets"][id]
		if not bool(a["listed"]):
			continue
		var co := BusinessEngine.company(w, id)
		var hq := w.country(co["country"])
		var d := dcf(w, co, hq)
		var anchor := float(co["mcap0"]) * d / float(a["dcf0"])
		a["fund"] = maxf(anchor, 1e-4)
		var e := norm_earnings(co)
		var exp_e := float(a["exp_e"])
		# Surprise against what was expected a month ago; spread over the next weeks.
		a["surprise"] = clampf((e - exp_e) / maxf(absf(exp_e), float(co["rev"]) * 0.02), -0.3, 0.3) * 0.25
		a["exp_e"] = exp_e + (e - exp_e) * 0.5
		a["div_ps"] = float(co.get("div", 0.0)) / 12.0 / maxf(float(a["shares"]), 1e-9)
	# Lagged, bounded effect on confidence: last month's 6-month index change.
	for cid in w.country_order:
		var c := w.country(cid)
		var ix := index_of(w, cid)
		if ix.is_empty() or bool(ix.get("inactive", false)):
			c.market_confidence_adj = 0.0
			continue
		var h: Array = ix["hist"]
		var now := float(h[maxi(h.size() - 5, 0)])
		var then := float(h[maxi(h.size() - 30, 0)])
		c.market_confidence_adj = clampf(0.15 * log(maxf(now, 1e-6) / maxf(then, 1e-6)), -0.05, 0.05)
	var month := int(SimCalendar.date_of(w.day_index)["month"])
	if month % 3 == 0:
		for key in f["indices"].keys():
			_rebalance(w, f["indices"][key], key)
	return []


# --- Weekly prices ------------------------------------------------------------------------------
static func step_week(w: WorldState) -> Array:
	var f := fin(w)
	if f.is_empty():
		return []
	var d := SimCalendar.date_of(w.day_index)
	var rng := SimRng.new(absi(("%d|mkt|%d" % [w.seed_value, w.day_index]).hash()) + 1)
	f["week"] = int(f["week"]) + 1
	# Common factors: world, country (macro surprise) and sector.
	var world_f := rng.normal(0.013)
	var country_f := {}
	for cid in w.country_order:
		var c := w.country(cid)
		var macro := 0.02 * (c.confidence_business - 0.5) / 4.0 + 0.002 * clampf(c.growth_yoy - c.potential_growth, -0.1, 0.1)
		country_f[cid] = macro + rng.normal(0.008 + 0.02 * c.risk_premium)
	var sector_f := {}
	for sid in BusinessCatalog.sectors():
		sector_f[sid] = rng.normal(0.01 * float(BusinessCatalog.sector(sid).get("vol", 0.3)) / 0.3)
	var crash := _crash_risk(w, rng)
	for id in f["assets"]:
		var a: Dictionary = f["assets"][id]
		if not bool(a["listed"]):
			continue
		var c2 := w.country(a["country"])
		var sp := BusinessCatalog.sector(a["sector"])
		var beta := float(sp.get("beta", 1.0))
		var market := world_f + float(country_f.get(a["country"], 0.0)) + float(crash.get(a["country"], crash.get("WORLD", 0.0)))
		var rate_shock := (c2.policy_rate - float(a["rate0"])) * 2.0 * beta
		var risk_shock := (c2.risk_premium - float(a["risk0"])) * 3.0
		a["rate0"] = c2.policy_rate
		a["risk0"] = c2.risk_premium
		var surprise := float(a["surprise"]) / 4.0
		a["surprise"] = float(a["surprise"]) * 0.75
		var price := float(a["price"])
		var fund_px := float(a["fund"]) / maxf(float(a["shares"]), 1e-9)
		var revert := KAPPA * log(maxf(fund_px, 1e-6) / maxf(price, 1e-6))
		var vol := float(sp.get("vol", 0.3)) * 0.6
		var noise := rng.normal(vol / sqrt(52.0))
		# Expected price return: cost of equity minus dividend yield, minus the
		# volatility drag (so the median path follows the fundamentals).
		var co := BusinessEngine.company(w, id)
		var dy := float(a["div_ps"]) * 12.0 / maxf(price, 1e-6)
		var drift := (cost_of_equity(w, co, c2) - dy - 0.5 * vol * vol) / 52.0
		var r := drift + beta * market + surprise - rate_shock - risk_shock + float(sector_f.get(a["sector"], 0.0)) + revert + noise
		r = clampf(r, -0.5, 0.5)
		a["prev"] = price
		a["price"] = maxf(price * exp(r), 0.01)
		a["peak"] = maxf(float(a["peak"]), float(a["price"]))
		if float(a["price"]) > SPLIT_AT:
			# Split 5:1: market value and indices unchanged.
			a["price"] = float(a["price"]) / 5.0
			a["prev"] = float(a["prev"]) / 5.0
			a["peak"] = float(a["peak"]) / 5.0
			a["shares"] = float(a["shares"]) * 5.0
			a["div_ps"] = float(a["div_ps"]) / 5.0
			a["splits"] = int(a["splits"]) + 1
			a["hist"] = a["hist"].map(func(x: float) -> float: return x / 5.0)
		a["hist"].append(float(a["price"]))
		if a["hist"].size() > HIST_WEEKS:
			a["hist"].pop_front()
	var notes: Array = []
	for key in f["indices"].keys():
		notes.append_array(_step_index(w, f["indices"][key], key, int(d["month"])))
	return notes


static func _crash_risk(w: WorldState, rng: SimRng) -> Dictionary:
	# Rare, state-driven shocks: overvaluation and stress raise the odds.
	var out := {}
	var wix := index_of(w, "WORLD")
	var over := float(wix.get("fund_ratio", 1.0)) if not wix.is_empty() else 1.0
	if rng.chance(0.0015 + 0.02 * maxf(over - 1.3, 0.0)):
		out["WORLD"] = -rng.range_f(0.06, 0.14)
	for cid in w.country_order:
		var c := w.country(cid)
		var ix := index_of(w, cid)
		if ix.is_empty():
			continue
		var stress := maxf(c.risk_premium - c.base_risk_premium, 0.0) * 5.0 + (0.3 if c.fx_crisis else 0.0) + (0.5 if c.in_default else 0.0)
		if rng.chance(0.001 + 0.01 * stress + 0.02 * maxf(float(ix["fund_ratio"]) - 1.4, 0.0)):
			out[cid] = -rng.range_f(0.05, 0.15)
	return out


static func _step_index(w: WorldState, ix: Dictionary, key: String, month: int) -> Array:
	if bool(ix.get("inactive", false)):
		return []
	var prev := float(ix["value"])
	var value := _cap(w, ix["members"]) / maxf(float(ix["divisor"]), 1e-12)
	var divs := 0.0
	var fund := 0.0
	for id in ix["members"]:
		var a := asset(w, id)
		divs += float(a["div_ps"]) * 12.0 / 52.0 * float(a["shares"])
		fund += float(a["fund"])
	ix["value"] = value
	ix["tr"] = float(ix["tr"]) * (value + divs / maxf(float(ix["divisor"]), 1e-12)) / maxf(prev, 1e-9)
	ix["fund_ratio"] = _cap(w, ix["members"]) / maxf(fund, 1e-9)
	ix["peak"] = maxf(float(ix["peak"]), value)
	ix["hist"].append(value)
	ix["tr_hist"].append(float(ix["tr"]))
	if ix["hist"].size() > HIST_WEEKS:
		ix["hist"].pop_front()
		ix["tr_hist"].pop_front()
	return _events(w, ix, key, prev)


# --- Financial events (6.8): derived from the state, never scripted ----------------------------
static func _events(w: WorldState, ix: Dictionary, key: String, prev: float) -> Array:
	var notes: Array = []
	var v := float(ix["value"])
	var wk := v / maxf(prev, 1e-9) - 1.0
	var dd := v / maxf(float(ix["peak"]), 1e-9) - 1.0
	var h: Array = ix["hist"]
	var m1 := v / maxf(float(h[maxi(h.size() - 5, 0)]), 1e-9) - 1.0
	var st := str(ix["state"])
	var ev := ""
	if wk <= -0.08 and st != "crash":
		ev = "crash"
		st = "crash"
	elif st == "normal" and dd <= -0.12:
		ev = "correction"
		st = "correction"
	elif (st == "correction" or st == "crash") and dd <= -0.20 and not bool(ix.get("bear", false)):
		ev = "bear"
		ix["bear"] = true
	elif st != "normal" and dd >= -0.05:
		ev = "recovery"
		st = "normal"
		ix["bear"] = false
	elif st == "normal" and float(ix["fund_ratio"]) > 1.45 and not bool(ix.get("bubble", false)):
		ev = "bubble"
		ix["bubble"] = true
	elif bool(ix.get("bubble", false)) and float(ix["fund_ratio"]) < 1.2:
		ix["bubble"] = false
	ix["state"] = st
	if key != "WORLD":
		var c := w.country(key)
		var flags: Dictionary = fin(w)["flags"]
		var fk := key + "|rp"
		var drp := c.risk_premium - c.risk_premium_prev
		if ev == "" and m1 <= -0.12 and drp > 0.005 and not bool(flags.get(fk, false)):
			ev = "capital_flight"
			flags[fk] = true
		elif bool(flags.get(fk, false)) and m1 >= 0.0:
			flags[fk] = false
		if ev == "" and c.fx_crisis and not bool(flags.get(key + "|fx", false)):
			ev = "fx_shock"
			flags[key + "|fx"] = true
		elif not c.fx_crisis:
			flags[key + "|fx"] = false
	if ev == "":
		return []
	var rec := {"day": w.day_index, "index": key, "event": ev, "value": v, "change": wk, "drawdown": dd}
	fin(w)["events"].append(rec)
	while fin(w)["events"].size() > 300:
		fin(w)["events"].pop_front()
	var relevant := key == w.player_id or key == "WORLD" or (w.country(key) != null and w.country(key).gdp_usd_bn() > 1500.0)
	if not relevant:
		return []
	var sev := "good" if ev == "recovery" else ("warn" if ev in ["correction", "bubble"] else "bad")
	return [SimulationRunner.note("markets", "market." + ev, w.player_id if key == "WORLD" else key, sev,
		{"index": key, "value": v, "change": wk * 100.0, "drawdown": dd * 100.0, "simulated": true})]


# --- Interface helpers --------------------------------------------------------------------------
static func quote(w: WorldState, id: String) -> Dictionary:
	var a := asset(w, id)
	var co := BusinessEngine.company(w, id)
	if a.is_empty() or co.is_empty():
		return {}
	var mcap := float(a["price"]) * float(a["shares"])
	var eps := float(co["ni"]) / maxf(float(a["shares"]), 1e-9)
	var h: Array = a["hist"]
	return {"price": a["price"], "change_w": float(a["price"]) / maxf(float(a["prev"]), 1e-9) - 1.0,
		"change_y": float(a["price"]) / maxf(float(h[maxi(h.size() - 53, 0)]), 1e-9) - 1.0, "mcap": mcap,
		"eps": eps, "pe": mcap / float(co["ni"]) if float(co["ni"]) > 0.0 else -1.0,
		"dy": float(co.get("div", 0.0)) / maxf(mcap, 1e-9), "pb": mcap / maxf(float(co["equity"]), 1e-9),
		"fund": float(a["fund"]), "listed": a["listed"], "splits": a["splits"], "hist": h}


static func ranking(w: WorldState, key: String, by: String = "change_w", n: int = 10) -> Array:
	var out: Array = []
	for id in fin(w).get("assets", {}):
		var a: Dictionary = fin(w)["assets"][id]
		if bool(a["listed"]) and (key == "WORLD" or a["country"] == key):
			var q := quote(w, id)
			q["id"] = id
			out.append(q)
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x[by]) > float(y[by]))
	return out.slice(0, n)
