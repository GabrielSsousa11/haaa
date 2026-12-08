class_name SocialEditorPanel
extends GamePanel
## Social programme editor (dedicated page). Separates who receives
## (beneficiaries and rules), how much (monthly value), what it costs
## (monthly, annual, administrative, share of GDP), how it is paid for and
## the projected impacts. Values are validated by SocietyEngine and the
## projection comes from ProjectionService; nothing is computed here.

var _form := {}
var _cost_cards := {}
var _error: Label
var _impact: VBoxContainer
var _collect: Callable


func refresh() -> void:
	begin("nav.social_editor", "society.editor_intro")
	var c := p()
	var types: Array = SectorCatalog.SOCIAL_POLICIES.keys()
	# 1. Programme
	section(Loc.t("society.section_program"))
	var box := UiKit.card()
	body.add_child(box)
	var v := UiKit.vbox(8)
	box.add_child(v)
	v.add_child(UiKit.label(Loc.t("society.type"), UiTokens.SECONDARY, UiKit.MUTED))
	var type_opt := UiKit.option(types.map(func(t: String) -> String: return Loc.t("social.type." + t)), types.find(str(_form.get("type", "cash_transfer"))))
	type_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(type_opt)
	var name := LineEdit.new()
	name.placeholder_text = Loc.t("society.name")
	name.text = str(_form.get("name", ""))
	name.custom_minimum_size = Vector2(0, UiKit.TOUCH)
	v.add_child(name)
	# 2. Beneficiaries and rules
	section(Loc.t("society.section_beneficiaries"))
	var bbox := UiKit.card()
	body.add_child(bbox)
	var bv := UiKit.vbox(10)
	bbox.add_child(bv)
	var probe := {"type": types[type_opt.selected], "income_max": str(_form.get("income_max", "poor")), "beneficiaries": 1.0, "monthly_value": 1.0}
	var elig := SocietyEngine.eligible(c, probe)
	bv.add_child(UiKit.muted(Loc.t("society.eligible_now", {"n": Loc.grouped(elig)})))
	var ben := UiKit.slider_row(bv, Loc.t("society.beneficiaries"), 0.0, maxf(elig, 1.0), maxf(elig / 200.0, 1.0),
		minf(float(_form.get("beneficiaries", elig * 0.3)), elig), func(x: float) -> String: return Loc.grouped(x))
	var age_min := UiKit.slider_row(bv, Loc.t("society.age_min"), 0, 100, 1, float(_form.get("age_min", 0)), func(x: float) -> String: return str(int(x)))
	var age_max := UiKit.slider_row(bv, Loc.t("society.age_max"), 0, 100, 1, float(_form.get("age_max", 100)), func(x: float) -> String: return str(int(x)))
	var opts := {}
	var add_opt := func(parent: Control, key: String, arr: Array, prefix: String) -> void:
		parent.add_child(UiKit.label(Loc.t("society." + key), UiTokens.SECONDARY, UiKit.MUTED))
		var o := UiKit.option(arr.map(func(x: String) -> String: return Loc.t(prefix + x)), maxi(0, arr.find(str(_form.get(key, arr[0])))))
		o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		parent.add_child(o)
		opts[key] = [o, arr]
	add_opt.call(bv, "income_max", SocietyEngine.INCOME_LEVELS, "income.")
	add_opt.call(bv, "region", SectorCatalog.REGIONS, "region.")
	add_opt.call(bv, "conditionality", SectorCatalog.CONDITIONALITIES, "cond.")
	# 3. Value
	section(Loc.t("society.section_value"))
	var vbox2 := UiKit.card()
	body.add_child(vbox2)
	var vv := UiKit.vbox(10)
	vbox2.add_child(vv)
	var per_capita_month := c.lcu_per_usd * c.gdp_per_capita_usd() / 12.0
	var sym := Loc.currency_symbol(c.currency)
	var val := UiKit.slider_row(vv, Loc.t("society.monthly_value", {"currency": c.currency}), 0.0, maxf(per_capita_month * 0.5, 1.0),
		maxf(per_capita_month / 500.0, 0.01), float(_form.get("monthly_value", per_capita_month * 0.05)), func(x: float) -> String: return sym + " " + Loc.grouped(x))
	var months := UiKit.slider_row(vv, Loc.t("society.months"), 1, 13, 1, float(_form.get("months_per_year", 12)), func(x: float) -> String: return str(int(x)))
	var dur := UiKit.slider_row(vv, Loc.t("society.duration"), 0, 120, 6, float(_form.get("duration_months", 0)),
		func(x: float) -> String: return Loc.t("society.permanent") if x <= 0 else Loc.t("society.n_months", {"n": int(x)}))
	add_opt.call(vv, "indexation", SectorCatalog.INDEXATION, "index.")
	# 4. Cost
	section(Loc.t("society.section_cost"))
	var cg := GridContainer.new()
	cg.columns = 2
	cg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cg.add_theme_constant_override("h_separation", UiTokens.GAP)
	cg.add_theme_constant_override("v_separation", UiTokens.GAP)
	body.add_child(cg)
	_cost_cards.clear()
	for k in ["monthly", "annual", "admin", "gdp"]:
		var mc := MetricCard.new().setup(Loc.t("society.cost_" + k), "—", 0.0, true, false)
		cg.add_child(mc)
		_cost_cards[k] = mc
	_error = UiKit.label("", UiTokens.BODY, UiKit.BAD)
	_error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error.visible = false
	body.add_child(_error)
	# 5. Funding
	section(Loc.t("society.section_funding"))
	var fbox := UiKit.card()
	body.add_child(fbox)
	var fv := UiKit.vbox(6)
	fbox.add_child(fv)
	add_opt.call(fv, "funding", ["debt", "taxes", "cuts"], "funding.")
	# 6. Projected impacts
	section(Loc.t("society.section_impact"))
	_impact = UiKit.vbox(6)
	body.add_child(_impact)
	var collect := func() -> Dictionary:
		var d := {"type": types[type_opt.selected], "name": name.text, "beneficiaries": floorf(ben.value), "monthly_value": val.value,
			"months_per_year": int(months.value), "duration_months": int(dur.value), "age_min": int(age_min.value), "age_max": int(age_max.value)}
		for k in opts:
			d[k] = opts[k][1][opts[k][0].selected]
		return d
	_collect = collect
	var update := func() -> void:
		var d: Dictionary = collect.call()
		_form = d
		_update_cost(c, d)
	for s in [ben, val, months, dur, age_min, age_max]:
		s.value_changed.connect(func(_x: float) -> void: update.call())
	for k in opts:
		opts[k][0].item_selected.connect(func(_i: int) -> void:
			update.call()
			if k == "income_max":
				call_deferred("refresh"))
	type_opt.item_selected.connect(func(_i: int) -> void:
		_form = collect.call()
		call_deferred("refresh"))
	update.call()
	var prev := UiKit.button(Loc.t("editor.preview_impact"), _project)
	prev.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_impact.add_child(prev)
	var sim := UiKit.button(Loc.t("forecast.simulate"), func() -> void:
		var d: Dictionary = _collect.call()
		if not GameManager.preview_social_program(d)["ok"]:
			return
		var title: String = d["name"] if str(d["name"]) != "" else Loc.t("social.type." + str(d["type"]))
		navigate_to.emit(ForecastPage.open({"kind": "changes", "changes": {"social_program": d}}, title, "social_editor")))
	sim.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_impact.add_child(sim)
	var submit := UiKit.primary_button(Loc.t("society.submit"), func() -> void:
		confirm(Loc.t("society.submit"), Loc.t("editor.confirm_text"), Loc.t("society.submit"), _submit))
	submit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(submit)
	var cancel := UiKit.ghost_button(Loc.t("editor.discard"), func() -> void:
		_form = {}
		refresh())
	cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(cancel)


