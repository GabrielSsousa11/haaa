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
var events_v2 := ProceduralEvents.new()


func _init() -> void:
	events.load_data()
	# Events v2 supersede the legacy lists (same ids, richer definitions).
	if events_v2.load_data():
		events.world_defs = []
		events.country_defs = []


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
static func step_country_month(c: CountryState, world: Dictionary, anchor: float, rng: SimRng,
		globals: Dictionary = {}, month_of_year: int = 1, run_sectors: bool = true) -> Array:
	var out: Array = []
	MonetaryEngine.step_rate(c, anchor)
	MonetaryEngine.step_stance(c)
	MonetaryEngine.step_credibility(c)
	if run_sectors:
		var sec := SectorRunner.step_country(c, globals, rng, month_of_year, globals.get("options", {}))
		for ev in sec.get("events", []):
			out.append("sector:" + str(ev))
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
	out.append_array(_sector_batch(w))
	ReportService.record_daily(w)
	# BP3: share prices and indices on trading days (own RNG stream).
	var wd := int(SimCalendar.date_of(w.day_index)["weekday"])
	if wd < 5:
		out.append_array(MarketEngine.step_day(w, wd == 4))
	if cycles["week"]:
		for cid in w.country_order:
			PoliticalEngine.step_week(w.country(cid))
	if int(SimCalendar.date_of(w.day_index)["day"]) == 15:
		out.append_array(BusinessEngine.step_decisions(w))
	if cycles["month"]:
		var t0 := Time.get_ticks_usec()
		out.append_array(_monthly(w))
		SimDiagnostics.record("month", Time.get_ticks_usec() - t0, w.country_order.size())
	if cycles["quarter"] and p != null:
		out.append(note("report", "report.quarterly", p.id, "info", {
			"growth": p.growth_yoy, "inflation": p.inflation, "unemployment": p.unemployment, "debt": p.debt_ratio()}))
	if cycles["year"]:
		out.append_array(_yearly(w))
	for n in out:
		var item := NewsService.enrich(w, n.duplicate(true), events_v2.by_id)
		n["category"] = item["category"]
		w.add_news(item)
	return out


## Sector systems are distributed over the month (section 28): each day
## processes 1/28 of the countries, so no frame computes all 195 at once.
## Each country still gets exactly one sector step per month.
const SECTOR_BATCHES := 28


func _sector_batch(w: WorldState) -> Array:
	var out: Array = []
	if w.globals.is_empty() or not w.globals.has("market"):
		return out
	var date := SimCalendar.date_of(w.day_index)
	var day := int(date["day"])
	if day > SECTOR_BATCHES:
		return out
	var t0 := Time.get_ticks_usec()
	var n := 0
	var month_index := int(date["year"]) * 12 + int(date["month"])
	var sector_opts := {"instant_construction": bool(GameModes.rules(w)["instant_construction"])}
	for i in w.country_order.size():
		if i % SECTOR_BATCHES != day - 1:
			continue
		var cid: String = w.country_order[i]
		var c := w.country(cid)
		var res := SectorRunner.step_country(c, w.globals, w.rng, int(date["month"]), sector_opts)
		n += 1
		for ev in res.get("events", []):
			var note_d := sector_note(str(ev), cid, cid == w.player_id, c)
			if not note_d.is_empty():
				out.append(note_d)
		if c.ai_controlled or cid != w.player_id:
			for d in WorldAI.step_country(w, c, month_index):
				if c.gdp_usd_bn() > 1500.0 or w.relation(w.player_id, cid) < -50.0:
					out.append(note("foreign_ai", "ai." + str(d["action"]), cid, "info", {"key": str(d["key"])}))
	SimDiagnostics.record("sector_batch", Time.get_ticks_usec() - t0, n)
	return out


