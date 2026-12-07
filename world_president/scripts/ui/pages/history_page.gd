class_name HistoryPage
extends ShellPage
## History of the mandate: comparison with the start of the term (cards) and
## the log of the government's decisions (most recent first).

var _limit := 40


func build() -> void:
	route = "history"
	var rows := ReportService.mandate_comparison(w())
	if not rows.is_empty():
		body.add_child(UiKit.section_header(Loc.t("cabinet.mandate")))
		var g := card_grid(150)
		body.add_child(g)
		for r in rows:
			var key := str(r["key"]).replace("report.row.", "")
			var unit := "pct" if key in ["growth", "inflation", "unemployment", "debt", "approval", "poverty"] else ("usd_bn" if key in ["gdp", "reserves"] else "index")
			var now_t := Loc.money(float(r["now"]), "USD") if unit == "usd_bn" else (Loc.pct(float(r["now"])) if unit == "pct" else Loc.num(float(r["now"]), 3))
			var start_t := Loc.money(float(r["start"]), "USD") if unit == "usd_bn" else (Loc.pct(float(r["start"])) if unit == "pct" else Loc.num(float(r["start"]), 3))
			g.add_child(MetricCard.new().setup(Loc.t(str(r["key"])), now_t, float(r["delta"]), bool(r["good_when_up"]), true,
				Loc.t("history.at_start", {"value": start_t})))
	body.add_child(UiKit.section_header(Loc.t("history.decisions")))
	var log: Array = w().globals.get("action_log", [])
	if log.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("history.empty")))
		return
	var shown := 0
	for i in range(log.size() - 1, -1, -1):
		if shown >= _limit:
			var more := UiKit.ghost_button(Loc.t("common.show_more", {"n": log.size() - shown}), func() -> void:
				_limit += 40
				update())
			more.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			body.add_child(more)
			break
		shown += 1
		var n: Dictionary = log[i]
		var card := UiKit.card()
		var v := UiKit.vbox(2)
		card.add_child(v)
		if n.has("day"):
			v.add_child(UiKit.label(Loc.date_text(int(n["day"])), UiTokens.MIN_TEXT, UiKit.MUTED))
		v.add_child(UiKit.paragraph(NewsPanel.text_for(n), UiTokens.SECONDARY))
		body.add_child(card)
