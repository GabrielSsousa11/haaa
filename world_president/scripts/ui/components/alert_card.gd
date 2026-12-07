class_name AlertCard
extends PanelContainer
## Alert with severity icon, title, text, optional detail lines and actions.

var body: VBoxContainer


func setup(severity: String, title_text: String, text: String = "") -> AlertCard:
	var col := UiKit.severity_color(severity)
	var sb := UiKit._box(UiKit.PANEL_2, col.darkened(0.2), UiTokens.RADIUS, UiTokens.CARD_PADDING)
	sb.border_width_left = 5
	add_theme_stylebox_override("panel", sb)
	body = UiKit.vbox(6)
	add_child(body)
	var top := UiKit.hbox(10)
	body.add_child(top)
	var ic := UiIcon.new(UiKit.severity_icon(severity), col, 24)
	ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	top.add_child(ic)
	var t := UiKit.label(title_text, UiTokens.BODY, UiKit.TEXT, "semibold")
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.custom_minimum_size.x = 120
	top.add_child(t)
	if text != "":
		body.add_child(UiKit.muted(text, UiTokens.SECONDARY))
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return self


func line(text: String) -> AlertCard:
	body.add_child(UiKit.muted("• " + text, UiTokens.SECONDARY))
	return self


func action(text: String, cb: Callable, primary := false) -> Button:
	var b := UiKit.primary_button(text, cb) if primary else UiKit.button(text, cb)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(b)
	return b
