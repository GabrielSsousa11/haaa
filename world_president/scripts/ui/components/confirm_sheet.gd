class_name ConfirmSheet
extends ActionSheet
## Confirmation of an important decision. The simulation clock is held while
## the question is open (time never advances during a confirmation) and the
## previous speed is restored afterwards.

var _prev_speed := 0


static func ask(host: Node, title_text: String, text: String, confirm_text: String, on_confirm: Callable, danger: bool = false) -> ConfirmSheet:
	var s := ConfirmSheet.new()
	s._build(title_text)
	s._prev_speed = GameManager.speed_index if GameManager.has_game() else 0
	if GameManager.has_game() and GameManager.speed_index != 0:
		GameManager.set_speed(0)
	if text != "":
		s.content.add_child(UiKit.paragraph(text))
	var ok := UiKit.primary_button(confirm_text, func() -> void:
		s.dismiss()
		on_confirm.call())
	if danger:
		ok.add_theme_stylebox_override("normal", UiKit._box(UiKit.BAD, UiKit.BAD, UiTokens.RADIUS))
		ok.add_theme_color_override("font_color", Color.WHITE)
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.content.add_child(ok)
	var cancel := UiKit.ghost_button(Loc.t("common.cancel"), s.dismiss)
	cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.content.add_child(cancel)
	# Restores the speed once, however the sheet goes away (button, back, or the
	# page being rebuilt): a sheet that vanished without `closed` left the game paused.
	var restored := [false]
	var restore := func() -> void:
		if restored[0]:
			return
		restored[0] = true
		if GameManager.has_game() and s._prev_speed != 0 and GameManager.speed_index == 0 and not GameManager.is_game_over():
			GameManager.set_speed(s._prev_speed)
	s.closed.connect(restore)
	s.tree_exited.connect(restore)
	host.add_child(s)
	return s
