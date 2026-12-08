class_name BudgetPanel
extends GamePanel
## Taxes, spending by function and fiscal rule. The player edits a draft,
## sees a projection with an uncertainty band and the odds of approval, then
## sends it to the legislature (or decrees it, where the system allows).

const TAX_MAX := {"income": 0.6, "corporate": 0.5, "consumption": 0.35, "payroll": 0.4, "tariff": 0.6}

var _summary: GridContainer
var _draft_tax := {}
var _draft_sp := {}
var _value_labels := {}
var _cap_check: CheckBox
var _cap_spin: SpinBox
var _projection: VBoxContainer
var _built := false
var _default_box: HBoxContainer


func refresh() -> void:
	if not _built:
		_build()
	_update_summary()


func _reset_draft() -> void:
	_draft_tax = p().tax_rates.duplicate()
	_draft_sp = p().spending.duplicate()


func _build() -> void:
	_built = true
	UiKit.clear(body)
	_reset_draft()
	section(Loc.t("budget.summary"))
	_summary = grid()
	_default_box = UiKit.hbox()
	body.add_child(_default_box)
	section(Loc.t("budget.taxes"))
	body.add_child(UiKit.muted(Loc.t("budget.taxes_note"), 14))
	for k in CountryRepository.TAX_KEYS:
		_slider_row("tax", k, Loc.t("tax." + k), 0.0, float(TAX_MAX[k]), 0.005)
	section(Loc.t("budget.spending"))
	body.add_child(UiKit.muted(Loc.t("budget.spending_note"), 14))
	for k in CountryRepository.SPENDING_KEYS:
		_slider_row("sp", k, Loc.t("sp." + k), 0.0, maxf(0.25, float(p().spending.get(k, 0.0)) * 2.0), 0.001)
	section(Loc.t("budget.rule"))
	var rule := UiKit.flow()
	_cap_check = CheckBox.new()
	_cap_check.text = Loc.t("budget.cap")
	_cap_check.button_pressed = p().spending_cap_ratio > 0.0
	rule.add_child(_cap_check)
	_cap_spin = SpinBox.new()
	_cap_spin.min_value = 5.0
	_cap_spin.max_value = 70.0
	_cap_spin.step = 0.5
	_cap_spin.suffix = "% PIB" if Loc.locale != "en" else "% GDP"
	_cap_spin.value = (p().spending_cap_ratio if p().spending_cap_ratio > 0.0 else p().total_spending_share()) * 100.0
	rule.add_child(_cap_spin)
	body.add_child(rule)
	var actions := UiKit.flow()
	actions.add_child(UiKit.button(Loc.t("budget.reset"), _on_reset))
	actions.add_child(UiKit.button(Loc.t("budget.project"), _on_project))
	actions.add_child(UiKit.button(Loc.t("forecast.simulate"), _on_forecast))
	body.add_child(actions)
	var submit_text := Loc.t("budget.decree") if LegislativeEngine.uses_decree(p()) else Loc.t("budget.submit")
	var submit := UiKit.primary_button(submit_text, func() -> void:
		if _changes().is_empty():
			_on_submit()
			return
		ConfirmSheet.ask(get_tree().current_scene, submit_text, Loc.t("editor.confirm_text"), submit_text, _on_submit))
	submit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(submit)
	_projection = UiKit.vbox(6)
	body.add_child(_projection)


func _slider_row(kind: String, key: String, text: String, lo: float, hi: float, step: float) -> void:
	var draft := _draft_tax if kind == "tax" else _draft_sp
	var card := UiKit.card()
	body.add_child(card)
	var st := PolicyStepper.new().setup(text, lo, hi, step, float(draft[key]), func(_v: float) -> String: return _row_text(kind, key))
	card.add_child(st)
	_value_labels[kind + ":" + key] = st
	st.value_changed.connect(func(val: float) -> void:
		(_draft_tax if kind == "tax" else _draft_sp)[key] = val
		_update_row(kind, key))
	_update_row(kind, key)


## "current" or "current → draft" (display only).
func _row_text(kind: String, key: String) -> String:
	var cur := float((p().tax_rates if kind == "tax" else p().spending).get(key, 0.0))
	var new_v := float((_draft_tax if kind == "tax" else _draft_sp).get(key, cur))
	if absf(new_v - cur) < 1e-6:
		return Loc.pct(cur, 1)
	return "%s → %s" % [Loc.pct(cur, 1), Loc.pct(new_v, 1)]


