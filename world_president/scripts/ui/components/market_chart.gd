class_name MarketChart
extends VBoxContainer
## Price / index chart with the ranges of 6.10: 7 days, 30 days, 3 months,
## 6 months, 1 year, 5 years and the whole match. Short ranges use the daily
## series (trading days), 1 and 5 years the weekly series, "all" the monthly
## one. Always labelled as simulated.

const RANGES := ["7d", "30d", "3m", "6m", "1y", "5y", "all"]
const POINTS := {"7d": 5, "30d": 22, "3m": 65, "6m": 130, "1y": 52, "5y": 260, "all": 0}
const DAYS := {"7d": 7, "30d": 30, "3m": 91, "6m": 182, "1y": 365, "5y": 1826}

var chart: LineChart
var _daily: Array = []
var _weekly: Array = []
var _monthly: Array = []
var _title := ""
var _color := UiKit.ACCENT
var _range := "3m"
var _chips: Array[Button] = []
var _caption: Label


func setup(title_text: String, daily: Array, weekly: Array, monthly: Array, col: Color = UiKit.ACCENT, start_range: String = "3m") -> MarketChart:
	_title = title_text
	_daily = daily
	_weekly = weekly
	_monthly = monthly
	_color = col
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 6)
	var chips := UiKit.flow(6)
	add_child(chips)
	for r in RANGES:
		var b := Button.new()
		b.toggle_mode = true
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.text = Loc.t("market.range." + r)
		b.custom_minimum_size = Vector2(UiTokens.MIN_TOUCH * 1.1, UiTokens.MIN_TOUCH)
		b.add_theme_font_size_override("font_size", UiKit.fs(UiTokens.SECONDARY))
		b.pressed.connect(_set_range.bind(r))
		chips.add_child(b)
		_chips.append(b)
	chart = LineChart.new()
	chart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(chart)
	_caption = UiKit.label("", UiTokens.MIN_TEXT, UiKit.MUTED)
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_caption)
	_set_range(start_range)
	return self


func _series(r: String) -> Array:
	var src: Array = _monthly if r == "all" else (_weekly if r in ["1y", "5y"] else _daily)
	var n := int(POINTS[r])
	if n <= 0 or src.size() <= n + 1:
		return src.duplicate()
	return src.slice(src.size() - n - 1)


func _set_range(r: String) -> void:
	_range = r
	for i in _chips.size():
		_chips[i].button_pressed = RANGES[i] == r
	var data := _series(r)
	chart.set_data(data, _title, _color, NAN, "num")
	var today := GameManager.world.day_index if GameManager.world != null else 0
	var start := 0 if r == "all" else maxi(today - int(DAYS[r]), 0)
	chart.x_labels = [_date(start), _date(today)] if data.size() >= 2 else []
	var change := float(data[-1]) / maxf(float(data[0]), 1e-9) - 1.0 if data.size() >= 2 else 0.0
	_caption.text = Loc.t("market.chart_caption", {"change": Loc.signed_pct(change), "range": Loc.t("market.range_long." + r)})


static func _date(day: int) -> String:
	var d := SimCalendar.date_of(day)
	return "%02d/%02d/%02d" % [int(d["day"]), int(d["month"]), int(d["year"]) % 100]
