class_name BottomNavigation
extends PanelContainer
## Persistent bottom bar: Início, Mapa, Notícias, Assessor, Mais. Icon + text,
## the selected tab is highlighted (colour + bar + bold), badges show counts.

signal tab_selected(id: String)

const TABS := ["home", "map", "news", "advisor", "more"]

var _items := {}
var _selected := ""


func _init() -> void:
	var sb := UiKit._box(UiKit.PANEL, UiKit.BORDER, 0, 0)
	sb.border_width_left = 0
	sb.border_width_right = 0
	sb.border_width_bottom = 0
	add_theme_stylebox_override("panel", sb)
	custom_minimum_size.y = UiTokens.BOTTOM_NAV_H
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	add_child(row)
	for id in TABS:
		var item := TapCard.new()
		item.flat = true
		item.set_padding(2)
		item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item.custom_minimum_size = Vector2(UiTokens.MIN_TOUCH, UiTokens.BOTTOM_NAV_H)
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 2)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.add_child(v)
		var bar := ColorRect.new()
		bar.custom_minimum_size = Vector2(28, 3)
		bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(bar)
		var icon_row := HBoxContainer.new()
		icon_row.alignment = BoxContainer.ALIGNMENT_CENTER
		icon_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(icon_row)
		var ic := UiIcon.new(id, UiKit.MUTED, UiTokens.ICON)
		icon_row.add_child(ic)
		var badge := UiKit.label("", 12, UiKit.BAD, "bold")
		badge.visible = false
		icon_row.add_child(badge)
		var l := UiKit.label(Loc.t("tab." + id), UiTokens.MIN_TEXT, UiKit.MUTED)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.clip_text = true
		l.custom_minimum_size.x = 40
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
		item.pressed.connect(func() -> void: tab_selected.emit(id))
		row.add_child(item)
		_items[id] = {"icon": ic, "label": l, "bar": bar, "badge": badge}


func set_selected(id: String) -> void:
	_selected = id
	for k in _items:
		var on: bool = k == id
		var it: Dictionary = _items[k]
		(it["icon"] as UiIcon).set_icon(k, UiKit.ACCENT if on else UiKit.MUTED)
		var l: Label = it["label"]
		l.add_theme_color_override("font_color", UiKit.ACCENT if on else UiKit.MUTED)
		l.add_theme_font_override("font", UiKit.font("bold" if on else "regular"))
		(it["bar"] as ColorRect).color = UiKit.ACCENT if on else Color(0, 0, 0, 0)


func set_badge(id: String, count: int) -> void:
	if not _items.has(id):
		return
	var b: Label = _items[id]["badge"]
	b.text = (str(count) if count < 100 else "99+") if count > 0 else ""
	b.visible = count > 0
