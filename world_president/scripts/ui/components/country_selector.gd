class_name CountrySelector
extends Button
## Big country button (flag + name + chevron). Tapping opens a searchable
## sheet with all countries; choosing one emits country_chosen. Replaces the
## long drop-down lists, which are hard to use on phones.

signal country_chosen(id: String)

var ids: Array = []
var current := ""
var _flag: TextureRect


func setup(country_ids: Array, selected: String) -> CountrySelector:
	ids = country_ids
	current = selected
	mouse_filter = Control.MOUSE_FILTER_PASS
	custom_minimum_size.y = UiTokens.BUTTON_H
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	expand_icon = false
	add_theme_constant_override("icon_max_width", 32)
	add_theme_font_size_override("font_size", UiKit.fs(UiTokens.BODY))
	pressed.connect(_open)
	_refresh()
	return self


static func flag_texture(id: String) -> Texture2D:
	var path := "res://assets/flags/%s.svg" % id
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


func _refresh() -> void:
	text = "  " + Loc.country_name(current) + "  ▾" if current != "" else Loc.t("common.choose_country")
	icon = flag_texture(current) if current != "" else null


func _open() -> void:
	var host: Node = get_tree().current_scene if get_tree() != null else null
	if host == null:
		return
	var sheet := ActionSheet.open_on(host, Loc.t("common.choose_country"))
	var search := LineEdit.new()
	search.placeholder_text = Loc.t("select.search")
	search.custom_minimum_size.y = UiTokens.BUTTON_H
	search.clear_button_enabled = true
	sheet.content.add_child(search)
	var list := UiKit.vbox(4)
	sheet.content.add_child(list)
	var sorted := ids.duplicate()
	sorted.sort_custom(func(a: String, b: String) -> bool: return Loc.country_name(a) < Loc.country_name(b))
	var fill := func(q: String) -> void:
		UiKit.clear(list)
		var n := 0
		for id in sorted:
			if q != "" and Loc.country_name(id).to_lower().find(q.to_lower()) < 0:
				continue
			n += 1
			if n > 60:
				list.add_child(UiKit.muted(Loc.t("common.refine_search")))
				break
			var b := Button.new()
			b.mouse_filter = Control.MOUSE_FILTER_PASS
			b.text = "  " + Loc.country_name(id)
			b.icon = flag_texture(id)
			b.add_theme_constant_override("icon_max_width", 32)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.custom_minimum_size.y = UiTokens.BUTTON_H
			b.flat = id != current
			b.pressed.connect(func() -> void:
				current = id
				_refresh()
				sheet.dismiss()
				country_chosen.emit(id))
			list.add_child(b)
	search.text_changed.connect(func(q: String) -> void: fill.call(q))
	fill.call("")
