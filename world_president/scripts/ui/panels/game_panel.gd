class_name GamePanel
extends ScrollContainer
## Base of the dashboard tabs. Subclasses rebuild their content in refresh();
## they read state and call GameManager, never engine internals that mutate.

var body: VBoxContainer


func _init() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	body = UiKit.vbox(10)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(body)


func refresh() -> void:
	pass


func section(text: String) -> void:
	var l := UiKit.label(text, 20, UiKit.ACCENT)
	body.add_child(l)


func grid() -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(g)
	return g


func p() -> CountryState:
	return GameManager.player()
