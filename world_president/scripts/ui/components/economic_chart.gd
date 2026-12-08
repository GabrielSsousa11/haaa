class_name EconomicChart
extends VBoxContainer
## Chart card: legend (series name, current value and trend over the chosen
## period), period chips (1 year / 3 years / all) and a LineChart with touch
## tooltips. Monthly history is assumed (one point per month).

var chart: LineChart
var _values: Array = []
var _title := ""
var _color := Color.WHITE
var _ref := NAN
var _unit := "pct"
var _good_up := true
var _months := 36
var _legend: HBoxContainer
var _chips: Array[Button] = []
var _start_day := -1


func setup(title_text: String, values: Array, col: Color = UiKit.ACCENT, ref: float = NAN, unit: String = "pct", good_up: bool = true, start_day: int = -1) -> EconomicChart:
	_title = title_text
	_values = values
	_color = col
	_ref = ref
	_unit = unit
	_good_up = good_up
	_start_day = start_day
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 6)
	_legend = UiKit.hbox(8)
	add_child(_legend)
	var chips := UiKit.hbox(6)
	add_child(chips)
	for m in [12, 36, 0]:
		var b := Button.new()
		b.toggle_mode = true
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.text = Loc.t("chart.range_%d" % m)
		b.custom_minimum_size = Vector2(UiTokens.MIN_TOUCH * 1.6, UiTokens.MIN_TOUCH)
		b.add_theme_font_size_override("font_size", UiKit.fs(UiTokens.SECONDARY))
		b.pressed.connect(_set_range.bind(m))
		chips.add_child(b)
		_chips.append(b)
	chart = LineChart.new()
	chart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(chart)
	_set_range(36)
	return self


func set_values(values: Array, start_day: int = -1) -> void:
	_values = values
	if start_day >= 0:
		_start_day = start_day
	_set_range(_months)


func _set_range(m: int) -> void:
	_months = m
	for i in _chips.size():
		_chips[i].button_pressed = [12, 36, 0][i] == m
	var data: Array = _values if m == 0 or _values.size() <= m else _values.slice(_values.size() - m)
	chart.set_data(data, _title, _color, _ref, _unit)
	var offset := _values.size() - data.size()
	if _start_day >= 0 and data.size() >= 2:
		chart.x_labels = [_month_label(offset), _month_label(_values.size() - 1)]
		chart._hover_label = func(i: int) -> String: return _month_label(offset + i)
	_update_legend(data)


func _month_label(idx: int) -> String:
	var d := SimCalendar.date_of(_start_day + idx * 30)
	return "%s/%d" % [Loc.t("month.%d" % d.month).substr(0, 3), d.year % 100]


func _update_legend(data: Array) -> void:
	UiKit.clear(_legend)
	var dot := ColorRect.new()
	dot.color = _color
	dot.custom_minimum_size = Vector2(14, 14)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_legend.add_child(dot)
	var name_l := UiKit.label(_title, UiTokens.SECONDARY, UiKit.MUTED)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_l.custom_minimum_size.x = 60
	_legend.add_child(name_l)
	if data.size() >= 2:
		var delta := float(data[-1]) - float(data[0])
		_legend.add_child(UiIcon.new("up" if delta > 1e-9 else ("down" if delta < -1e-9 else "flat"), UiKit.trend_color(delta, _good_up), 22))
		_legend.add_child(UiKit.label(chart._fmt(float(data[-1])), UiTokens.BODY, UiKit.TEXT, "semibold"))
	if not is_nan(_ref):
		var r := UiKit.label(Loc.t("chart.target", {"value": chart._fmt(_ref)}), UiTokens.MIN_TEXT, UiKit.ACCENT)
		r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.custom_minimum_size.x = 60
		_legend.add_child(r)
