class_name SectionHeader
extends HBoxContainer
## Section title with an optional action ("Ver tudo", "Detalhes").


func setup(text: String, action_text: String = "", action: Callable = Callable()) -> SectionHeader:
	add_theme_constant_override("separation", 8)
	var l := UiKit.label(text, UiTokens.CARD_TITLE, UiKit.ACCENT, "semibold")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 120
	add_child(l)
	if action_text != "" and action.is_valid():
		var b := UiKit.button(action_text, action)
		b.flat = true
		b.add_theme_color_override("font_color", UiKit.INFO)
		b.custom_minimum_size = Vector2(UiTokens.MIN_TOUCH, UiTokens.MIN_TOUCH)
		add_child(b)
	custom_minimum_size.y = 36
	return self
