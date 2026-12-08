class_name CompanyPage
extends ShellPage
## Company page: identity, data notice, simplified statements, employment,
## shares (when listed), operations, plants under construction, the last
## decisions of the company's Utility AI (with the reasons) and, for
## companies of the player's country, the state-ownership actions.

var company_id := ""


func setup(id: String) -> CompanyPage:
	company_id = id
	route = "company:" + id
	return self


func _co() -> Dictionary:
	return BusinessEngine.company(w(), company_id)


func build() -> void:
	var co := _co()
	if co.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("biz.none")))
		return
	var head := UiKit.flow(8)
	body.add_child(head)
	head.add_child(BizUi.status_badge(co))
	head.add_child(StatusBadge.new().setup(BizUi.kind_text(co), "info"))
	if bool(co["listed"]):
		head.add_child(StatusBadge.new().setup(Loc.t("biz.listed") + (" · " + str(co["ticker"]) if str(co["ticker"]) != "" else ""), "info"))
	body.add_child(UiKit.label("%s · %s" % [Loc.country_name(co["country"]), BizUi.sector_name(co["sector"])], UiTokens.BODY, UiKit.TEXT, "semibold"))
	if str(co["subsector"]) != "":
		body.add_child(UiKit.muted(str(co["subsector"])))
	body.add_child(UiKit.muted(BizUi.ownership_text(co)))
	if co["kind"] == "real" and bool(co.get("scenario", false)):
		body.add_child(AlertCard.new().setup("warn", Loc.t("biz.scenario_notice")))
	# Statements (annualised).
	body.add_child(UiKit.section_header(Loc.t("biz.statements")))
	var g := card_grid(150)
	body.add_child(g)
	g.add_child(MetricCard.new().setup(Loc.t("biz.revenue"), Loc.usd_bn(float(co["rev"])), float(co["rev"]) / maxf(float(co["prev_rev"]), 1e-9) - 1.0, true, true, Loc.t("biz.per_year")))
	g.add_child(MetricCard.new().setup(Loc.t("biz.net_income"), Loc.usd_bn(float(co["ni"])), 0.0, true, false))
	if co["model"] != "bank":
		g.add_child(MetricCard.new().setup("EBITDA", Loc.usd_bn(float(co["ebitda"])), 0.0, true, false))
		g.add_child(MetricCard.new().setup(Loc.t("biz.utilization"), Loc.pct(float(co.get("util", 0.0)), 0), 0.0, true, false))
	else:
		g.add_child(MetricCard.new().setup(Loc.t("biz.assets"), Loc.usd_bn(float(co.get("assets", 0.0))), 0.0, true, false))
		g.add_child(MetricCard.new().setup(Loc.t("biz.capital_ratio"), Loc.pct(float(co.get("capital_ratio", 0.0)), 1), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("biz.employees"), Loc.grouped(float(co["employees"]) * 1000.0), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("biz.cash"), Loc.usd_bn(float(co["cash"])), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("biz.debt"), Loc.usd_bn(float(co["debt"])), 0.0, false, false))
	g.add_child(MetricCard.new().setup(Loc.t("biz.equity"), Loc.usd_bn(float(co["equity"])), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("biz.value_added"), Loc.usd_bn(float(co["va"])), 0.0, true, false, Loc.t("biz.va_note")))
	g.add_child(MetricCard.new().setup(Loc.t("biz.distress"), Loc.pct(float(co["distress"]), 0), 0.0, false, false, Loc.t("biz.distress_note")))
	var rh: Array = co["hist"]["rev"]
	if rh.size() >= 2:
		body.add_child(EconomicChart.new().setup(Loc.t("biz.revenue"), rh, UiKit.ACCENT, NAN, "usd_bn", true, w().day_index - (rh.size() - 1) * 30))
	_market(co)
	# Operations.
	body.add_child(UiKit.section_header(Loc.t("biz.operations")))
	var tot := 0.0
	for op in co["ops"]:
		tot += float(op[2])
	for op in co["ops"]:
		var drv := str(op[1])
		var what := Loc.t("biz.drv_gdp") if drv == "gdp" else (Loc.t("industry." + drv.substr(9)) if drv.begins_with("industry:") else Loc.t("resource." + drv.substr(9)))
		body.add_child(ProgressMeter.new().setup("%s — %s: %s" % [Loc.country_name(str(op[0])), what, Loc.pct(float(op[2]) / maxf(tot, 1e-9), 0)], float(op[2]) / maxf(tot, 1e-9)))
	for pl in co["plants"]:
		body.add_child(UiKit.label(Loc.t("biz.plant_line", {"country": Loc.country_name(str(pl["country"])), "invest": Loc.usd_bn(float(pl["invest"])), "n": int(pl["months_left"])}), UiTokens.SECONDARY, UiKit.TEXT))
	# Decisions of the company (Utility AI).
	body.add_child(UiKit.section_header(Loc.t("biz.decisions")))
	var decs: Array = co["decisions"]
	if decs.is_empty():
		body.add_child(UiKit.muted(Loc.t("biz.no_decisions")))
	for i in range(decs.size() - 1, maxi(decs.size() - 5, 0) - 1, -1):
		var d: Dictionary = decs[i]
		var dt := SimCalendar.date_of(int(d["day"]))
		var t := Loc.t("bizopt." + str(d["option"]))
		if str(d.get("target", "")) != "":
			t += " → " + Loc.country_name(str(d["target"]))
		body.add_child(UiKit.label("%02d/%d · %s" % [int(dt["month"]), int(dt["year"]), t], UiTokens.SECONDARY, UiKit.TEXT))
	var why := UiKit.ghost_button(Loc.t("biz.why"), _why)
	body.add_child(why)
	if BusinessEngine.can_manage(w(), co):
		_state_actions(co)
	body.add_child(UiKit.section_header(Loc.t("biz.data_source")))
	body.add_child(UiKit.paragraph(BizUi.data_notice(co), UiTokens.SECONDARY, UiKit.MUTED))
	var prov: Dictionary = co.get("prov", {})
	if co["kind"] == "real":
		body.add_child(UiKit.paragraph(Loc.t("biz.source_line", {"src": str(prov.get("src", "")), "unit": str(prov.get("unit", ""))}), UiTokens.MIN_TEXT, UiKit.MUTED))
		if str(co.get("note", "")) != "":
			body.add_child(UiKit.paragraph(str(co["note"]), UiTokens.MIN_TEXT, UiKit.MUTED))
	body.add_child(UiKit.paragraph(Loc.t("biz.no_affiliation"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _market(co: Dictionary) -> void:
	var q := MarketEngine.quote(w(), company_id)
	if q.is_empty():
		return
	body.add_child(UiKit.section_header(Loc.t("market.shares")))
	if not bool(q["listed"]):
		body.add_child(UiKit.muted(Loc.t("market.delisted")))
		return
	var g := card_grid(150)
	body.add_child(g)
	g.add_child(MetricCard.new().setup(Loc.t("market.price"), Loc.num(float(q["price"]), 2), float(q["change_w"]), true, true, Loc.t("market.price_note")))
	g.add_child(MetricCard.new().setup(Loc.t("market.mcap"), Loc.usd_bn(float(q["mcap"])), float(q["change_y"]), true, true, Loc.t("market.in_year")))
	g.add_child(MetricCard.new().setup(Loc.t("market.pe"), Loc.num(float(q["pe"]), 1) if float(q["pe"]) > 0.0 else "—", 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("market.dy"), Loc.pct(float(q["dy"]), 1), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("market.pb"), Loc.num(float(q["pb"]), 2), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("market.fundamental"), Loc.usd_bn(float(q["fund"])), 0.0, true, false, Loc.t("market.fund_note")))
	var a := MarketEngine.asset(w(), company_id)
	body.add_child(MarketChart.new().setup(Loc.t("market.price"), a.get("dhist", []), a["hist"], a.get("mhist", a["hist"]), UiKit.INFO))
	body.add_child(UiKit.muted(Loc.t("market.simulated_badge")))
	if int(q["splits"]) > 0:
		body.add_child(UiKit.muted(Loc.t("market.splits", {"n": int(q["splits"])})))


func _why() -> void:
	var co := _co()
	var s := ActionSheet.open_on(get_tree().current_scene, Loc.t("biz.why"))
	s.content.add_child(UiKit.paragraph(Loc.t("biz.utility_formula"), UiTokens.SECONDARY, UiKit.MUTED))
	for o in BusinessDecisionEngine.evaluate(w(), co).slice(0, 5):
		var parts: Dictionary = o["parts"]
		var t := "%s — %s %s" % [Loc.t("bizopt." + str(o["option"])), Loc.t("biz.utility"), Loc.num(float(o["utility"]), 2)]
		var card := AlertCard.new().setup("info", t)
		card.line(Loc.t("biz.parts", {"r": Loc.num(float(parts["return"]), 2), "o": Loc.num(float(parts["opportunity"]), 2),
			"s": Loc.num(float(parts["strategic"]), 2), "c": Loc.num(float(parts["capital"]), 2), "f": Loc.num(float(parts["financial"]), 2),
			"p": Loc.num(float(parts["political"]), 2), "op": Loc.num(float(parts["operational"]), 2)}))
		s.content.add_child(card)


# --- State ownership (5.12) ----------------------------------------------------------------------
func _state_actions(co: Dictionary) -> void:
	body.add_child(UiKit.section_header(Loc.t("biz.state_actions")))
	body.add_child(UiKit.paragraph(Loc.t("biz.state_actions_note"), UiTokens.SECONDARY, UiKit.MUTED))
	var rev := float(co["rev"])
	var st := float(co["state_share"])
	var amt := maxf(rev * 0.05, 0.01)
	_action(Loc.t("biz.inject", {"amount": Loc.usd_bn(amt)}), Loc.t("biz.inject_desc"), func() -> Dictionary:
		return BusinessEngine.inject_capital(w(), company_id, amt))
	if st > 0.0:
		var pay := float(co["payout"])
		_action(Loc.t("biz.payout_up", {"value": Loc.pct(minf(pay + 0.2, 1.0), 0)}), Loc.t("biz.payout_desc"), func() -> Dictionary:
			return BusinessEngine.set_payout(w(), company_id, minf(pay + 0.2, 1.0)))
		_action(Loc.t("biz.payout_down", {"value": Loc.pct(maxf(pay - 0.2, 0.0), 0)}), Loc.t("biz.reinvest_desc"), func() -> Dictionary:
			return BusinessEngine.set_payout(w(), company_id, maxf(pay - 0.2, 0.0)))
	if st >= 0.5:
		var goal := "social" if co["goal"] == "profit" else "profit"
		_action(Loc.t("biz.goal_" + goal), Loc.t("biz.goal_desc"), func() -> Dictionary:
			return BusinessEngine.set_goal(w(), company_id, goal))
		_action(Loc.t("biz.modernize", {"amount": Loc.usd_bn(rev * 0.03)}), Loc.t("biz.modernize_desc"), func() -> Dictionary:
			return BusinessEngine.invest(w(), company_id, "modernize", rev * 0.03))
		_action(Loc.t("biz.expand_soe", {"amount": Loc.usd_bn(rev * 0.05)}), Loc.t("biz.expand_desc"), func() -> Dictionary:
			return BusinessEngine.invest(w(), company_id, "expand", rev * 0.05))
	var value := MarketEngine.equity_value(w(), co)
	if st > 0.0:
		var to := maxf(st - 0.25, 0.0) if st > 0.5 else 0.0
		_action(Loc.t("biz.privatize", {"value": Loc.pct(to, 0)}), Loc.t("biz.privatize_desc", {"amount": Loc.usd_bn((st - to) * value)}), func() -> Dictionary:
			return BusinessEngine.set_state_share(w(), company_id, to), true)
		_simulate(Loc.t("biz.privatize", {"value": Loc.pct(to, 0)}), str(co["name"]), to)
	if st < 0.51:
		_action(Loc.t("biz.nationalize"), Loc.t("biz.nationalize_desc", {"amount": Loc.usd_bn((0.51 - st) * value * 1.15)}), func() -> Dictionary:
			return BusinessEngine.set_state_share(w(), company_id, 0.51), true)
		_simulate(Loc.t("biz.nationalize"), str(co["name"]), 0.51)


## WORLD FORECAST: simulates a change of the state's stake before deciding it here.
func _simulate(action_title: String, co_name: String, share: float) -> void:
	var b := UiKit.ghost_button(Loc.t("forecast.simulate") + " · " + action_title, func() -> void:
		go(ForecastPage.open({"kind": "state_share", "company": company_id, "share": share, "name": co_name}, action_title + " · " + co_name, "company:" + company_id)))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(b)


func _action(title: String, desc: String, cb: Callable, danger: bool = false) -> void:
	var n := NavigationCard.new().setup("chevron", title, desc)
	n.pressed.connect(func() -> void:
		ConfirmSheet.ask(get_tree().current_scene, title, desc, Loc.t("biz.confirm"), func() -> void:
			var r: Dictionary = cb.call()
			var ok := bool(r.get("ok", false))
			var msg := Loc.t("biz.done") if ok else Loc.t(str(r.get("key", "biz.err_generic")))
			if ok and r.has("fiscal") and absf(float(r["fiscal"])) > 1e-6:
				msg += " " + Loc.t("biz.fiscal_effect", {"amount": Loc.usd_bn(float(r["fiscal"]))})
			EventBus.notification_posted.emit({"type": "business", "key": "biz.player_action", "country": w().player_id,
				"severity": "good" if ok else "bad", "args": {"text": msg}})
			EventBus.state_changed.emit(), danger))
	body.add_child(n)
