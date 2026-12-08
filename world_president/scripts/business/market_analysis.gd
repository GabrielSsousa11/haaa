class_name MarketAnalysis
extends RefCounted
## WORLD ADVISOR reading of the market (6.10): explains, from the simulated
## state, why the index moves and which government decisions weigh on
## expectations (6.9). Read-only: it recommends nothing on the player's behalf
## and never changes prices.


## Period return of a series (values) over `n` points back.
static func ret(series: Array, n: int) -> float:
	if series.size() < 2:
		return 0.0
	return float(series[-1]) / maxf(float(series[maxi(series.size() - 1 - n, 0)]), 1e-9) - 1.0


## Cap-weighted performance by sector for an index key (country or WORLD).
static func sectors(w: WorldState, key: String) -> Array:
	var agg := {}
	for id in MarketEngine.fin(w).get("assets", {}):
		var a: Dictionary = MarketEngine.fin(w)["assets"][id]
		if not bool(a["listed"]) or (key != "WORLD" and a["country"] != key):
			continue
		var mc := float(a["price"]) * float(a["shares"])
		var sid := str(a["sector"])
		if not agg.has(sid):
			agg[sid] = {"sector": sid, "n": 0, "mcap": 0.0, "m": 0.0, "y": 0.0}
		var g: Dictionary = agg[sid]
		g["n"] = int(g["n"]) + 1
		g["mcap"] = float(g["mcap"]) + mc
		g["m"] = float(g["m"]) + mc * ret(a.get("dhist", []), 22)
		g["y"] = float(g["y"]) + mc * ret(a["hist"], 52)
	var out: Array = []
	for sid in agg:
		var g2: Dictionary = agg[sid]
		g2["m"] = float(g2["m"]) / maxf(float(g2["mcap"]), 1e-9)
		g2["y"] = float(g2["y"]) / maxf(float(g2["mcap"]), 1e-9)
		out.append(g2)
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["m"]) > float(y["m"]))
	return out


## Findings: [severity, text key, args]. Ordered by relevance. Numeric args are
## [format, value] pairs so this logic class stays free of the Loc autoload;
## the UI formats them with MarketPage.finding_text.
static func findings(w: WorldState, cid: String) -> Array:
	var c := w.country(cid)
	var out: Array = []
	var ix := MarketEngine.index_of(w, cid)
	if ix.is_empty():
		out.append(["info", "market.an.no_index", {"value": roundi(c.confidence_business * 100.0)}])
	else:
		var r3 := ret(ix.get("dhist", []), 65)
		var r1y := ret(ix["hist"], 52)
		out.append(["good" if r3 >= 0.0 else "warn", "market.an.trend", {"r3": ["signed_pct", r3], "r1y": ["signed_pct", r1y]}])
		var fr := float(ix["fund_ratio"])
		if fr > 1.3:
			out.append(["warn", "market.an.overvalued", {"value": ["num2", fr]}])
		elif fr < 0.8:
			out.append(["info", "market.an.undervalued", {"value": ["num2", fr]}])
		else:
			out.append(["good", "market.an.fair", {"value": ["num2", fr]}])
	# Channels the government influences (6.9), read from the state.
	var drp := c.risk_premium - c.reference_risk_premium
	if drp > 0.01:
		out.append(["bad", "market.an.risk_up", {"value": ["pp", drp]}])
	elif drp < -0.005:
		out.append(["good", "market.an.risk_down", {"value": ["pp", drp]}])
	var real_rate := c.policy_rate - c.inflation_expected
	if real_rate > 0.05:
		out.append(["warn", "market.an.rates_high", {"value": ["pct", real_rate]}])
	elif real_rate < 0.0:
		out.append(["info", "market.an.rates_low", {"value": ["pct", real_rate]}])
	if c.debt_ratio() > c.debt_tolerance:
		out.append(["warn", "market.an.debt", {"value": ["pct0", c.debt_ratio()]}])
	if c.confidence_business < 0.4:
		out.append(["warn", "market.an.confidence_low", {"value": roundi(c.confidence_business * 100.0)}])
	elif c.confidence_business > 0.6:
		out.append(["good", "market.an.confidence_high", {"value": roundi(c.confidence_business * 100.0)}])
	if c.stability < c.base_stability - 0.1:
		out.append(["bad", "market.an.instability", {}])
	var fl := MarketEngine.flows_of(w, cid)
	if not fl.is_empty():
		var last: Array = fl[-1]
		out.append(["good" if float(last[1]) >= 0.0 else "warn", "market.an.flows", {"value": ["usd_bn", float(last[1])]}])
	out.append(["info", "market.an.channel", {"value": ["pp", c.market_confidence_adj]}])
	return out
