class_name CentralBankPanel
extends GamePanel
## Monetary policy. The player sets the rate only where the central bank has
## little autonomy; otherwise the bank decides and autonomy can be changed by law.

var _rate_slider: HSlider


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
		var card := UiKit.card()
		body.add_child(card)
		var cur := c.player_rate_request if c.player_rate_request >= 0.0 else c.policy_rate
		var st := PolicyStepper.new().setup(Loc.t("cb.set_rate"), 0.0, maxf(0.5, c.policy_rate * 2.0), 0.0025, cur,
			func(v: float) -> String: return Loc.pct(v, 2) if absf(v - c.policy_rate) < 1e-6 else "%s → %s" % [Loc.pct(c.policy_rate, 2), Loc.pct(v, 2)])
		card.add_child(st)
		_rate_slider = st.slider
		var apply := UiKit.primary_button(Loc.t("cb.apply"), func() -> void:
			ConfirmSheet.ask(get_tree().current_scene, Loc.t("cb.apply"), Loc.t("cb.confirm_rate", {"value": Loc.pct(_rate_slider.value, 2)}),
				Loc.t("cb.apply"), func() -> void: GameManager.set_rate_request(_rate_slider.value)))
		apply.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_child(apply)
		body.add_child(UiKit.muted(Loc.t("cb.lag_note"), 14))
	else:
		body.add_child(UiKit.label(Loc.t("cb.autonomous"), 17, UiKit.INFO))
	section(Loc.t("cb.reform"))
	body.add_child(UiKit.muted(Loc.t("cb.reform_note"), 14))
	var r := UiKit.flow()
	for spec in [["cb.more_autonomy", minf(1.0, c.cb_independence + 0.3)], ["cb.less_autonomy", maxf(0.0, c.cb_independence - 0.3)]]:
		var val: float = spec[1]
		r.add_child(UiKit.button(Loc.t(spec[0]), func() -> void:
			ConfirmSheet.ask(get_tree().current_scene, Loc.t(spec[0]), Loc.t("editor.confirm_text"), Loc.t("laws.propose"), _propose.bind(val))))
	body.add_child(r)


func _propose(value: float) -> void:
	var ch := {"cb_independence": value}
	var key := "cb.bill_more" if value > p().cb_independence else "cb.bill_less"
	GameManager.submit_package(Loc.t(key), "", ch)
