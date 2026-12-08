class_name LegacyPage
extends ShellPage
## WORLD LEGACY interface (11.11), in "Mais":
##   legacy               Meu legado: the current term "if it ended today"
##   legacy_terms         Mandatos anteriores (this match and the local gallery)
##   legacy_achievements  Conquistas presidenciais
##   legacy_compare       Comparação de governos
##   legacy_report        Relatório histórico
##   legacy_term:<i>      End-of-term screen (i = index in this match, or g<n> for the gallery)

const SUBPAGES := ["legacy_terms", "legacy_achievements", "legacy_compare", "legacy_report"]
const MODES := ["legacy", "legacy_terms", "legacy_achievements", "legacy_compare", "legacy_report"]
const KEY_INDICATORS := ["growth", "inflation", "unemployment", "debt", "primary", "poverty", "approval", "private_investment"]

static var compare_a := ""
static var compare_b := ""
static var realistic_only := true

var mode := "legacy"
var term_ref := ""


func setup_mode(m: String) -> LegacyPage:
	if m.begins_with("legacy_term:"):
		mode = "legacy_term"
		term_ref = m.substr(12)
	else:
		mode = m
	return self


func build() -> void:
	match mode:
		"legacy":
			_mine()
		"legacy_terms":
			_terms()
		"legacy_achievements":
			_achievements()
		"legacy_compare":
			_compare()
		"legacy_report":
			_report()
		"legacy_term":
			_term_screen()


static func terms_of(c: CountryState) -> Array:
	return LegacyEngine.st(c, false).get("terms", [])


## A term record by reference ("3" = this match, "g5" = gallery entry 5).
static func record(c: CountryState, ref: String) -> Dictionary:
	if ref.begins_with("g"):
		var gal := LegacyEngine.gallery()
		var i := int(ref.substr(1))
		return gal[i] if i >= 0 and i < gal.size() else {}
	for t in terms_of(c):
		if str(t["index"]) == ref:
			return t
	return {}


static func ind_text(k: String, v: float) -> String:
	match IndicatorCatalog.unit(k):
		"rate":
			return Loc.pct(v, 1)
		"gini":
			return Loc.num(v, 3)
		"count":
			return Loc.grouped(v)
	return Loc.num(v, 2)


func _term_card(t: Dictionary, ref: String) -> Control:
	var card := TapCard.new()
	var v := UiKit.vbox(4)
	card.add_child(v)
	var top := UiKit.hbox(8)
	v.add_child(top)
	var title := UiKit.label(Loc.t("legacy.term_title", {"n": int(t["index"]), "country": Loc.country_name(str(t["country"]))}),
		UiTokens.BODY, UiKit.TEXT, "semibold")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top.add_child(title)
	top.add_child(UiKit.label("%d" % roundi(float(t["score"])), UiTokens.METRIC_SECONDARY, LegacyScoreCard.color_of(float(t["score"])), "bold"))
	v.add_child(UiKit.label("%s – %s · %s" % [Loc.date_text(int(t["start_day"])), Loc.date_text(int(t["end_day"])), Loc.t("legacy.band." + str(t["band"]))],
		UiTokens.SECONDARY, UiKit.MUTED))
	var tags: Array = []
	if str(t.get("mode", "realista")) == "sandbox":
		tags.append(Loc.t("legacy.sandbox"))
	if not (t.get("advantages", []) as Array).is_empty():
		tags.append(Loc.t("legacy.with_advantages"))
	if bool(t.get("limited", false)):
		tags.append(Loc.t("legacy.limited_short"))
	if not tags.is_empty():
		v.add_child(UiKit.label(" · ".join(tags), UiTokens.MIN_TEXT, UiKit.WARN))
	card.pressed.connect(go.bind("legacy_term:" + ref))
	return card


