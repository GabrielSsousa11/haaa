class_name AchievementsPage
extends ShellPage
## Achievements of the current match (read-only).


func build() -> void:
	route = "achievements"
	AchievementService.evaluate(w())
	var got := AchievementService.unlocked(w())
	body.add_child(ProgressMeter.new().setup(Loc.t("ach.progress", {"n": got.size(), "total": AchievementService.LIST.size()}),
		float(got.size()) / float(AchievementService.LIST.size()), UiKit.ACCENT, 16))
	for id in AchievementService.LIST:
		var on := got.has(id)
		var card := UiKit.card()
		var h := UiKit.hbox(12)
		card.add_child(h)
		h.add_child(UiIcon.new("trophy" if on else "star", UiKit.ACCENT if on else UiKit.MUTED, UiTokens.ICON_LARGE))
		var v := UiKit.vbox(2)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(v)
		v.add_child(UiKit.label(Loc.t("ach." + id), UiTokens.BODY, UiKit.TEXT if on else UiKit.MUTED, "semibold"))
		v.add_child(UiKit.muted(Loc.t("ach." + id + ".desc")))
		if on:
			v.add_child(StatusBadge.new().setup(Loc.t("ach.unlocked_on", {"date": Loc.date_text(int(got[id]))}), "good"))
		body.add_child(card)
