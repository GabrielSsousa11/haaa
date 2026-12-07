class_name ShellPage
extends VBoxContainer
## Base of every page shown by the shell. A page is created once per route and
## cached, so its scroll position and filters survive navigation. build()
## creates the content; update() is called after simulation changes and should
## only change values in place when possible (no full rebuild every month).

signal navigate(route: String)

var route := ""
var scroll: ScrollContainer
var body: VBoxContainer
var _built := false


func _init() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	UiKit.touch_friendly(scroll)
	add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, UiTokens.PAGE_MARGIN)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", UiTokens.PAGE_MARGIN * 2)
	scroll.add_child(margin)
	body = UiKit.vbox(UiTokens.GAP + 2)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_child(body)


## Called each time the page becomes visible.
func show_page() -> void:
	if not _built:
		_built = true
		build()
	else:
		update()


func build() -> void:
	pass


## Default update: rebuild keeping the scroll position.
func update() -> void:
	var v := scroll.scroll_vertical
	UiKit.clear(body)
	build()
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if is_inside_tree():
		scroll.scroll_vertical = v


func w() -> WorldState:
	return GameManager.world


func p() -> CountryState:
	return GameManager.player()


func go(r: String) -> void:
	navigate.emit(r)


## Card grid that is 2 columns on phones and more on wide screens.
func card_grid(min_w: float = 160.0) -> GridContainer:
	var g := GridContainer.new()
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", UiTokens.GAP)
	g.add_theme_constant_override("v_separation", UiTokens.GAP)
	var cols := clampi(int((UiKit.view_size().x - UiTokens.PAGE_MARGIN * 2) / (min_w + UiTokens.GAP)), 2, 4)
	g.columns = cols
	return g