# --- Meu legado ----------------------------------------------------------------------------------
func _mine() -> void:
	var c := p()
	var ev := LegacyEngine.evaluate(w(), c)
	body.add_child(UiKit.muted(Loc.t("legacy.intro")))
	var cur: Dictionary = LegacyEngine.st(c)["current"]
	body.add_child(LegacyScoreCard.new().setup(Loc.t("legacy.current_term"), float(ev["total"]), str(ev["band"]), ev["scores"],
		Loc.t("legacy.if_ended_today", {"months": int(cur["months"]), "from": Loc.date_text(int(cur["start_day"]))})))
	if bool(ev["limited"]):
		body.add_child(AlertCard.new().setup("info", Loc.t("legacy.limited_title"), Loc.t("legacy.limited_text")))
	var ctx: Dictionary = ev["context"]
	var a := AlertCard.new().setup("info", Loc.t("legacy.context_title"))
	a.line(Loc.t("legacy.ctx_growth", {"mine": Loc.signed_pct(float(ctx["growth"])), "peers": Loc.signed_pct(float(ctx["peers"])),
		"world": Loc.signed_pct(float(ctx["world"]))}))
	a.line(Loc.t("legacy.ctx_note"))
	body.add_child(a)
	for r in SUBPAGES:
		var n := NavigationCard.new().setup(Routes.icon(r), Routes.title(r), Routes.description(r))
		n.pressed.connect(go.bind(r))
		body.add_child(n)
	body.add_child(UiKit.paragraph(Loc.t("legacy.method"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _terms() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("legacy.terms_intro")))
	var mine := terms_of(c)
	if mine.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("legacy.no_terms")))
	for i in range(mine.size() - 1, -1, -1):
		body.add_child(_term_card(mine[i], str(mine[i]["index"])))
	var gal := LegacyEngine.gallery()
	body.add_child(UiKit.section_header(Loc.t("legacy.gallery")))
	body.add_child(UiKit.check(Loc.t("legacy.realistic_only"), realistic_only, func(on: bool) -> void:
		realistic_only = on
		update()))
	var shown := 0
	for i in range(gal.size() - 1, -1, -1):
		var e: Dictionary = gal[i]
		if realistic_only and str(e.get("mode", "realista")) == "sandbox":
			continue
		body.add_child(_term_card(e, "g%d" % i))
		shown += 1
	if shown == 0:
		body.add_child(UiKit.empty_state(Loc.t("legacy.gallery_empty")))
	body.add_child(UiKit.paragraph(Loc.t("legacy.gallery_note"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _achievements() -> void:
	var c := p()
	var s := LegacyEngine.st(c)
	body.add_child(UiKit.muted(Loc.t("legacy.ach_intro")))
	for id in LegacyAchievements.RULES:
		var on: bool = s["achievements"].has(id)
		var card := UiKit.card()
		var h := UiKit.hbox(12)
		card.add_child(h)
		h.add_child(UiIcon.new("trophy" if on else "star", UiKit.ACCENT if on else UiKit.MUTED, UiTokens.ICON_LARGE))
		var v := UiKit.vbox(3)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(v)
		v.add_child(UiKit.label(Loc.t("legacy.ach." + id), UiTokens.BODY, UiKit.TEXT if on else UiKit.MUTED, "semibold"))
		v.add_child(UiKit.paragraph(Loc.t("legacy.ach." + id + ".desc"), UiTokens.SECONDARY, UiKit.MUTED))
		var need := int(LegacyAchievements.RULES[id]["months"])
		if on:
			v.add_child(StatusBadge.new().setup(Loc.t("legacy.ach_on", {"date": Loc.date_text(int(s["achievements"][id]["day"])),
				"term": int(s["achievements"][id]["term"])}), "good"))
		else:
			var streak := int(s["streaks"].get(id, 0))
			v.add_child(ProgressMeter.new().setup(Loc.t("legacy.ach_streak", {"n": streak, "need": need}), clampf(float(streak) / float(need), 0.0, 1.0), UiKit.ACCENT))
		body.add_child(card)


func _compare() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("legacy.compare_intro")))
	var refs: Array = []
	var names: Array = []
	for t in terms_of(c):
		refs.append(str(t["index"]))
		names.append(Loc.t("legacy.term_title", {"n": int(t["index"]), "country": Loc.country_name(str(t["country"]))}))
	var gal := LegacyEngine.gallery()
	for i in gal.size():
		var e: Dictionary = gal[i]
		if realistic_only and str(e.get("mode", "realista")) == "sandbox":
			continue
		refs.append("g%d" % i)
		names.append("%s · %s" % [Loc.t("legacy.gallery"), Loc.t("legacy.term_title", {"n": int(e["index"]), "country": Loc.country_name(str(e["country"]))})])
	refs.append("now")
	names.append(Loc.t("legacy.current_term"))
	if compare_a == "" or not compare_a in refs:
		compare_a = str(refs[maxi(refs.size() - 2, 0)])
	if compare_b == "" or not compare_b in refs:
		compare_b = "now"
	for side in ["a", "b"]:
		var cur_ref := compare_a if side == "a" else compare_b
		var opt := UiKit.option(names, refs.find(cur_ref))
		opt.item_selected.connect(func(i: int) -> void:
			if side == "a":
				compare_a = str(refs[i])
			else:
				compare_b = str(refs[i])
			update())
		body.add_child(opt)
	var ra := _rec_or_now(c, compare_a)
	var rb := _rec_or_now(c, compare_b)
	if ra.is_empty() or rb.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("legacy.compare_empty")))
		return
	if str(ra.get("mode", "realista")) == "sandbox" or str(rb.get("mode", "realista")) == "sandbox":
		body.add_child(AlertCard.new().setup("warn", Loc.t("legacy.mixed_modes")))
	_compare_row(Loc.t("legacy.total"), float(ra["score"]), float(rb["score"]))
	for d in LegacyEngine.DIMENSIONS:
		_compare_row(Loc.t("legacy.dim." + d), float(ra["scores"].get(d, 50.0)), float(rb["scores"].get(d, 50.0)))


