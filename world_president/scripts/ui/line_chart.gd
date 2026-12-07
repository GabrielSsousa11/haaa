class_name LineChart
extends Control
## Line chart for history series. Interactive: hovering or touching the chart
## shows the value of the nearest point. unit: "pct" (decimals shown as %),
## "usd_bn" or "num".

var series: Array = []
var title_text: String = ""
var color: Color = UiKit.ACCENT
var reference: float = NAN   # optional horizontal reference line (e.g. inflation target)
var unit := "pct"
var _hover := -1


func _init() -> void:
	custom_minimum_size = Vector2(0, 150)
	mouse_filter = Control.MOUSE_FILTER_PASS
	mouse_exited.connect(func() -> void:
		_hover = -1
		queue_redraw())


func set_data(values: Array, title_t: String, col: Color = UiKit.ACCENT, ref: float = NAN, unit_t: String = "pct") -> void:
	series = values
	title_text = title_t
	color = col
	reference = ref
	unit = unit_t
	queue_redraw()


func _fmt(v: float) -> String:
	match unit:
		"usd_bn":
			return Loc.usd_bn(v)
		"num":
			return Loc.num(v, 2)
	return Loc.pct(v)


func _area() -> Rect2:
	return Rect2(Vector2(54, 32), size - Vector2(64, 44))


func _gui_input(event: InputEvent) -> void:
	if series.size() < 2:
		return
	if event is InputEventMouseMotion or event is InputEventScreenDrag or event is InputEventScreenTouch:
		var pos: Vector2 = event.position
		var a := _area()
		var t := clampf((pos.x - a.position.x) / maxf(a.size.x, 1.0), 0.0, 1.0)
		var idx := roundi(t * float(series.size() - 1))
		if idx != _hover:
			_hover = idx
			queue_redraw()


func _draw() -> void:
	var font := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.FIELD)
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.BORDER, false, 1.0)
	draw_string(font, Vector2(10, 22), title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.fs(16), UiKit.MUTED)
	if series.size() < 2:
		draw_string(font, Vector2(10, size.y * 0.6), Loc.t("chart.no_data"), HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.fs(15), UiKit.MUTED)
		return
	var lo := INF
	var hi := -INF
	for v in series:
		lo = minf(lo, float(v))
		hi = maxf(hi, float(v))
	if not is_nan(reference):
		lo = minf(lo, reference)
		hi = maxf(hi, reference)
	var min_span := 0.005 if unit == "pct" else maxf(absf(hi) * 0.02, 1e-6)
	if hi - lo < min_span:
		hi += min_span * 0.5
		lo -= min_span * 0.5
	var area := _area()
	var y_of := func(v: float) -> float: return area.end.y - (v - lo) / (hi - lo) * area.size.y
	if lo < 0.0 and hi > 0.0:
		var y0: float = y_of.call(0.0)
		draw_line(Vector2(area.position.x, y0), Vector2(area.end.x, y0), Color(UiKit.TEXT, 0.15), 1.0)
	if not is_nan(reference):
		var yr: float = y_of.call(reference)
		draw_dashed_line(Vector2(area.position.x, yr), Vector2(area.end.x, yr), UiKit.MUTED, 1.0, 6.0)
	var pts := PackedVector2Array()
	for i in series.size():
		var x := area.position.x + area.size.x * float(i) / float(series.size() - 1)
		pts.append(Vector2(x, y_of.call(float(series[i]))))
	draw_polyline(pts, color, 2.0, true)
	draw_string(font, Vector2(4, area.position.y + 12), _fmt(hi), HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.fs(13), UiKit.MUTED)
	draw_string(font, Vector2(4, area.end.y), _fmt(lo), HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.fs(13), UiKit.MUTED)
	draw_string(font, Vector2(area.end.x - 110, 22), _fmt(float(series[-1])), HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.fs(16), color)
	if _hover >= 0 and _hover < pts.size():
		var pt := pts[_hover]
		draw_line(Vector2(pt.x, area.position.y), Vector2(pt.x, area.end.y), Color(UiKit.TEXT, 0.25), 1.0)
		draw_circle(pt, 4.0, color)
		var txt := _fmt(float(series[_hover]))
		var tx := clampf(pt.x + 6.0, area.position.x, area.end.x - 100.0)
		draw_string(font, Vector2(tx, maxf(pt.y - 8.0, area.position.y + 12.0)), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.fs(14), UiKit.TEXT)
