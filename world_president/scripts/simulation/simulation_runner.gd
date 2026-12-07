class_name SimulationRunner
extends RefCounted
## Orchestrates the engines on the deterministic calendar:
##   daily     - player-country events (spread over the month)
##   weekly    - popularity
##   monthly   - world events, central banks, economy, trade, budget, debt,
##               programs, WORLD AI, politics, legislative session
##   quarterly - economic report
##   yearly    - demography, society, annual budget reminder, rankings
## Countries are always processed in sorted order with one RNG stream, so
## results do not depend on frame rate or device.

const UNIONS := ["EUR", "XOF", "XAF", "XCD"]
const ANCHORS := {"USD": "USA", "AUD": "AUS", "CHF": "CHE", "ILS": "ISR"}

var events := EventManager.new()


func _init() -> void:
	events.load_data()


static func note(type: String, key: String, country: String, severity: String = "info", args: Dictionary = {}) -> Dictionary:
	return {"type": type, "key": key, "country": country, "severity": severity, "args": args}


## Prepares world-level variables after a new world is built.
static func initialize_world(w: WorldState) -> void:
	for u in UNIONS:
		var members := _union_members(w, u)
		var tot := 0.0
		var acc := 0.0
		for c in members:
			tot += c.nominal_gdp()
			acc += c.policy_rate * c.nominal_gdp()
		if tot > 0.0:
			w.union_rates[u] = roundf(acc / tot * 400.0) / 400.0
	for cid in w.country_order:
		var c := w.country(cid)
		if not c.controls_own_rate():
			c.policy_rate = anchor_rate(w, c)
	_update_world_aggregates(w, false)
	w.world["price_index"] = 1.0
	w.world["oil_change"] = 0.0


static func _union_members(w: WorldState, currency: String) -> Array:
	var out: Array = []
	for cid in w.country_order:
		var c := w.country(cid)
		if c.monetary_regime == "currency_union" and c.currency == currency:
			out.append(c)
	return out


## Policy rate imported by countries without monetary autonomy.
static func anchor_rate(w: WorldState, c: CountryState) -> float:
	if c.monetary_regime == "currency_union" or (c.monetary_regime == "foreign_currency" and w.union_rates.has(c.currency)):
		return float(w.union_rates.get(c.currency, c.policy_rate))
	if ANCHORS.has(c.currency):
		var a := w.country(ANCHORS[c.currency])
		if a != null:
			return a.policy_rate
	return c.policy_rate


## One month of economics for a single country. Pure with respect to the world:
## also used by ProjectionService on cloned states (rng = null removes noise).
static func step_country_month(c: CountryState, world: Dictionary, anchor: float, rng: SimRng) -> Array:
	var out: Array = []
	MonetaryEngine.step_rate(c, anchor)
	MonetaryEngine.step_stance(c)
	MonetaryEngine.step_credibility(c)
	EconomyEngine.step_confidence(c)
	var tr := TradeEngine.step_month(c, world, rng)
	EconomyEngine.step_investment(c)
	EconomyEngine.step_potential(c)
	var noise := rng.normal(0.0015) if rng != null else 0.0
	EconomyEngine.step_output(c, TradeEngine.net_export_gap(c), noise)
	EconomyEngine.step_inflation(c, world)
	EconomyEngine.step_labour(c)
	var fev := FiscalEngine.step_month(c, world, float(tr["fx_change"]))
	PopulationEngine.step_month(c)
	if str(tr["event"]) != "":
		out.append(str(tr["event"]))
	if fev != "":
		out.append(fev)
	return out


func advance_day(w: WorldState) -> Array:
	if w.game_over_reason != "":
		return []
	w.day_index += 1
	var cycles := SimCalendar.cycles_for(w.day_index)
	var out: Array = []
	var p := w.player()
	if p != null:
		for id in events.step_country(w, p, 1.0 / 30.0):
			out.append(note("event", id, p.id, "warn"))
	if cycles["week"]:
		for cid in w.country_order:
			PoliticalEngine.step_week(w.country(cid))
	if cycles["month"]:
		out.append_array(_monthly(w))
	if cycles["quarter"] and p != null:
		out.append(note("report", "report.quarterly", p.id, "info", {
			"growth": p.growth_yoy, "inflation": p.inflation, "unemployment": p.unemployment, "debt": p.debt_ratio()}))
	if cycles["year"]:
		out.append_array(_yearly(w))
	for n in out:
		w.add_news(n.duplicate(true))
	return out


