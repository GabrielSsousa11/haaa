class_name MorePage
extends ShellPage
## "Mais": rankings, reports, history, achievements, tutorial, store, themes,
## settings, saving, diagnostics and the main menu.


func build() -> void:
	route = "more"
	for r in Routes.MORE:
		var badge := ""
		if r == "achievements":
			badge = "%d/%d" % [AchievementService.unlocked(w()).size(), AchievementService.LIST.size()]
		var n := NavigationCard.new().setup(Routes.icon(r), Routes.title(r), Routes.description(r), badge)
		n.pressed.connect(go.bind(r))
		body.add_child(n)
	body.add_child(UiKit.muted(Loc.t("more.free_note"), UiTokens.MIN_TEXT))
