class_name ProgressMeter
extends VBoxContainer
## Labelled progress bar (e.g. approval). The value is also written as text.

var _bar: ProgressBar
var _text: Label


func setup(caption: String, value: float, col: Color = UiKit.ACCENT, height: float = 14.0) -> ProgressMeter:
	add_theme_constant_override("separation", 4)
	if caption != "":
		add_child(UiKit.label(caption, UiTokens.SECONDARY, UiKit.MUTED))
	_bar = ProgressBar.new()
	_bar.min_value = 0.0
	_bar.max_value = 1.0
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(0, height)
	_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var fill := UiKit._box(col, col, 7, 0)
	_bar.add_theme_stylebox_override("fill", fill)
	add_child(_bar)
	set_value(value)
	return self


func set_value(v: float) -> void:
	var t := UiSettings.animation_time(UiTokens.ANIM_SLOW)
	if t > 0.0 and is_inside_tree():
		create_tween().tween_property(_bar, "value", clampf(v, 0.0, 1.0), t)
	else:
		_bar.value = clampf(v, 0.0, 1.0)
