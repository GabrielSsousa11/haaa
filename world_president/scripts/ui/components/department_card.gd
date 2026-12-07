class_name DepartmentCard
extends TapCard
## Large department tile (two per row on phones): icon, name, status line
## and an optional alert badge.

var _status: Label
var _badge: StatusBadge


func setup(icon_name: String, title_text: String, status: String = "", alerts: int = 0) -> DepartmentCard:
	var v := UiKit.vbox(8)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(v)
	var top := UiKit.hbox(8)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(top)
	var ic := UiIcon.new(icon_name, UiKit.ACCENT, UiTokens.ICON_LARGE)
	top.add_child(ic)
	top.add_child(UiKit.spacer())
	_badge = StatusBadge.new()
	top.add_child(_badge)
	var t := UiKit.label(title_text, UiTokens.CARD_TITLE - 1, UiKit.TEXT, "semibold")
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size.x = 100
	v.add_child(t)
	_status = UiKit.label("", UiTokens.MIN_TEXT, UiKit.MUTED)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size.x = 100
	v.add_child(_status)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(150, 118)
	set_status(status, alerts)
	return self


func set_status(text: String, alerts: int) -> void:
	_status.text = text
	_status.visible = text != ""
	if alerts > 0:
		_badge.setup(str(alerts), "warn")
	_badge.visible = alerts > 0
