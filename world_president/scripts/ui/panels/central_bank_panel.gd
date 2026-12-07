class_name CentralBankPanel
extends GamePanel
## Monetary policy. The player sets the rate only where the central bank has
## little autonomy; otherwise the bank decides and autonomy can be changed by law.

var _rate_slider: HSlider
var _rate_label: Label


func refresh() -> void:
	UiKit.clear(body)
	var c := p()
	section(Loc.t("cb.title"))
	var g := grid()
	UiKit.stat(g, Loc.t("ind.policy_rate"), Loc.pct(c.policy_rate, 2))
	UiKit.stat(g, Loc.t("cb.rule_rate"), Loc.pct(MonetaryEngine.taylor_target(c), 2))
	UiKit.stat(g, Loc.t("ind.inflation"), Loc.pct(c.inflation))
	UiKit.stat(g, Loc.t("ind.inflation_expected"), Loc.pct(c.inflation_expected))
	UiKit.stat(g, Loc.t("ind.inflation_target"), Loc.pct(c.inflation_target))
	UiKit.stat(g, Loc.t("ind.real_rate"), Loc.pct(c.real_interest_rate(), 2))
	UiKit.stat(g, Loc.t("ind.output_gap"), Loc.signed_pct(c.output_gap))
	UiKit.stat(g, Loc.t("cb.credibility"), Loc.num(c.credibility * 100.0, 0))
	UiKit.stat(g, Loc.t("cb.independence"), Loc.num(c.cb_independence * 100.0, 0))
	if not c.controls_own_rate():
		body.add_child(UiKit.muted(Loc.t("cb.no_autonomy_" + c.monetary_regime, {"currency": c.currency}), 16))
		return
	body.add_child(UiKit.muted(Loc.t("cb.rule_note"), 15))
	if MonetaryEngine.player_controls_rate(c):
		section(Loc.t("cb.set_rate"))
		var row := UiKit.hbox()
		_rate_slider = HSlider.new()
		_rate_slider.min_value = 0.0
		_rate_slider.max_value = maxf(0.5, c.policy_rate * 2.0)
		_rate_slider.step = 0.0025
		_rate_slider.value = c.player_rate_request if c.player_rate_request >= 0.0 else c.policy_rate
		_rate_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_rate_slider.custom_minimum_size = Vector2(0, UiKit.TOUCH)
		_rate_label = UiKit.label(Loc.pct(_rate_slider.value, 2), 18, UiKit.ACCENT)
		_rate_slider.value_changed.connect(func(v: float) -> void: _rate_label.text = Loc.pct(v, 2))
		row.add_child(_rate_slider)
		row.add_child(_rate_label)
		body.add_child(row)
		body.add_child(UiKit.primary_button(Loc.t("cb.apply"), func() -> void: GameManager.set_rate_request(_rate_slider.value)))
		body.add_child(UiKit.muted(Loc.t("cb.lag_note"), 14))
	else:
		body.add_child(UiKit.label(Loc.t("cb.autonomous"), 17, UiKit.INFO))
	section(Loc.t("cb.reform"))
	body.add_child(UiKit.muted(Loc.t("cb.reform_note"), 14))
	var r := UiKit.hbox()
	r.add_child(UiKit.button(Loc.t("cb.more_autonomy"), _propose.bind(minf(1.0, c.cb_independence + 0.3))))
	r.add_child(UiKit.button(Loc.t("cb.less_autonomy"), _propose.bind(maxf(0.0, c.cb_independence - 0.3))))
	body.add_child(r)


func _propose(value: float) -> void:
	var ch := {"cb_independence": value}
	var key := "cb.bill_more" if value > p().cb_independence else "cb.bill_less"
	GameManager.submit_package(Loc.t(key), "", ch)
