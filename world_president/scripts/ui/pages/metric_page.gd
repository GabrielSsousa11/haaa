class_name MetricPage
extends ShellPage
## Indicator detail (progressive disclosure): current value, target when
## there is one, history chart, a 12-month outlook without new measures
## (ProjectionService.baseline, computed on request), causes measured by the
## WORLD ADVISOR, typical effects and its recommendation, and a shortcut to
## the screen where the player acts.

var metric := ""
var _big: MetricCard
var _chart: EconomicChart
var _proj_box: VBoxContainer


func setup(id: String) -> MetricPage:
	metric = id
	route = "metric:" + id
	return self


func build() -> void:
	var c := p()
	var def: Dictionary = Routes.METRICS[metric]
	var v := Indicators.value(c, metric)
	_big = Indicators.card(c, metric, true)
	_big.on_tap(_show_full)
	body.add_child(_big)
	body.add_child(UiKit.muted(Loc.t("metricdesc." + metric)))
	if metric == "inflation":
		var g := card_grid(150)
		body.add_child(g)
		g.add_child(MetricCard.new().setup(Loc.t("metric.target"), Loc.pct(c.inflation_target), 0.0, true, false))
		g.add_child(MetricCard.new().setup(Loc.t("metric.expected"), Loc.pct(c.inflation_expected), 0.0, true, false))
	body.add_child(UiKit.section_header(Loc.t("metric.history")))
	var hist := Indicators.history(c, metric)
	var unit := "usd_bn" if metric == "gdp" else "pct"
	_chart = EconomicChart.new().setup(Loc.t("metric." + metric), hist, UiKit.ACCENT,
		c.inflation_target if metric == "inflation" else NAN, unit, bool(def["good_up"]), w().day_index - (hist.size() - 1) * 30)
	body.add_child(_chart)
	body.add_child(UiKit.section_header(Loc.t("metric.projection")))
	_proj_box = UiKit.vbox(8)
	body.add_child(_proj_box)
	var pb := UiKit.button(Loc.t("metric.calc_projection"), _projection)
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_proj_box.add_child(pb)
	body.add_child(UiKit.section_header(Loc.t("metric.causes")))
	var found := false
	for i in GameManager.advisor():
		if metric in AdvisorPresenter.RELATED.get(str(i["key"]), []):
			found = true
			var ac := AlertCard.new().setup("bad" if str(i["severity"]) == "bad" else "warn", AdvisorPresenter.title_of(i))
			for line in AdvisorPresenter.causes_of(i):
				ac.line(line)
			var act := AdvisorPresenter.text_or_empty(str(i["key"]) + ".action")
			if act != "":
				ac.body.add_child(UiKit.label(Loc.t("advisor.recommendation") + ": " + act, UiTokens.SECONDARY, UiKit.INFO))
			body.add_child(ac)
	if not found:
		body.add_child(StatusBadge.new().setup(Loc.t("metric.no_pressure"), "good"))
	body.add_child(UiKit.section_header(Loc.t("metric.effects")))
	body.add_child(UiKit.paragraph(Loc.t("metricfx." + metric), UiTokens.SECONDARY, UiKit.MUTED))
	var scr := str(def["screen"])
	var b := UiKit.large_button(Loc.t("advisor.open", {"screen": Routes.title(scr)}), go.bind(scr))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(b)
	if v == 0.0 and hist.is_empty():
		body.add_child(UiKit.muted(Loc.t("chart.no_data")))


func _show_full() -> void:
	var s := ActionSheet.open_on(get_tree().current_scene, Loc.t("metric." + metric))
	s.content.add_child(UiKit.label(Indicators.fmt_full(metric, Indicators.value(p(), metric)), UiTokens.METRIC_SECONDARY, UiKit.TEXT, "bold"))
	s.content.add_child(UiKit.muted(Loc.t("metric.rounding_note")))


func _projection() -> void:
	UiKit.clear(_proj_box)
	var r := ProjectionService.baseline(w(), w().player_id, 12)
	var c := p()
	var key: String = {"growth": "growth", "inflation": "inflation", "unemployment": "unemployment", "debt": "debt",
		"policy_rate": "policy_rate", "balance": "primary_balance", "approval": "approval", "gdp": "gdp_usd"}[metric]
	if not r.has(key):
		_proj_box.add_child(UiKit.muted(Loc.t("chart.no_data")))
		return
	var now := Indicators.value(c, metric)
	var later := float(r[key])
	var g := card_grid(150)
	_proj_box.add_child(g)
	g.add_child(MetricCard.new().setup(Loc.t("metric.now"), Indicators.fmt(metric, now), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("metric.in_12m"), Indicators.fmt(metric, later), later - now, Indicators.good_up(metric), true))
	_proj_box.add_child(UiKit.muted(Loc.t("metric.projection_note")))


func update() -> void:
	var c := p()
	Indicators.update_card(_big, c, metric)
	var hist := Indicators.history(c, metric)
	_chart.set_values(hist, w().day_index - (hist.size() - 1) * 30)
