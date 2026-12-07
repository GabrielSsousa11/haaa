class_name PoliticsPanel
extends GamePanel
## Popularity, institutions, elections and the legislative record.


func refresh() -> void:
	UiKit.clear(body)
	var c := p()
	var w := GameManager.world
	section(Loc.t("pol.title"))
	var g := grid()
	UiKit.stat(g, Loc.t("ind.government"), Loc.t("gov." + c.gov_system))
	UiKit.stat(g, Loc.t("ind.legislature"), Loc.t("leg." + c.legislature))
	UiKit.stat(g, Loc.t("ind.approval"), Loc.pct(c.approval, 0), UiKit.GOOD if c.approval >= 0.45 else (UiKit.WARN if c.approval >= 0.3 else UiKit.BAD))
	UiKit.stat(g, Loc.t("pol.approval_trend"), Loc.pp(PoliticalEngine.approval_target(c) - c.approval, 1))
	UiKit.stat(g, Loc.t("pol.stability"), Loc.num(c.stability * 100.0, 0))
	UiKit.stat(g, Loc.t("pol.protests"), Loc.num(c.protest_level * 100.0, 0), UiKit.BAD if c.protest_level > 0.3 else UiKit.TEXT)
	UiKit.stat(g, Loc.t("pol.support"), Loc.pct(c.legislative_support, 0))
	if c.has_elections():
		UiKit.stat(g, Loc.t("pol.next_election"), Loc.t("pol.months", {"n": c.months_to_election}))
		UiKit.stat(g, Loc.t("pol.win_chance"), Loc.pct(PoliticalEngine.win_probability(c), 0))
	else:
		UiKit.stat(g, Loc.t("pol.next_election"), Loc.t("pol.no_elections"))
	body.add_child(UiKit.muted(Loc.t("pol.system_note." + c.gov_system), 15))
	section(Loc.t("pol.drivers"))
	var d := grid()
	UiKit.stat(d, Loc.t("ind.unemployment"), Loc.pp(c.unemployment - c.reference_unemployment), UiKit.BAD if c.unemployment > c.reference_unemployment + 0.005 else UiKit.TEXT)
	UiKit.stat(d, Loc.t("ind.inflation"), Loc.pct(c.inflation))
	UiKit.stat(d, Loc.t("pol.tax_burden"), Loc.pp(c.tax_burden() - c.reference_tax_burden))
	UiKit.stat(d, Loc.t("pol.social_effort"), Loc.pp(PoliticalEngine.social_effort(c)))
	section(Loc.t("pol.bills"))
	var shown := 0
	for i in range(w.bills.size() - 1, -1, -1):
		var b: Dictionary = w.bills[i]
		if str(b["country"]) != w.player_id:
			continue
		var status := str(b["status"])
		var col := UiKit.GOOD if status in ["approved", "decreed"] else (UiKit.BAD if status == "rejected" else UiKit.WARN)
		body.add_child(UiKit.label("%s — %s (%s %s)" % [str(b["title"]), Loc.t("bill.status." + status), Loc.t("pol.odds"), Loc.pct(float(b["probability"]), 0)], 16, col))
		shown += 1
		if shown >= 12:
			break
	if shown == 0:
		body.add_child(UiKit.muted(Loc.t("pol.no_bills")))