func _rec_or_now(c: CountryState, ref: String) -> Dictionary:
	if ref == "now":
		var ev := LegacyEngine.evaluate(w(), c)
		return {"score": ev["total"], "scores": ev["scores"], "mode": GameModes.mode(w())}
	return record(c, ref)


func _compare_row(label: String, a: float, b: float) -> void:
	var card := UiKit.card()
	var v := UiKit.vbox(4)
	card.add_child(v)
	v.add_child(UiKit.label(label, UiTokens.SECONDARY, UiKit.MUTED))
	var h := UiKit.hbox(12)
	v.add_child(h)
	for x in [a, b]:
		var l := UiKit.label("%d" % roundi(x), UiTokens.METRIC_SECONDARY, LegacyScoreCard.color_of(x), "bold")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
	h.add_child(UiKit.label(Loc.t("legacy.diff", {"value": "%+d" % roundi(b - a)}), UiTokens.SECONDARY, UiKit.GOOD if b >= a else UiKit.BAD))
	body.add_child(card)


func _report() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("legacy.report_intro")))
	var list := terms_of(c)
	if list.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("legacy.no_terms")))
	for t in list:
		body.add_child(UiKit.section_header(Loc.t("legacy.term_title", {"n": int(t["index"]), "country": Loc.country_name(str(t["country"]))})))
		body.add_child(UiKit.paragraph(Loc.t("legacy.report_line", {"from": Loc.date_text(int(t["start_day"])), "to": Loc.date_text(int(t["end_day"])),
			"months": int(t["months"]), "reason": Loc.t("agenda.reason." + str(t["reason"])), "score": roundi(float(t["score"])),
			"band": Loc.t("legacy.band." + str(t["band"]))}), UiTokens.BODY, UiKit.TEXT))
		_before_after(t)
		var ach: Array = t.get("achievements", [])
		if not ach.is_empty():
			body.add_child(UiKit.paragraph(Loc.t("legacy.report_ach", {"list": ", ".join(ach.map(func(x: String) -> String: return Loc.t("legacy.ach." + x)))}),
				UiTokens.SECONDARY, UiKit.ACCENT))
	body.add_child(UiKit.paragraph(Loc.t("legacy.internal_note"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _before_after(t: Dictionary) -> void:
	var s0: Dictionary = t.get("start", {})
	var s1: Dictionary = t.get("end", {})
	var a := AlertCard.new().setup("info", Loc.t("legacy.before_after"))
	for k in KEY_INDICATORS:
		if s0.has(k) and s1.has(k):
			a.line("%s: %s → %s" % [Loc.t("indic." + k), ind_text(k, float(s0[k])), ind_text(k, float(s1[k]))])
	body.add_child(a)


# --- End-of-term screen (11.11) ---------------------------------------------------------------
func _term_screen() -> void:
	var c := p()
	var t := record(c, term_ref)
	if t.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("legacy.no_terms")))
		return
	var sub := "%s · %s – %s · %s" % [Loc.country_name(str(t["country"])), Loc.date_text(int(t["start_day"])), Loc.date_text(int(t["end_day"])),
		Loc.t("agenda.reason." + str(t["reason"]))]
	body.add_child(LegacyScoreCard.new().setup(Loc.t("legacy.term_title", {"n": int(t["index"]), "country": Loc.country_name(str(t["country"]))}),
		float(t["score"]), str(t["band"]), t["scores"], sub))
	if bool(t.get("limited", false)):
		body.add_child(AlertCard.new().setup("info", Loc.t("legacy.limited_title"), Loc.t("legacy.limited_text")))
	if str(t.get("mode", "realista")) == "sandbox" or not (t.get("advantages", []) as Array).is_empty():
		var al := AlertCard.new().setup("warn", Loc.t("legacy.sandbox_title"))
		for k in t.get("advantages", []):
			al.line(Loc.t("legacy.adv." + str(k)))
		body.add_child(al)
	var g := card_grid(150)
	body.add_child(g)
	var pr: Dictionary = t.get("promises", {})
	g.add_child(MetricCard.new().setup(Loc.t("legacy.plan_score"), AgendaEngine.score_text(float(t.get("plan_score", -1.0))), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("legacy.promises_kept"), "%d / %d" % [int(pr.get("kept", 0)), int(pr.get("kept", 0)) + int(pr.get("partial", 0)) + int(pr.get("broken", 0))], 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("legacy.projects_done"), str((t.get("projects", []) as Array).size()), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("legacy.investments"), str(int(t.get("investments", 0))), 0.0, true, false))
	_before_after(t)
	var ctx: Dictionary = t.get("context", {})
	if not ctx.is_empty():
		body.add_child(UiKit.paragraph(Loc.t("legacy.ctx_growth", {"mine": Loc.signed_pct(float(ctx["growth"])), "peers": Loc.signed_pct(float(ctx["peers"])),
			"world": Loc.signed_pct(float(ctx["world"]))}), UiTokens.SECONDARY, UiKit.TEXT))
	var hi: Array = t.get("highlights", [])
	var ach: Array = t.get("achievements", [])
	if not hi.is_empty() or not ach.is_empty():
		var a := AlertCard.new().setup("good", Loc.t("legacy.highlights"))
		for d in hi:
			a.line(Loc.t("legacy.dim." + str(d)))
		for x in ach:
			a.line(Loc.t("legacy.ach." + str(x)))
		body.add_child(a)
	var dif: Array = t.get("difficulties", [])
	if not dif.is_empty():
		var b := AlertCard.new().setup("warn", Loc.t("legacy.difficulties"))
		for d in dif:
			b.line(Loc.t("legacy.dim." + str(d)) if str(d) != "crises" else Loc.t("legacy.crises_months", {"n": int(t.get("crises", 0))}))
		body.add_child(b)
	var projs: Array = t.get("projects", [])
	if not projs.is_empty():
		body.add_child(UiKit.paragraph(Loc.t("legacy.projects_list", {"list": ", ".join(projs.map(func(x) -> String: return Loc.t("mega.t." + str(x)) if Loc.has_key("mega.t." + str(x)) else str(x)))}),
			UiTokens.SECONDARY, UiKit.TEXT))
	body.add_child(UiKit.paragraph(Loc.t("legacy.internal_note"), UiTokens.MIN_TEXT, UiKit.MUTED))
