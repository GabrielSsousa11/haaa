class_name BusinessPage
extends ShellPage
## WORLD BUSINESS hub (Indústria e Comércio): overview of the companies of the
## country, largest companies, private investment, foreign investment under
## way, open proposals and the sub-pages (companies, proposals, state
## companies, sectors, history, stock market).


func build() -> void:
	var world := w()
	var c := p()
	var ov := BusinessEngine.overview(world, c.id)
	body.add_child(UiKit.muted(Loc.t("biz.intro")))
	var g := card_grid(150)
	body.add_child(g)
	g.add_child(MetricCard.new().setup(Loc.t("biz.companies"), str(int(ov["companies"])), 0.0, true, false, Loc.t("biz.state_n", {"n": int(ov["state"])})))
	g.add_child(MetricCard.new().setup(Loc.t("biz.revenue_total"), Loc.usd_bn(float(ov["revenue"])), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("biz.employees"), Loc.grouped(float(ov["employees"]) * 1000.0), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("biz.private_investment"), Loc.usd_bn(float(ov["investment"])), 0.0, true, false, Loc.t("biz.per_year")))
	var attr := MetricCard.new().setup(Loc.t("biz.attractiveness"), Loc.num(float(ov["attractiveness"]), 0) + "/100", 0.0, true, false, Loc.t("biz.tap_details"))
	attr.on_tap(_attr_sheet)
	g.add_child(attr)
	g.add_child(MetricCard.new().setup(Loc.t("biz.va_share"), Loc.pct(float(ov["va_gdp"]), 0), 0.0, true, false, Loc.t("biz.va_note")))
	var open := FdiService.proposals(world, true)
	if not open.is_empty():
		var a := AlertCard.new().setup("warn", Loc.t("biz.proposals_open", {"n": open.size()}))
		a.action(Loc.t("biz.see_proposals"), go.bind("business_proposals"), true)
		body.add_child(a)
	# Largest companies of the country.
	body.add_child(UiKit.section_header(Loc.t("biz.largest"), Loc.t("biz.see_all"), go.bind("business_companies")))
	var mine := BusinessEngine.of_country(world, c.id).filter(func(co: Dictionary) -> bool: return co["status"] != "bankrupt")
	mine.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["rev"]) > float(y["rev"]))
	if mine.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("biz.none")))
	for co in mine.slice(0, 5):
		var n := NavigationCard.new().setup("industry", str(co["name"]), "%s · %s · %s" % [BizUi.sector_name(co["sector"]), Loc.usd_bn(float(co["rev"])), BizUi.kind_text(co)])
		n.pressed.connect(go.bind("company:" + str(co["id"])))
		body.add_child(n)
	# Foreign investment under way in the country.
	body.add_child(UiKit.section_header(Loc.t("biz.fdi_running")))
	var plants := 0
	for co in BusinessEngine.of_country(world, c.id, true):
		for pl in co["plants"]:
			if pl["country"] == c.id:
				plants += 1
				var line := "%s — %s · %s" % [co["name"], Loc.usd_bn(float(pl["invest"])), Loc.t("biz.months_left", {"n": int(pl["months_left"])})]
				body.add_child(UiKit.label(line, UiTokens.SECONDARY, UiKit.TEXT))
	if plants == 0:
		body.add_child(UiKit.muted(Loc.t("biz.no_plants")))
	body.add_child(UiKit.section_header(Loc.t("dept.areas")))
	for r in ["business_companies", "business_proposals", "business_soe", "business_sectors", "business_history", "market"]:
		var nc := NavigationCard.new().setup(Routes.icon(r), Routes.title(r), Routes.description(r))
		nc.pressed.connect(go.bind(r))
		body.add_child(nc)
	body.add_child(UiKit.paragraph(Loc.t("biz.disclaimer"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _attr_sheet() -> void:
	var c := p()
	var s := ActionSheet.open_on(get_tree().current_scene, Loc.t("biz.attractiveness"))
	s.content.add_child(UiKit.paragraph(Loc.t("biz.attr_formula"), UiTokens.SECONDARY, UiKit.MUTED))
	var comp := InvestmentClimate.components(c, w().globals)
	for k in BusinessCatalog.components():
		s.content.add_child(ProgressMeter.new().setup(Loc.t("bizattr." + str(k)) + ": " + Loc.num(float(comp.get(k, 0.0)) * 100.0, 0), float(comp.get(k, 0.0))))
	s.content.add_child(UiKit.paragraph(Loc.t("biz.attr_note"), UiTokens.SECONDARY, UiKit.MUTED))
