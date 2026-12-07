class_name ActionSheet
extends Control
## Modal bottom sheet: dims the screen and slides a panel up from the bottom.
## Tap outside, the close button or Android "back" dismisses it. Content goes
## into `content`. Sheets register in a stack so the shell can close the top
## one on back.

signal closed

static var stack: Array = []

var content: VBoxContainer
var _panel: PanelContainer
var _closing := false


static func open_on(host: Node, title_text: String) -> ActionSheet:
	var s := ActionSheet.new()
	s._build(title_text)
	host.add_child(s)
	return s


static func close_top() -> bool:
	while not stack.is_empty():
		var s: Variant = stack.back()
		if is_instance_valid(s):
			(s as ActionSheet).dismiss()
			return true
		stack.pop_back()
	return false


func _build(title_text: String) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 50
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
			dismiss())
	add_child(dim)
	_panel = PanelContainer.new()
	var sb := UiKit._box(UiKit.PANEL, UiKit.BORDER, UiTokens.RADIUS + 4, UiTokens.CARD_PADDING)
	sb.corner_radius_bottom_left = 0
	sb.corner_radius_bottom_right = 0
	sb.content_margin_top = 10
	sb.content_margin_bottom = UiTokens.CARD_PADDING + 8
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.anchor_left = 0.0
	_panel.anchor_right = 1.0
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(_panel)
	var outer := UiKit.vbox(8)
	_panel.add_child(outer)
	var grip := ColorRect.new()
	grip.color = UiKit.BORDER
	grip.custom_minimum_size = Vector2(44, 5)
	grip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	outer.add_child(grip)
	var head := UiKit.hbox(8)
	outer.add_child(head)
	var t := UiKit.label(title_text, UiTokens.CARD_TITLE, UiKit.TEXT, "semibold")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	head.add_child(UiKit.icon_button("close", Loc.t("common.close"), dismiss))
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiKit.touch_friendly(sc)
	outer.add_child(sc)
	content = UiKit.vbox(8)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(content)
	# Height follows the content, up to 80% of the screen.
	content.resized.connect(func() -> void:
		sc.custom_minimum_size.y = minf(content.get_combined_minimum_size().y, get_viewport_rect().size.y * 0.75))
	stack.append(self)


func _ready() -> void:
	var t := UiSettings.animation_time(UiTokens.ANIM_NORMAL)
	if t > 0.0:
		_panel.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_panel, "modulate:a", 1.0, t)


## Adds a large row action (icon + text) that closes the sheet and calls cb.
func add_action(icon_name: String, text: String, cb: Callable, desc: String = "") -> NavigationCard:
	var n := NavigationCard.new().setup(icon_name, text, desc)
	n.pressed.connect(func() -> void:
		dismiss()
		cb.call())
	content.add_child(n)
	return n


func dismiss() -> void:
	if _closing:
		return
	_closing = true
	stack.erase(self)
	closed.emit()
	queue_free()