func _update_cost(c: CountryState, d: Dictionary) -> void:
	var r := GameManager.preview_social_program(d)
	if r["ok"]:
		var cost: Dictionary = r["cost"]
		var per_month := float(cost["total"]) / maxf(float(cost.get("months", 12)), 1.0)
		(_cost_cards["monthly"] as MetricCard).set_value(Loc.money(per_month / 1e9, c.currency), 0.0, "", false)
		(_cost_cards["annual"] as MetricCard).set_value(Loc.money(float(cost["total"]) / 1e9, c.currency), 0.0, "", false)
		(_cost_cards["admin"] as MetricCard).set_value(Loc.money(float(cost["admin"]) / 1e9, c.currency), 0.0, "", false)
		(_cost_cards["gdp"] as MetricCard).set_value(Loc.pct(float(r["cost_ratio"]), 2), 0.0, "", false)
		(_cost_cards["annual"] as Control).tooltip_text = Loc.money_full(float(cost["total"]) / 1e9, c.currency)
		_error.visible = false
	else:
		for k in _cost_cards:
			(_cost_cards[k] as MetricCard).set_value("—", 0.0, "", false)
		_error.text = Loc.t(str(r["error"]), {"eligible": Loc.grouped(float(r.get("eligible", 0.0)))})
		_error.visible = true


func _project() -> void:
	var d: Dictionary = _collect.call()
	var r := GameManager.preview_social_program(d)
	for ch in _impact.get_children():
		if ch is PanelContainer:
			ch.queue_free()
	if not r["ok"]:
		return
	var holder := UiKit.vbox(6)
	var card := PanelContainer.new()
	card.add_child(holder)
	_impact.add_child(card)
	ProjectionView.render(holder, GameManager.project({"social_program": d}, 24))


func _submit() -> void:
	var d: Dictionary = _collect.call()
	var title: String = d["name"] if str(d["name"]) != "" else Loc.t("social.type." + str(d["type"]))
	var r := GameManager.submit_social_program(title, d)
	show_result(r)
	if r.get("ok", false):
		_form = {}
