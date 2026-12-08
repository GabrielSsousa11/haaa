class_name LegacyScoreCard
extends PanelContainer
## LegacyScoreCard (section 21): the presidential score of a term — a large
## number, its rating band and the note that it is an internal game rating —
## optionally followed by one bar per dimension.


func setup(title: String, score: float, band: String, scores: Dictionary = {}, subtitle: String = "") -> LegacyScoreCard:
	add_theme_stylebox_override("panel", UiKit._box(UiKit.PANEL_2, UiKit.ACCENT, UiTokens.RADIUS, UiTokens.CARD_PADDING + 4))
	var v := UiKit.vbox(8)
	add_child(v)
	var t := UiKit.label(title, UiTokens.SECONDARY, UiKit.ACCENT, "semibold")
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t)
	if subtitle != "":
		v.add_child(UiKit.paragraph(subtitle, UiTokens.SECONDARY, UiKit.MUTED))
	var row := UiKit.hbox(14)
	v.add_child(row)
	var num := UiKit.label("%d" % roundi(score), UiTokens.DISPLAY + 14, color_of(score), "bold")
	row.add_child(num)
	var col := UiKit.vbox(2)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(col)
	var b := UiKit.label(Loc.t("legacy.band." + band), UiTokens.CARD_TITLE, UiKit.TEXT, "semibold")
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(b)
	col.add_child(UiKit.label(Loc.t("legacy.of_100"), UiTokens.MIN_TEXT, UiKit.MUTED))
	for d in LegacyEngine.DIMENSIONS:
		if not scores.has(d):
			continue
		var s := float(scores[d])
		v.add_child(ProgressMeter.new().setup("%s · %d" % [Loc.t("legacy.dim." + d), roundi(s)], s / 100.0, color_of(s)))
	v.add_child(UiKit.paragraph(Loc.t("legacy.internal_note"), UiTokens.MIN_TEXT, UiKit.MUTED))
	return self


static func color_of(score: float) -> Color:
	if score >= 70.0:
		return UiKit.GOOD
	if score >= 55.0:
		return UiKit.ACCENT
	if score >= 40.0:
		return UiKit.WARN
	return UiKit.BAD
