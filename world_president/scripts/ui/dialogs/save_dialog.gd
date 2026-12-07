class_name SaveDialog
extends AcceptDialog
## Save / load slots in a dialog (main menu). mode = "save" or "load".
## The content is the shared SaveList; the dialog fits narrow screens.

signal loaded


func _init(m: String) -> void:
	title = Loc.t("save.title_" + m)
	ok_button_text = Loc.t("common.close")
	var vs := UiKit.view_size()
	min_size = Vector2i(int(minf(640.0, vs.x - 24.0)), int(minf(520.0, vs.y - 80.0)))
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiKit.touch_friendly(sc)
	var list := SaveList.new().setup(m)
	list.loaded.connect(func() -> void:
		loaded.emit()
		hide())
	sc.add_child(list)
	add_child(sc)
