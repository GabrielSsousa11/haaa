class_name LineChart
extends Control
## Minimal line chart for monthly series. Values are decimals shown as %.

var series: Array = []
var title_text: String = ""
var color: Color = UiKit.ACCENT
var reference: float = NAN   # optional horizontal reference line (e.g. inflation target)


func _init() -> void:
	custom_minimum_size = Vector2(0, 150)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_data(values: Array, title_t: String, col: Color = UiKit.ACCENT, ref: float = NAN) -> void:
	series = values
	title_text = title_t
	color = col
	reference = ref
	queue_redraw()


func _draw() -> void:
	var font := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), Color("0e1527"))
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.BORDER, false, 1.0)
	draw_string(font, Vector2(10, 22), title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UiKit.MUTED)
	if series.size() < 2:
		draw_string(font, Vector2(10, size.y * 0.6), Loc.t("chart.no_data"), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UiKit.MUTED)
		return
	var lo := INF
	var hi := -INF
	for v in series:
		lo = minf(lo, float(v))
		hi = maxf(hi, float(v))
	if not is_nan(reference):
		lo = minf(lo, reference)
		hi = maxf(hi, reference)
	if hi - lo < 0.005:
		hi += 0.0025
		lo -= 0.0025
	var area := Rect2(Vector2(54, 32), size - Vector2(64, 44))
	var y_of := func(v: float) -> float: return area.end.y - (v - lo) / (hi - lo) * area.size.y
	if lo < 0.0 and hi > 0.0:
		var y0: float = y_of.call(0.0)
		draw_line(Vector2(area.position.x, y0), Vector2(area.end.x, y0), Color(1, 1, 1, 0.15), 1.0)
	if not is_nan(reference):
		var yr: float = y_of.call(reference)
		draw_dashed_line(Vector2(area.position.x, yr), Vector2(area.end.x, yr), UiKit.MUTED, 1.0, 6.0)
	var pts := PackedVector2Array()
	for i in series.size():
		var x := area.position.x + area.size.x * float(i) / float(series.size() - 1)
		pts.append(Vector2(x, y_of.call(float(series[i]))))
	draw_polyline(pts, color, 2.0, true)
	draw_string(font, Vector2(4, area.position.y + 12), Loc.pct(hi), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiKit.MUTED)
	draw_string(font, Vector2(4, area.end.y), Loc.pct(lo), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiKit.MUTED)
	draw_string(font, Vector2(area.end.x - 90, 22), Loc.pct(float(series[-1])), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)
