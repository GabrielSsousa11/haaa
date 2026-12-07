class_name AdvisorPage
extends ShellPage
## WORLD ADVISOR page. Items are grouped (Críticas, Importantes,
## Oportunidades, Informativas) by AdvisorPresenter; each shows the title,
## the measured causes, related indicators, consequences, a suggested action
## and a button to the department. The advisor logic itself is unchanged.

var _filter := ""


func build() -> void:
	route = "advisor"
	var groups := AdvisorPresenter.grouped(w())
	var chips := UiKit.flow(8)
	body.add_child(chips)
	for g in [""] + AdvisorPresenter.GROUPS:
		var n: int = groups.values().reduce(func(acc: int, a: Array) -> int: return acc + a.size(), 0) if g == "" else (groups[g] as Array).size()
		var b := Button.new()
		b.toggle_mode = true
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.button_pressed = g == _filter
		b.text = "%s (%d)" % [Loc.t("advgroup." + (g if g != "" else "all")), n]
		b.custom_minimum_size.y = UiTokens.MIN_TOUCH
		b.pressed.connect(func() -> void:
			_filter = g
			update())
		chips.add_child(b)
	var pending := GameManager.pending_events()
	if not pending.is_empty() and _filter in ["", "critical"]:
		var a := AlertCard.new().setup("bad", Loc.t("home.decisions_pending", {"n": pending.size()}))
		a.action(Loc.t("home.decide_now"), go.bind("cabinet"), true)
		body.add_child(a)
	var c := p()
	for g in AdvisorPresenter.GROUPS:
		if _filter != "" and g != _filter:
			continue
		var items: Array = groups[g]
		body.add_child(UiKit.section_header(Loc.t("advgroup." + g)))
		if items.is_empty():
			body.add_child(UiKit.muted(Loc.t("advgroup.empty_" + g)))
			continue
		var sev: String = {"critical": "bad", "important": "warn", "opportunity": "good", "info": "info"}[g]
		for it in items:
			var card := AlertCard.new().setup(sev, str(it["title"]))
			for line in it["causes"]:
				card.line(line)
			var rel: Array = it["related"]
			if not rel.is_empty():
				var f := UiKit.flow(6)
				for m in rel:
					var badge := StatusBadge.new().setup("%s: %s" % [Loc.t("metric." + m), Indicators.fmt(m, Indicators.value(c, m))], "info")
					f.add_child(badge)
				card.body.add_child(f)
			if str(it["consequence"]) != "":
				card.body.add_child(UiKit.label(Loc.t("advisor.consequence") + ": " + str(it["consequence"]), UiTokens.SECONDARY, UiKit.WARN))
			if str(it["action"]) != "":
				card.body.add_child(UiKit.label(Loc.t("advisor.recommendation") + ": " + str(it["action"]), UiTokens.SECONDARY, UiKit.INFO))
			var scr := str(Routes.ALIASES.get(str(it["screen"]), str(it["screen"])))
			var dept := Routes.department_of(scr)
			card.action(Loc.t("advisor.open", {"screen": Routes.title(scr)}), go.bind(scr))
			if dept != "":
				var b2 := UiKit.ghost_button(Loc.t("advisor.open_dept", {"dept": Loc.t("dept." + dept)}), go.bind("dept:" + dept))
				b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				card.body.add_child(b2)
			body.add_child(card)
	body.add_child(UiKit.muted(Loc.t("advisor.method_note"), UiTokens.MIN_TEXT))
