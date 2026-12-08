class_name ProposalsPage
extends ShellPage
## Investment proposals (5.10): open proposals from companies (foreign
## plants, incentive requests, rescue requests), investment contracts under
## monitoring and the closed proposals.


func build() -> void:
	var world := w()
	body.add_child(UiKit.muted(Loc.t("biz.proposals_intro")))
	var open := FdiService.proposals(world, true)
	body.add_child(UiKit.section_header(Loc.t("biz.open_proposals")))
	if open.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("biz.no_proposals")))
	for pr in open:
		body.add_child(_card(pr))
	var biz := BusinessEngine.ensure(world)
	var ks: Array = biz.get("contracts", []).filter(func(k: Dictionary) -> bool: return k["country"] == world.player_id)
	if not ks.is_empty():
		body.add_child(UiKit.section_header(Loc.t("biz.contracts")))
		for k in ks:
			var co := BusinessEngine.company(world, k["company"])
			var sev := "good" if k["status"] == "fulfilled" else ("bad" if k["status"] == "breached" else "info")
			var line := "%s — %s" % [co.get("name", ""), Loc.t("biz.contract." + str(k["status"]))]
			if k["status"] == "running":
				line += " · " + Loc.t("biz.check_in", {"n": int(k["check_in"])})
			body.add_child(UiKit.label(line, UiTokens.SECONDARY, UiKit.severity_color(sev)))
	var closed := FdiService.proposals(world).filter(func(x: Dictionary) -> bool: return x["status"] != "open")
	if not closed.is_empty():
		body.add_child(UiKit.section_header(Loc.t("biz.closed_proposals")))
		for i in range(closed.size() - 1, maxi(closed.size() - 15, 0) - 1, -1):
			var pr: Dictionary = closed[i]
			body.add_child(UiKit.label("%s — %s · %s" % [pr["company_name"], Loc.t("biz.pkind." + str(pr["kind"])), Loc.t("biz.pstatus." + str(pr["status"]))], UiTokens.SECONDARY, UiKit.MUTED))
	body.add_child(UiKit.paragraph(Loc.t("biz.disclaimer"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _card(pr: Dictionary) -> NavigationCard:
	var desc := ""
	match str(pr["kind"]):
		"fdi":
			desc = Loc.t("biz.fdi_summary", {"invest": Loc.usd_bn(float(pr["invest"])), "jobs": Loc.grouped(float(pr["jobs_direct"]) * 1000.0),
				"country": Loc.country_name(str(pr["origin"])), "holiday": Loc.pct(float(pr["incentive"]["tax_holiday"]), 0), "years": int(pr["incentive"]["years"])})
		"incentive":
			desc = Loc.t("biz.incentive_summary", {"rate": Loc.pct(float(pr["rate"]), 0), "cost": Loc.usd_bn(float(pr["annual_cost_usd"]))})
		"rescue":
			desc = Loc.t("biz.rescue_summary", {"amount": Loc.usd_bn(float(pr["invest"])), "jobs": Loc.grouped(float(pr["jobs_direct"]) * 1000.0)})
	var n := NavigationCard.new().setup("industry", "%s — %s" % [pr["company_name"], Loc.t("biz.pkind." + str(pr["kind"]))], desc,
		Loc.t("biz.days_left", {"n": maxi(int(pr["expires_day"]) - w().day_index, 0)}), "warn")
	n.pressed.connect(go.bind("proposal:" + str(pr["id"])))
	return n
