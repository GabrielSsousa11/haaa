extends Control
## Boot screen: validates that the static data loaded, then opens the menu.

func _ready() -> void:
	theme = UiKit.theme()
	var bg := ColorRect.new()
	bg.color = UiKit.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var box := UiKit.vbox(12)
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(box)
	var t := UiKit.label("WORLD PRESIDENT", 54, UiKit.ACCENT)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	var s := UiKit.label("GLOBAL POWER", 24, UiKit.MUTED)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(s)
	if not GameManager.repo.is_loaded():
		box.add_child(UiKit.label(Loc.t("boot.data_error"), 20, UiKit.BAD))
		return
	await get_tree().create_timer(0.6).timeout
	get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")
