class_name StatusBadge
extends PanelContainer
## Small pill with icon + text; severity is shown by icon and text, not only colour.

var _label: Label
var _icon: UiIcon


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := UiKit.hbox(4)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(h)
	_icon = UiIcon.new("info", UiKit.TEXT, 16)
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(_icon)
	_label = UiKit.label("", UiTokens.MIN_TEXT, UiKit.TEXT, "semibold")
	h.add_child(_label)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func setup(text: String, severity: String = "info") -> StatusBadge:
	var col := UiKit.severity_color(severity)
	var sb := UiKit._box(Color(col.r, col.g, col.b, 0.16), col, 99, 8)
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	add_theme_stylebox_override("panel", sb)
	_label.text = text
	if text.length() > 28:
		_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_label.custom_minimum_size.x = 120
		_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		(get_child(0) as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.set_corner_radius_all(UiTokens.RADIUS_SMALL)
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
	_label.add_theme_color_override("font_color", col.lightened(0.25) if not UiKit.is_light() else col.darkened(0.25))
	_icon.set_icon(UiKit.severity_icon(severity), _label.get_theme_color("font_color"))
	return self
