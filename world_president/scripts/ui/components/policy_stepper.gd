class_name PolicyStepper
extends VBoxContainer
## Large value editor used by every policy editor: title and value on top,
## then [-] big slider [+]. Tapping the value allows typing an exact number.
## Values are only formatted for display; the slider keeps the exact value.

signal value_changed(v: float)

var slider: HSlider
var _value_btn: Button
var _edit: LineEdit
var _fmt: Callable
var _percent := false


func setup(title_text: String, min_v: float, max_v: float, step_v: float, value: float, fmt: Callable) -> PolicyStepper:
	_fmt = fmt
	_percent = str(fmt.call(1.0)).strip_edges().ends_with("%") and max_v <= 5.0
	add_theme_constant_override("separation", 4)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var top := UiKit.hbox(8)
	add_child(top)
	var t := UiKit.label(title_text, UiTokens.BODY, UiKit.TEXT)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.custom_minimum_size.x = 100
	top.add_child(t)
	_value_btn = Button.new()
	_value_btn.flat = true
	_value_btn.mouse_filter = Control.MOUSE_FILTER_PASS
	_value_btn.custom_minimum_size = Vector2(UiTokens.MIN_TOUCH * 2, UiTokens.MIN_TOUCH)
	_value_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_value_btn.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_value_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_value_btn.size_flags_stretch_ratio = 1.2
	_value_btn.add_theme_font_override("font", UiKit.font("semibold"))
	_value_btn.add_theme_font_size_override("font_size", UiKit.fs(UiTokens.CARD_TITLE))
	_value_btn.add_theme_color_override("font_color", UiKit.ACCENT)
	_value_btn.tooltip_text = Loc.t("common.tap_to_type")
	_value_btn.pressed.connect(_start_edit)
	top.add_child(_value_btn)
	_edit = LineEdit.new()
	_edit.visible = false
	_edit.custom_minimum_size = Vector2(120, UiTokens.MIN_TOUCH)
	_edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER_DECIMAL
	_edit.text_submitted.connect(func(_t: String) -> void: _commit_edit())
	_edit.focus_exited.connect(_commit_edit)
	top.add_child(_edit)
	var row := UiKit.hbox(8)
	add_child(row)
	var minus := UiKit.icon_button("minus", Loc.t("common.decrease"), func() -> void: slider.value -= step_v)
	row.add_child(minus)
	slider = HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step_v
	slider.value = value
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.custom_minimum_size = Vector2(120, UiTokens.MIN_TOUCH)
	slider.mouse_filter = Control.MOUSE_FILTER_STOP
	row.add_child(slider)
	var plus := UiKit.icon_button("plus", Loc.t("common.increase"), func() -> void: slider.value += step_v)
	row.add_child(plus)
	slider.value_changed.connect(_on_value)
	_on_value(value)
	return self


## Re-reads the formatter (e.g. when it shows "current → new").
func refresh_display() -> void:
	_value_btn.text = str(_fmt.call(slider.value))


func _on_value(v: float) -> void:
	_value_btn.text = str(_fmt.call(v))
	value_changed.emit(v)


func _start_edit() -> void:
	_edit.text = Loc.num(slider.value * (100.0 if _percent else 1.0), 2).replace(Loc.decimal_sep() + "00", "")
	_value_btn.visible = false
	_edit.visible = true
	_edit.grab_focus()
	_edit.select_all()


func _commit_edit() -> void:
	if not _edit.visible:
		return
	var txt := _edit.text.strip_edges().replace("%", "").replace(" ", "")
	if Loc.decimal_sep() == ",":
		txt = txt.replace(".", "").replace(",", ".")
	if txt.is_valid_float():
		slider.value = float(txt) / (100.0 if _percent else 1.0)
	_edit.visible = false
	_value_btn.visible = true
