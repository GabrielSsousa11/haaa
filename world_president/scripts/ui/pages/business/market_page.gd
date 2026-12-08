class_name MarketPage
extends ShellPage
## WORLD MARKET interface (6.10), in the Economy department:
##   market                overview: national index, chart 7d..all, state,
##                         WORLD ADVISOR analysis, shortcuts
##   market_international  every simulated index
##   market_listed         listed companies (search)
##   market_sectors        performance by sector
##   market_movers         biggest gains and losses (day / week / month)
##   market_flows          capital flows (indicator) and FDI under way
##   market_history        financial events and yearly returns
## Prices after the start of the match are simulated: every page says so.
## The player reads the market; prices are never set by the player.

const SUBPAGES := ["market_international", "market_listed", "market_sectors", "market_movers", "market_flows", "market_history"]

static var selected := ""   # index shown by every market page (country id or WORLD)

var mode := "market"
var _query := ""
var _period := "week"
var _list_box: VBoxContainer


func setup_mode(m: String) -> MarketPage:
	mode = m
	return self


func _key() -> String:
	var world := w()
	if selected == "" or MarketEngine.index_of(world, selected).is_empty():
		selected = world.player_id if not MarketEngine.index_of(world, world.player_id).is_empty() else "WORLD"
	return selected


