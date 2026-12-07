class_name StorePage
extends ShellPage
## Store: everything in the game is free (themes included). The page states
## it plainly and lets the player apply any theme. No purchases, no ads.



func build() -> void:
	route = "store"
	var a := AlertCard.new().setup("good", Loc.t("store.all_free"), Loc.t("store.note"))
	body.add_child(a)
	body.add_child(UiKit.section_header(Loc.t("settings.theme")))
	var n := NavigationCard.new().setup("palette", Loc.t("nav.themes"), Loc.t("navdesc.themes"), Loc.t("store.free"), "good")
	n.pressed.connect(go.bind("themes"))
	body.add_child(n)
