class_name ThemesPage
extends ShellPage
## Themes (all free). Applying one reloads the interface only: the match,
## the clock and the current page are kept.

signal reload_requested


func build() -> void:
	route = "themes"
	body.add_child(UiKit.muted(Loc.t("themes.note")))
	for t in UiSettings.THEMES:
		var pal: Dictionary = UiSettings.THEMES[t]
		var card := TapCard.new()
		card.set_highlight(t == UiSettings.theme_id)
		var h := UiKit.hbox(8)
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(h)
		for k in ["bg", "card", "primary", "secondary"]:
			var sw := ColorRect.new()
			sw.color = pal[k]
			sw.custom_minimum_size = Vector2(14, 32)
			sw.mouse_filter = Control.MOUSE_FILTER_IGNORE
			h.add_child(sw)
		var l := UiKit.label(Loc.t("theme." + t), UiTokens.BODY, UiKit.TEXT, "semibold")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 100
		h.add_child(l)
		if t == UiSettings.theme_id:
			h.add_child(UiIcon.new("check", UiKit.ACCENT, UiTokens.ICON))
		card.pressed.connect(func() -> void:
			if t != UiSettings.theme_id:
				UiSettings.set_option("theme", t)
				reload_requested.emit())
		body.add_child(card)