func build() -> void:
	body.add_child(StatusBadge.new().setup(Loc.t("market.simulated_badge"), "info"))
	match mode:
		"market":
			_overview()
		"market_international":
			_international()
		"market_listed":
			_listed()
		"market_sectors":
			_sectors()
		"market_movers":
			_movers()
		"market_flows":
			_flows()
		"market_history":
			_history()
	body.add_child(UiKit.paragraph(Loc.t("market.disclaimer"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _index_selector() -> void:
	var world := w()
	var keys: Array = [world.player_id, "WORLD"]
	for k in MarketEngine.fin(world).get("indices", {}).keys():
		if not k in keys:
			keys.append(k)
	keys = keys.filter(func(k: String) -> bool: return not MarketEngine.index_of(world, k).is_empty())
	if keys.is_empty():
		return
	var opt := UiKit.option(keys.map(func(k: String) -> String: return BizUi.index_name(k)), keys.find(_key()))
	opt.fit_to_longest_item = false
	opt.clip_text = true
	opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt.item_selected.connect(func(i: int) -> void:
		selected = str(keys[i])
		update())
	body.add_child(opt)


# --- Overview ----------------------------------------------------------------------------------
func _overview() -> void:
	var world := w()
	var c := p()
	body.add_child(UiKit.muted(Loc.t("market.intro")))
	if MarketEngine.index_of(world, c.id).is_empty():
		var a := AlertCard.new().setup("info", Loc.t("market.no_exchange"))
		a.line(Loc.t("market.fin_confidence", {"value": Loc.num(c.confidence_business * 100.0, 0)}))
		body.add_child(a)
	if MarketEngine.fin(world).get("indices", {}).is_empty():
		body.add_child(UiKit.empty_state(Loc.t("market.none")))
		return
	_index_selector()
	var key := _key()
	var ix := MarketEngine.index_of(world, key)
	var v := float(ix["value"])
	var dh: Array = ix.get("dhist", [v])
	var g := card_grid(150)
	body.add_child(g)
	g.add_child(MetricCard.new().setup(BizUi.index_name(key), Loc.num(v, 0), MarketAnalysis.ret(dh, 1), true, true, Loc.t("market.today"), true))
	g.add_child(MetricCard.new().setup(Loc.t("market.week_change"), Loc.signed_pct(MarketAnalysis.ret(dh, 5)), MarketAnalysis.ret(dh, 5), true, false))
	g.add_child(MetricCard.new().setup(Loc.t("market.year_change"), Loc.signed_pct(MarketAnalysis.ret(ix["hist"], 52)), MarketAnalysis.ret(ix["hist"], 52), true, false))
	g.add_child(MetricCard.new().setup(Loc.t("market.total_return"), Loc.num(float(ix["tr"]), 0), 0.0, true, false, Loc.t("market.tr_note")))
	g.add_child(MetricCard.new().setup(Loc.t("market.valuation"), Loc.num(float(ix["fund_ratio"]), 2), 0.0, false, false, Loc.t("market.valuation_note")))
	g.add_child(MetricCard.new().setup(Loc.t("market.members"), str(ix["members"].size()), 0.0, true, false, Loc.t("market.cap_weighted")))
	body.add_child(StatusBadge.new().setup(Loc.t("market.state." + str(ix["state"])), "good" if ix["state"] == "normal" else "warn"))
	body.add_child(MarketChart.new().setup(BizUi.index_name(key), dh, ix["hist"], ix.get("mhist", ix["hist"]), UiKit.ACCENT))
	if str(ix.get("ref", "")) != "":
		body.add_child(UiKit.paragraph(Loc.t("market.ref_note", {"ref": str(ix["ref"])}), UiTokens.MIN_TEXT, UiKit.MUTED))
	# WORLD ADVISOR analysis.
	body.add_child(UiKit.section_header(Loc.t("market.advisor")))
	var fs := MarketAnalysis.findings(world, c.id)
	for f in fs.slice(0, 5):
		body.add_child(UiKit.label("• " + finding_text(f), UiTokens.SECONDARY, UiKit.severity_color(str(f[0]))))
	if fs.size() > 5:
		var more := UiKit.ghost_button(Loc.t("market.advisor_more"), _advisor_sheet)
		body.add_child(more)
	body.add_child(UiKit.section_header(Loc.t("dept.areas")))
	for r in SUBPAGES:
		var n := NavigationCard.new().setup(Routes.icon(r), Routes.title(r), Routes.description(r))
		n.pressed.connect(go.bind(r))
		body.add_child(n)


## Formats one MarketAnalysis finding: numeric args arrive as [format, value].
static func finding_text(f: Array) -> String:
	var args := {}
	for k in (f[2] as Dictionary):
		var v: Variant = f[2][k]
		if v is Array:
			var x := float(v[1])
			match str(v[0]):
				"signed_pct": args[k] = Loc.signed_pct(x)
				"signed_pct2": args[k] = Loc.signed_pct(x, 2)
				"pp2": args[k] = Loc.pp(x, 2)
				"num2": args[k] = Loc.num(x, 2)
				"pp": args[k] = Loc.pp(x)
				"pct0": args[k] = Loc.pct(x, 0)
				"usd_bn": args[k] = Loc.usd_bn(x)
				_: args[k] = Loc.pct(x)
		else:
			args[k] = v
	return Loc.t(str(f[1]), args)


func _advisor_sheet() -> void:
	var s := ActionSheet.open_on(get_tree().current_scene, Loc.t("market.advisor"))
	for f in MarketAnalysis.findings(w(), w().player_id):
		s.content.add_child(UiKit.paragraph("• " + finding_text(f), UiTokens.SECONDARY, UiKit.severity_color(str(f[0]))))
	s.content.add_child(UiKit.paragraph(Loc.t("market.an.note"), UiTokens.MIN_TEXT, UiKit.MUTED))


# --- International markets ------------------------------------------------------------------------
func _international() -> void:
	var world := w()
	body.add_child(UiKit.muted(Loc.t("market.intl_intro")))
	var rows: Array = []
	for k in MarketEngine.fin(world).get("indices", {}):
		var ix: Dictionary = MarketEngine.fin(world)["indices"][k]
		if bool(ix.get("inactive", false)):
			continue
		rows.append({"id": k, "name": BizUi.index_name(k), "value": float(ix["value"]), "w": MarketAnalysis.ret(ix.get("dhist", []), 5),
			"y": MarketAnalysis.ret(ix["hist"], 52), "state": Loc.t("market.state." + str(ix["state"]))})
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("market.index")},
		{"key": "value", "title": Loc.t("market.points"), "right": true, "format": func(x: float) -> String: return Loc.num(x, 0)},
		{"key": "w", "title": Loc.t("market.in_week"), "right": true, "format": func(x: float) -> String: return Loc.signed_pct(x)},
		{"key": "y", "title": Loc.t("market.in_year"), "right": true, "format": func(x: float) -> String: return Loc.signed_pct(x)},
		{"key": "state", "title": Loc.t("market.state_col")},
	], rows, func(r: Dictionary) -> void:
		selected = str(r["id"])
		go("market"), "value"))


# --- Listed companies ----------------------------------------------------------------------------
func _listed() -> void:
	_index_selector()
	var search := LineEdit.new()
	search.placeholder_text = Loc.t("biz.search")
	search.text = _query
	search.custom_minimum_size = Vector2(200, UiKit.TOUCH)
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.text_submitted.connect(func(t: String) -> void:
		_query = t
		_fill_listed())
	search.text_changed.connect(func(t: String) -> void:
		if t == "":
			_query = ""
			_fill_listed())
	body.add_child(search)
	_list_box = UiKit.vbox(8)
	body.add_child(_list_box)
	_fill_listed()