func _monthly(w: WorldState) -> Array:
	var out: Array = []
	for id in events.step_world(w):
		out.append(note("world_event", id, "", "warn"))
	if w.globals.has("market") and bool(GameModes.rules(w)["random_events"]):
		var t_ev := Time.get_ticks_usec()
		out.append_array(events_v2.step(w))
		SimDiagnostics.record("events", Time.get_ticks_usec() - t_ev, w.country_order.size())
		var bulletin := NewsService.market_bulletin(w)
		if not bulletin.is_empty():
			out.append(bulletin)
	var oil_prev := float(w.world.get("oil_price_index", 1.0))
	var market_oil := float(w.world.get("market_oil_index", 1.0))
	w.world["oil_price_index"] = maxf(0.3, market_oil * (1.0 + EventManager.world_delta(w, "oil_price_index")))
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
	var month_of_year := int(SimCalendar.date_of(w.day_index)["month"])
	var rules := GameModes.rules(w)
	var date_m := SimCalendar.date_of(w.day_index)
	var month_index := int(date_m["year"]) * 12 + int(date_m["month"])
	for cid in w.country_order:
		var c := w.country(cid)
		var is_player := cid == player_id
		if not is_player:
			for id in events.step_country(w, c, 1.0):
				if c.gdp_usd_bn() > 800.0:
					out.append(note("foreign_event", id, cid, "info"))
		for ev in step_country_month(c, w.world, anchor_rate(w, c), w.rng, w.globals, month_of_year, false):
			var evs := str(ev)
			out.append(note("crisis", "crisis." + evs, cid, "bad" if is_player else "info"))
		for prog in PolicyService.step_programs(c):
			if is_player:
				out.append(note("program_end", "program.ended", cid, "info", {"name": prog.get("name", "")}))
		var ai_driven := (not is_player) or c.ai_controlled
		if ai_driven:
			var decision := WorldAIManager.step_country(c)
			if decision == "restructuring":
				out.append(note("crisis", "crisis.restructuring", cid, "info"))
		PoliticalEngine.step_month(c)
		ElectionEngine.step_segments(c)
		var electoral := c.sectors.has("campaign") and (not is_player or bool(rules["player_elections"]))
		var outcome := ""
		if electoral:
			outcome = ElectionEngine.step_month(w, c, w.rng, month_index, rules if is_player else {})
		if outcome in ["", "campaign_started", "debate", "runoff"]:
			var inst := PoliticalEngine.step_institutions(c, w.rng, not c.sectors.has("campaign"), is_player and bool(rules["unlimited_terms"]))
			if inst != "":
				outcome = inst
		if outcome != "":
			if is_player and not c.ai_controlled:
				var good := outcome in ["election_won", "campaign_started", "debate"]
				out.append(note("politics", "politics." + outcome, cid, "good" if good else ("info" if outcome == "runoff" else "bad"),
					_election_args(c)))
				if outcome in ["election_won", "election_lost", "impeached", "regime_collapse", "term_limit"]:
					var rec := TermService.end_term(w, c, outcome)
					out.append(note("legacy", "legacy.term_closed", cid, "info", {"score": AgendaEngine.score_text(float(rec["legacy"]["score"])),
						"band": str(rec["legacy"]["band"]), "index": int(rec["legacy"]["index"])}))
				if outcome == "election_won":
					ReportService.mark_mandate_start(w)
				if outcome in ["election_lost", "impeached", "regime_collapse", "term_limit"]:
					if bool(rules["game_over_on_defeat"]):
						w.game_over_reason = outcome
					else:
						out.append(note("politics", "politics.continue_after_" + outcome, cid, "info"))
			elif outcome in ["election_won", "election_lost", "impeached", "regime_collapse", "term_limit"] and c.gdp_usd_bn() > 500.0:
				out.append(note("foreign_politics", "politics.foreign_" + outcome, cid, "info"))
		_record_history(c, is_player)
		SimDiagnostics.check_country(c)

	for bill in LegislativeEngine.run_session(w):
		if str(bill["country"]) == player_id:
			out.append(note("bill", "bill." + str(bill["status"]), player_id,
				"good" if bill["status"] == "approved" else "bad", {"title": bill["title"]}))
	var ch := GameModes.check_challenge(w)
	if ch != "":
		out.append(note("politics", "challenge." + ch, player_id, "good" if ch == "challenge_won" else "bad"))
		if ch == "challenge_failed":
			w.game_over_reason = ch
	for cf in SectorRunner.step_world(w):
		out.append(note("conflict", "news.ceasefire", cf["a"], "info", {"other": cf["b"]}))
	# BP3: companies and market fundamentals after the macro month (micro view;
	# feedback reaches the macro model next month through its own channels).
	out.append_array(BusinessEngine.step_month(w))
	out.append_array(MarketEngine.step_month(w))
	# BP3 WORLD CABINET / AGENDA: ministers, proposals and goals (after the
	# macro month, companies and markets, so they read the month's results).
	out.append_array(CabinetEngine.step_world(w))
	out.append_array(TermService.step_month(w))
	_update_world_aggregates(w, true)
	return out


static func _election_args(c: CountryState) -> Dictionary:
	var k: Dictionary = c.sectors.get("campaign", {})
	var res: Dictionary = k.get("last_result", {})
	return {"approval": c.approval, "share": float(res.get("shares", {}).get("incumbent", 0.0)),
		"round": int(res.get("round", 0)), "months": c.months_to_election}


## News items for sector events (player in detail, others only when relevant).
static func sector_note(ev: String, cid: String, is_player: bool, c: CountryState) -> Dictionary:
	var parts := ev.split(":")
	var kind := parts[0]
	var big := c.gdp_usd_bn() > 600.0
	match kind:
		"blackout":
			if is_player or big:
				return note("energy", "news.blackout", cid, "bad" if is_player else "info")
		"discovery":
			return note("resources", "news.discovery", cid, "good" if is_player else "info", {"resource": parts[1]})
		"project_done":
			if is_player:
				return note("infra", "news.project_done", cid, "good", {"type": parts[1]})
		"tech_done":
			if is_player or big:
				return note("tech", "news.tech_done", cid, "good" if is_player else "info", {"tech": parts[1]})
		"mega_started", "mega_study_done", "mega_partial", "mega_done", "mega_stage", "mega_overrun", "mega_delay":
			# WORLD PROJECTS: only the player's projects make news.
			if is_player and parts.size() >= 2:
				var mp := MegaprojectEngine.project(c, parts[1])
				if mp.is_empty():
					return {}
				var a := {"megaproject": str(mp["template"]), "id": parts[1]}
				if kind == "mega_stage":
					a["mstage"] = parts[2]
				elif kind in ["mega_overrun", "mega_delay"]:
					a["why"] = parts[2]
				var sev := "good" if kind in ["mega_done", "mega_partial", "mega_study_done"] else ("warn" if kind in ["mega_overrun", "mega_delay"] else "info")
				return note("infra", "news." + kind, cid, sev, a)
		"minister_scandal", "minister_crisis":
			if is_player:
				return note("politics", "news." + kind, cid, "bad", {"area": parts[1]})
	return {}


func _yearly(w: WorldState) -> Array:
	var out: Array = []
	for cid in w.country_order:
		PopulationEngine.step_year(w.country(cid))
		SectorRunner.step_year(w.country(cid))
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
