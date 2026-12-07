class_name HomePage
extends ShellPage
## Presidential cabinet (new home): approval card with popularity bar, trend
## and the top alerts; summary indicators (tap for details); the 8
## departments as large cards; favourites and recent pages. Monthly updates
## change values in place instead of rebuilding the page.

const SUMMARY := ["gdp", "growth", "inflation", "unemployment", "debt", "policy_rate", "balance"]

var _approval_value: Label
var _approval_trend: Label
var _approval_bar: ProgressMeter
var _alerts_box: VBoxContainer
var _cards := {}
var _depts := {}
var _quick: VBoxContainer


func build() -> void:
	route = "home"
	var c := p()
	body.add_child(_approval_card(c))
	body.add_child(UiKit.section_header(Loc.t("home.indicators")))
	var g := card_grid(150)
	body.add_child(g)
	_cards.clear()
	for id in SUMMARY:
		var mc := Indicators.card(c, id)
		mc.on_tap(go.bind("metric:" + id))
		mc.tooltip_text = Indicators.fmt_full(id, Indicators.value(c, id))
		g.add_child(mc)
		_cards[id] = mc
	body.add_child(UiKit.section_header(Loc.t("home.departments")))
	var dg := card_grid(150)
	body.add_child(dg)
	_depts.clear()
	var alerts := AdvisorPresenter.alerts_by_department()
	for d in Routes.DEPT_ORDER:
		var dc := DepartmentCard.new().setup(Routes.DEPARTMENTS[d]["icon"], Loc.t("dept." + d), DepartmentPage.status_line(d), int(alerts.get(d, 0)))
		dc.pressed.connect(go.bind("dept:" + d))
		dg.add_child(dc)
		_depts[d] = dc
	_quick = UiKit.vbox(8)
	body.add_child(_quick)
	_fill_quick()


func _approval_card(c: CountryState) -> Control:
	var card := UiKit.card()
	var v := UiKit.vbox(8)
	card.add_child(v)
	var top := UiKit.hbox(10)
	v.add_child(top)
	var tv := UiKit.vbox(2)
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(tv)
	tv.add_child(UiKit.label(Loc.t("home.approval"), UiTokens.SECONDARY, UiKit.MUTED))
	_approval_value = UiKit.label("", UiTokens.METRIC_MAIN, UiKit.TEXT, "bold")
	tv.add_child(_approval_value)
	_approval_trend = UiKit.label("", UiTokens.SECONDARY, UiKit.MUTED)
	tv.add_child(_approval_trend)
	top.add_child(UiKit.icon_button("chart", Loc.t("metric.approval"), go.bind("metric:approval")))
	_approval_bar = ProgressMeter.new().setup(Loc.t("home.popularity"), c.approval, UiKit.ACCENT, 16)
	v.add_child(_approval_bar)
	_alerts_box = UiKit.vbox(8)
	v.add_child(_alerts_box)
	_update_approval(c)
	return card


func _update_approval(c: CountryState) -> void:
	_approval_value.text = Loc.pct(c.approval, 0)
	var d := Indicators.delta(c, "approval")
	_approval_trend.text = Loc.t("home.trend_" + ("up" if d > 0.001 else ("down" if d < -0.001 else "flat")), {"value": Loc.pp(d)})
	_approval_trend.add_theme_color_override("font_color", UiKit.trend_color(d, true) if absf(d) > 0.001 else UiKit.MUTED)
	_approval_bar.set_value(c.approval)
	UiKit.clear(_alerts_box)
	var pending := GameManager.pending_events()
	if not pending.is_empty():
		var a := AlertCard.new().setup("bad", Loc.t("home.decisions_pending", {"n": pending.size()}))
		a.action(Loc.t("home.decide_now"), go.bind("cabinet"), true)
		_alerts_box.add_child(a)
	var shown := 0
	for i in GameManager.advisor():
		if shown >= 2:
			break
		if str(i["key"]) == "advisor.events_pending":
			continue
		shown += 1
		var sev := "bad" if str(i["severity"]) == "bad" else "warn"
		var a2 := AlertCard.new().setup(sev, AdvisorPresenter.title_of(i))
		var scr := str(i["screen"])
		a2.action(Loc.t("advisor.open", {"screen": Routes.title(scr)}), go.bind(scr))
		_alerts_box.add_child(a2)
	if pending.is_empty() and shown == 0:
		_alerts_box.add_child(StatusBadge.new().setup(Loc.t("advisor.all_good"), "good"))
	else:
		var all := UiKit.ghost_button(Loc.t("home.all_alerts"), go.bind("advisor"))
		all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_alerts_box.add_child(all)


func _fill_quick() -> void:
	UiKit.clear(_quick)
	if not UiSettings.favorites.is_empty():
		_quick.add_child(UiKit.section_header(Loc.t("home.favorites")))
		for r in UiSettings.favorites:
			var n := NavigationCard.new().setup(Routes.icon(r), Routes.title(r), "", "★", "warn")
			n.pressed.connect(go.bind(r))
			_quick.add_child(n)
	var rec := UiSettings.recent.filter(func(r: String) -> bool: return r != "home" and not r in UiSettings.favorites)
	if not rec.is_empty():
		_quick.add_child(UiKit.section_header(Loc.t("home.recent")))
		for r in rec.slice(0, 4):
			var n2 := NavigationCard.new().setup(Routes.icon(r), Routes.title(r))
			n2.pressed.connect(go.bind(r))
			_quick.add_child(n2)


## Selective update: values in place, alerts and department badges refreshed.
func update() -> void:
	var c := p()
	if c == null:
		return
	_update_approval(c)
	for id in _cards:
		Indicators.update_card(_cards[id], c, id)
		(_cards[id] as Control).tooltip_text = Indicators.fmt_full(id, Indicators.value(c, id))
	var alerts := AdvisorPresenter.alerts_by_department()
	for d in _depts:
		(_depts[d] as DepartmentCard).set_status(DepartmentPage.status_line(d), int(alerts.get(d, 0)))
	_fill_quick()