func _monthly(w: WorldState) -> Array:
	var out: Array = []
	for id in events.step_world(w):
		out.append(note("world_event", id, "", "warn"))
	var oil_prev := float(w.world.get("oil_price_index", 1.0))
	w.world["oil_price_index"] = maxf(0.3, 1.0 + EventManager.world_delta(w, "oil_price_index"))
	w.world["oil_change"] = (float(w.world["oil_price_index"]) - oil_prev) / maxf(oil_prev, 0.1)
	w.world["risk_aversion"] = EventManager.world_delta(w, "risk_aversion")
	w.world["trade_tension"] = EventManager.world_delta(w, "trade_tension")
	var usa := w.country("USA")
	if usa != null:
		w.world["interest_rate"] = usa.policy_rate
	for u in UNIONS:
		var members := _union_members(w, u)
		if not members.is_empty():
			w.union_rates[u] = MonetaryEngine.union_rate(members, float(w.union_rates.get(u, 0.02)))

	var player_id := w.player_id
	for cid in w.country_order:
		var c := w.country(cid)
		var is_player := cid == player_id
		if not is_player:
			for id in events.step_country(w, c, 1.0):
				if c.gdp_usd_bn() > 800.0:
					out.append(note("foreign_event", id, cid, "info"))
		for ev in step_country_month(c, w.world, anchor_rate(w, c), w.rng):
			out.append(note("crisis", "crisis." + str(ev), cid, "bad" if is_player else "info"))
		for prog in PolicyService.step_programs(c):
			if is_player:
				out.append(note("program_end", "program.ended", cid, "info", {"name": prog.get("name", "")}))
		if not is_player:
			var decision := WorldAIManager.step_country(c)
			if decision == "restructuring":
				out.append(note("crisis", "crisis.restructuring", cid, "info"))
		PoliticalEngine.step_month(c)
		var outcome := PoliticalEngine.step_institutions(c, w.rng)
		if outcome != "":
			if is_player:
				out.append(note("politics", "politics." + outcome, cid, "good" if outcome == "election_won" else "bad"))
				if outcome in ["election_lost", "impeached", "regime_collapse"]:
					w.game_over_reason = outcome
			elif c.gdp_usd_bn() > 500.0:
				out.append(note("foreign_politics", "politics.foreign_" + outcome, cid, "info"))
		_record_history(c, is_player)

	for bill in LegislativeEngine.run_session(w):
		if str(bill["country"]) == player_id:
			out.append(note("bill", "bill." + str(bill["status"]), player_id,
				"good" if bill["status"] == "approved" else "bad", {"title": bill["title"]}))
	_update_world_aggregates(w, true)
	return out


func _yearly(w: WorldState) -> Array:
	var out: Array = []
	for cid in w.country_order:
		PopulationEngine.step_year(w.country(cid))
	var p := w.player()
	if p != null:
		var ranked := w.country_order.duplicate()
		ranked.sort_custom(func(a: String, b: String) -> bool: return w.country(a).gdp_usd_bn() > w.country(b).gdp_usd_bn())
		var rank := ranked.find(p.id) + 1
		w.stats["gdp_rank"] = rank
		out.append(note("report", "report.annual", p.id, "info", {"rank": rank, "hdi": p.hdi}))
		out.append(note("budget", "budget.annual_reminder", p.id, "info"))
	return out


static func _record_history(c: CountryState, full: bool) -> void:
	c.push_history("growth", c.growth_yoy)
	c.push_history("inflation", c.inflation)
	c.push_history("unemployment", c.unemployment)
	c.push_history("debt", c.debt_ratio())
	if full:
		c.push_history("approval", c.approval)
		c.push_history("policy_rate", c.policy_rate)
		c.push_history("primary_balance", c.primary_balance_ratio())
		c.push_history("gdp_usd", c.gdp_usd_bn())
		c.push_history("fx", c.fx)
	else:
		# Non-player countries keep a shorter memory to bound save size.
		for k in c.history:
			var arr: Array = c.history[k]
			while arr.size() > 24:
				arr.pop_front()


static func _update_world_aggregates(w: WorldState, advance_prices: bool) -> void:
	var tot := 0.0
	var g := 0.0
	var pi := 0.0
	for cid in w.country_order:
		var c := w.country(cid)
		var weight := c.gdp_usd_bn()
		tot += weight
		g += c.growth_yoy * weight
		pi += clampf(c.inflation, -0.05, 0.3) * weight
	if tot > 0.0:
		w.world["growth"] = g / tot
		w.world["inflation"] = pi / tot
	if advance_prices:
		w.world["price_index"] = float(w.world.get("price_index", 1.0)) * pow(1.0 + float(w.world["inflation"]), 1.0 / 12.0)