func _fill_listed() -> void:
	UiKit.clear(_list_box)
	var world := w()
	var q := _query.strip_edges().to_lower()
	var rows: Array = []
	for qt in MarketEngine.ranking(world, _key(), "mcap", 500):
		var co := BusinessEngine.company(world, qt["id"])
		if q != "" and not str(co["name"]).to_lower().contains(q) and not BizUi.sector_name(co["sector"]).to_lower().contains(q):
			continue
		rows.append({"id": qt["id"], "name": co["name"], "sector": BizUi.sector_name(co["sector"]), "price": qt["price"],
			"chg": qt["change_w"], "mcap": qt["mcap"], "pe": qt["pe"], "dy": qt["dy"]})
	_list_box.add_child(UiKit.muted(Loc.t("biz.count", {"n": rows.size()})))
	_list_box.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("biz.company")},
		{"key": "sector", "title": Loc.t("biz.sector")},
		{"key": "price", "title": Loc.t("market.price"), "right": true, "format": func(x: float) -> String: return Loc.num(x, 2)},
		{"key": "chg", "title": Loc.t("market.in_week"), "right": true, "format": func(x: float) -> String: return Loc.signed_pct(x)},
		{"key": "mcap", "title": Loc.t("market.mcap"), "right": true, "format": func(x: float) -> String: return Loc.usd_bn(x)},
		{"key": "pe", "title": Loc.t("market.pe"), "right": true, "format": func(x: float) -> String: return Loc.num(x, 1) if x > 0.0 else "—"},
		{"key": "dy", "title": Loc.t("market.dy"), "right": true, "format": func(x: float) -> String: return Loc.pct(x, 1)},
	], rows, func(r: Dictionary) -> void: go("company:" + str(r["id"])), "mcap"))


# --- Sectors -------------------------------------------------------------------------------------
func _sectors() -> void:
	_index_selector()
	body.add_child(UiKit.muted(Loc.t("market.sectors_intro")))
	var rows: Array = []
	for s in MarketAnalysis.sectors(w(), _key()):
		rows.append({"name": BizUi.sector_name(s["sector"]), "n": s["n"], "mcap": s["mcap"], "m": s["m"], "y": s["y"]})
	if rows.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("market.none")))
		return
	for r in rows.slice(0, 12):
		var mv := float(r["m"])
		body.add_child(ProgressMeter.new().setup("%s: %s (%s)" % [r["name"], Loc.signed_pct(mv), Loc.t("market.in_month")],
			clampf(0.5 + mv * 2.5, 0.0, 1.0), UiKit.GOOD if mv >= 0.0 else UiKit.BAD))
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("biz.sector")},
		{"key": "n", "title": Loc.t("biz.companies"), "right": true, "format": func(x: Variant) -> String: return str(int(x))},
		{"key": "mcap", "title": Loc.t("market.mcap"), "right": true, "format": func(x: float) -> String: return Loc.usd_bn(x)},
		{"key": "m", "title": Loc.t("market.in_month"), "right": true, "format": func(x: float) -> String: return Loc.signed_pct(x)},
		{"key": "y", "title": Loc.t("market.in_year"), "right": true, "format": func(x: float) -> String: return Loc.signed_pct(x)},
	], rows, Callable(), "mcap"))


# --- Movers --------------------------------------------------------------------------------------
func _movers() -> void:
	_index_selector()
	var periods := ["day", "week", "month"]
	var po := UiKit.option(periods.map(func(x: String) -> String: return Loc.t("market.period." + x)), periods.find(_period))
	po.item_selected.connect(func(i: int) -> void:
		_period = str(periods[i])
		update())
	body.add_child(po)
	var n := {"day": 1, "week": 5, "month": 22}[_period] as int
	var rows: Array = []
	for id in MarketEngine.fin(w()).get("assets", {}):
		var a: Dictionary = MarketEngine.fin(w())["assets"][id]
		if bool(a["listed"]) and (_key() == "WORLD" or a["country"] == _key()):
			rows.append([id, MarketAnalysis.ret(a.get("dhist", []), n), float(a["price"])])
	rows.sort_custom(func(x: Array, y: Array) -> bool: return float(x[1]) > float(y[1]))
	body.add_child(UiKit.section_header(Loc.t("market.gainers")))
	for r in rows.slice(0, 5):
		body.add_child(_mover_card(r))
	body.add_child(UiKit.section_header(Loc.t("market.losers")))
	for i in range(rows.size() - 1, maxi(rows.size() - 6, -1), -1):
		body.add_child(_mover_card(rows[i]))


