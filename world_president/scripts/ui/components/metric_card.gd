class_name MetricCard
extends TapCard
## Indicator card: title, big value, trend arrow and short note. Values are
## updated in place (set_value) instead of rebuilding the screen.

var _title: Label
var _value: Label
var _arrow: UiIcon
var _note: Label
var good_when_up := true
var show_trend := true
var big := false


func _init() -> void:
	super._init()
	var v := UiKit.vbox(4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(v)
	# Title row: title (wraps, never cut) + trend arrow; the value gets the
	# full card width below it.
	var row := UiKit.hbox(6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(row)
	_title = UiKit.label("", UiTokens.SECONDARY, UiKit.MUTED)
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title.custom_minimum_size.x = 60
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_title)
	_arrow = UiIcon.new("flat", UiKit.MUTED, 20)
	_arrow.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(_arrow)
	_value = UiKit.label("", UiTokens.METRIC_SECONDARY, UiKit.TEXT, "semibold")
	_value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_value.custom_minimum_size.x = 60
	v.add_child(_value)
	_note = UiKit.label("", UiTokens.MIN_TEXT, UiKit.MUTED)
	_note.visible = false
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.custom_minimum_size.x = 60
	v.add_child(_note)
	set_padding(12)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(150, 0)
	interactive = false


func setup(title_text: String, value: String, delta: float = 0.0, good_up: bool = true, trend := true,
		note := "", large := false) -> MetricCard:
	_title.text = title_text
	good_when_up = good_up
	show_trend = trend
	big = large
	if large:
		_value.add_theme_font_size_override("font_size", UiKit.fs(UiTokens.METRIC_MAIN))
	set_value(value, delta, note, false)
	return self


## Makes the card tappable (opens details).
func on_tap(cb: Callable) -> MetricCard:
	interactive = true
	pressed.connect(cb)
	return self


func set_value(value: String, delta: float = 0.0, note := "", animate := true) -> void:
	var changed := _value.text != value and _value.text != ""
	_value.text = value
	_arrow.visible = show_trend
	if show_trend:
		var col := UiKit.trend_color(delta, good_when_up)
		_arrow.set_icon("up" if delta > 1e-9 else ("down" if delta < -1e-9 else "flat"), col)
		_value.add_theme_color_override("font_color", col if absf(delta) > 1e-9 else UiKit.TEXT)
	_note.text = note
	_note.visible = note != ""
	if changed and animate:
		UiKit.flash(_value)
