class_name PanelPage
extends ShellPage
## Adapter: shows an existing GamePanel inside the new shell without changing
## its logic. The panel keeps its own scroll; the page title comes from the
## shell's PageHeader.

var panel: GamePanel


func setup(r: String, p_panel: GamePanel) -> PanelPage:
	route = r
	panel = p_panel
	remove_child(scroll)
	scroll.queue_free()
	panel.show_title = false
	panel.navigate_to.connect(func(r2: String) -> void: navigate.emit(r2))
	add_child(panel)
	return self


func show_page() -> void:
	if not _built:
		_built = true
		panel.open()
	else:
		panel.refresh_in_place()


func update() -> void:
	panel.refresh_in_place()