func _mover_card(r: Array) -> NavigationCard:
	var co := BusinessEngine.company(w(), r[0])
	var chg := float(r[1])
	var n := NavigationCard.new().setup("chart", str(co["name"]), "%s · %s" % [BizUi.sector_name(co["sector"]), Loc.num(float(r[2]), 2)],
		Loc.signed_pct(chg), "good" if chg >= 0.0 else "bad")
	n.pressed.connect(go.bind("company:" + str(r[0])))
	return n


# --- Capital flows -------------------------------------------------------------------------------
func _flows() -> void:
	var world := w()
	var c := p()
	body.add_child(UiKit.muted(Loc.t("market.flows_intro")))
	var fl := MarketEngine.flows_of(world, c.id)
	var g := card_grid(150)
	body.add_child(g)
	var last: Array = fl[-1] if not fl.is_empty() else [0, 0.0, 0.0]
	g.add_child(MetricCard.new().setup(Loc.t("market.portfolio_flows"), Loc.usd_bn(float(last[1])), float(last[1]), true, false, Loc.t("market.annualised")))
	g.add_child(MetricCard.new().setup(Loc.t("market.fdi_flows"), Loc.usd_bn(float(last[2])), 0.0, true, false, Loc.t("market.annualised")))
	g.add_child(MetricCard.new().setup(Loc.t("market.risk_premium"), Loc.pct(c.risk_premium, 2), c.risk_premium - c.reference_risk_premium, false, true))
	g.add_child(MetricCard.new().setup(Loc.t("dept.reserves"), Loc.usd_bn(c.reserves_usd), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("market.current_account"), Loc.usd_bn(c.current_account / maxf(c.fx, 1e-9)), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("market.fx"), Loc.num(c.fx, 2), 0.0, false, false, c.currency))
	if fl.size() >= 2:
		var pf: Array = fl.map(func(x: Array) -> float: return float(x[1]))
		body.add_child(EconomicChart.new().setup(Loc.t("market.portfolio_flows"), pf, UiKit.INFO, 0.0, "usd_bn", true, int(fl[0][0])))
	body.add_child(UiKit.paragraph(Loc.t("market.flows_note"), UiTokens.MIN_TEXT, UiKit.MUTED))


# --- History -------------------------------------------------------------------------------------
func _history() -> void:
	_index_selector()
	var world := w()
	var key := _key()
	var ix := MarketEngine.index_of(world, key)
	if ix.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("market.none")))
		return
	var mh: Array = ix.get("mhist", [])
	if mh.size() >= 2:
		body.add_child(MarketChart.new().setup(BizUi.index_name(key), ix.get("dhist", []), ix["hist"], mh, UiKit.ACCENT, "all"))
	# Yearly returns from the monthly series (12 points per year).
	body.add_child(UiKit.section_header(Loc.t("market.yearly")))
	var start_year := int(SimCalendar.date_of(int(BusinessEngine.ensure(world).get("started_day", 0)))["year"])
	var i := 0
	var year := start_year
	while i + 1 < mh.size():
		var j := mini(i + 12, mh.size() - 1)
		var r := float(mh[j]) / maxf(float(mh[i]), 1e-9) - 1.0
		var partial := j - i < 12
		body.add_child(UiKit.label("%d%s: %s" % [year, " (" + Loc.t("market.partial") + ")" if partial else "", Loc.signed_pct(r)],
			UiTokens.SECONDARY, UiKit.GOOD if r >= 0.0 else UiKit.BAD))
		i = j
		year += 1
	body.add_child(UiKit.section_header(Loc.t("market.events")))
	var evs: Array = MarketEngine.fin(world)["events"].filter(func(e: Dictionary) -> bool: return e["index"] == key)
	if evs.is_empty():
		body.add_child(UiKit.muted(Loc.t("market.no_events")))
	for k in range(evs.size() - 1, maxi(evs.size() - 30, 0) - 1, -1):
		var e: Dictionary = evs[k]
		var dt := SimCalendar.date_of(int(e["day"]))
		body.add_child(UiKit.label("%02d/%02d/%d · %s · %s %s" % [int(dt["day"]), int(dt["month"]), int(dt["year"]), Loc.t("market.ev." + str(e["event"])),
			Loc.num(float(e["value"]), 0), Loc.t("market.points")], UiTokens.SECONDARY, UiKit.TEXT))
