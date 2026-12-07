class_name TapCard
extends PanelContainer
## Card that behaves like a big button: tap anywhere to activate. Lets
## drags pass through to the scroll container, so lists still scroll when
## the finger starts on a card.

signal pressed

var _down := false
var _press_pos := Vector2.ZERO
var _normal: StyleBoxFlat
var _active: StyleBoxFlat
var interactive := true
## Flat cards (tabs, list rows) have no background until pressed.
var flat := false:
	set(v):
		flat = v
		_normal.bg_color = Color(0, 0, 0, 0) if v else UiKit.PANEL_2
		_normal.border_color = Color(0, 0, 0, 0) if v else UiKit.BORDER


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	_normal = UiKit._box(UiKit.PANEL_2, UiKit.BORDER, UiTokens.RADIUS, UiTokens.CARD_PADDING)
	_active = UiKit._box(UiKit.PRESSED, UiKit.ACCENT, UiTokens.RADIUS, UiTokens.CARD_PADDING)
	add_theme_stylebox_override("panel", _normal)
	custom_minimum_size.y = UiTokens.MIN_TOUCH
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


## Inner padding (default UiTokens.CARD_PADDING).
func set_padding(px: int) -> void:
	for sb in [_normal, _active]:
		sb.content_margin_left = px
		sb.content_margin_right = px
		sb.content_margin_top = px * 0.5
		sb.content_margin_bottom = px * 0.5


func set_highlight(on: bool) -> void:
	_normal.border_color = UiKit.ACCENT if on else UiKit.BORDER
	_normal.set_border_width_all(2 if on else 1)


func _gui_input(event: InputEvent) -> void:
	if not interactive:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			_down = true
			_press_pos = mb.position
			add_theme_stylebox_override("panel", _active)
		else:
			var was := _down
			_release()
			if was and Rect2(Vector2.ZERO, size).has_point(mb.position):
				UiSettings.haptic()
				pressed.emit()
	elif event is InputEventMouseMotion and _down:
		if (event as InputEventMouseMotion).position.distance_to(_press_pos) > UiKit.SCROLL_DEADZONE:
			_release()


func _release() -> void:
	_down = false
	add_theme_stylebox_override("panel", _normal)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _down:
		_release()