func _update_row(kind: String, key: String) -> void:
	var st: PolicyStepper = _value_labels[kind + ":" + key]
	st.refresh_display()


func _update_summary() -> void:
	var c := p()
	UiKit.clear(_summary)
	UiKit.stat(_summary, Loc.t("ind.revenue"), Loc.pct(c.revenue_ratio()))
	UiKit.stat(_summary, Loc.t("ind.primary_spending"), Loc.pct(c.expenditure / maxf(c.nominal_gdp(), 1e-6)))
	UiKit.stat(_summary, Loc.t("ind.interest"), Loc.pct(c.interest_paid / maxf(c.nominal_gdp(), 1e-6)))
	UiKit.stat(_summary, Loc.t("ind.primary_balance"), Loc.signed_pct(c.primary_balance_ratio()), UiKit.GOOD if c.primary_balance >= 0 else UiKit.BAD)
	UiKit.stat(_summary, Loc.t("ind.nominal_balance"), Loc.signed_pct(c.nominal_balance_ratio()), UiKit.GOOD if c.nominal_balance >= 0 else UiKit.BAD)
	UiKit.stat(_summary, Loc.t("ind.debt"), Loc.pct(c.debt_ratio(), 1))
	UiKit.stat(_summary, Loc.t("ind.avg_debt_rate"), Loc.pct(c.avg_debt_rate, 2))
	UiKit.stat(_summary, Loc.t("ind.risk_premium"), Loc.pct(c.risk_premium, 2), UiKit.BAD if c.risk_premium > 0.06 else UiKit.TEXT)
	UiKit.clear(_default_box)
	if c.in_default or c.risk_premium > 0.15:
		var dw := UiKit.label(Loc.t("budget.default_warning"), 17, UiKit.BAD)
		dw.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dw.custom_minimum_size.x = 120
		_default_box.add_child(dw)
		_default_box.add_child(UiKit.button(Loc.t("budget.restructure"), func() -> void: GameManager.restructure_debt()))
	for k in _value_labels:
		var parts: PackedStringArray = k.split(":")
		_update_row(parts[0], parts[1])


func _changes() -> Dictionary:
	var ch := {}
	var tax := {}
	for k in _draft_tax:
		if absf(float(_draft_tax[k]) - float(p().tax_rates[k])) > 1e-6:
			tax[k] = _draft_tax[k]
	var sp := {}
	for k in _draft_sp:
		if absf(float(_draft_sp[k]) - float(p().spending[k])) > 1e-6:
			sp[k] = _draft_sp[k]
	if not tax.is_empty():
		ch["tax"] = tax
	if not sp.is_empty():
		ch["spending"] = sp
	var cap := _cap_spin.value / 100.0 if _cap_check.button_pressed else 0.0
	if absf(cap - p().spending_cap_ratio) > 1e-6:
		ch["spending_cap"] = cap
	return ch


func _on_reset() -> void:
	_built = false
	refresh()


func _on_project() -> void:
	var ch := _changes()
	UiKit.clear(_projection)
	if ch.is_empty():
		_projection.add_child(UiKit.muted(Loc.t("budget.no_changes")))
		return
	ProjectionView.render(_projection, GameManager.project(ch, 24))


## WORLD FORECAST: full simulation of the draft against the reference scenario.
func _on_forecast() -> void:
	var ch := _changes()
	if ch.is_empty():
		UiKit.clear(_projection)
		_projection.add_child(UiKit.muted(Loc.t("budget.no_changes")))
		return
	navigate_to.emit(ForecastPage.open({"kind": "changes", "changes": ch}, Loc.t("budget.bill_title", {"date": Loc.date_text(GameManager.world.day_index)}), "budget"))


func _on_submit() -> void:
	var ch := _changes()
	if ch.is_empty():
		UiKit.clear(_projection)
		_projection.add_child(UiKit.muted(Loc.t("budget.no_changes")))
		return
	var date := Loc.date_text(GameManager.world.day_index)
	GameManager.submit_package(Loc.t("budget.bill_title", {"date": date}), "", ch)
	_built = false
	refresh()
