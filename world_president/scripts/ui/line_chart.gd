class_name LineChart
extends Control
## Line chart for history series. Interactive: hovering or touching the chart
## shows a tooltip with the value of the nearest point. unit: "pct" (decimals
## shown as %), "usd_bn" or "num". Grid lines and axis values are labelled;
## values are only rounded for display.

var series: Array = []
var title_text: String = ""
var color: Color = UiKit.ACCENT
var reference: float = NAN   # optional horizontal reference line (e.g. inflation target)
var unit := "pct"
var _hover := -1
var _hover_label := Callable()   # optional idx -> caption (e.g. month) for the tooltip
var x_labels: Array = []   # optional [first, last] captions under the x axis


func _init() -> void:
	custom_minimum_size = Vector2(0, 190)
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
	var left := 12.0 + UiKit.fs(13) * 4.2
	return Rect2(Vector2(left, 36), size - Vector2(left + 12, 36 + 30))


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
	var font := UiKit.font("regular")
	var bold := UiKit.font("semibold")
	var small := UiKit.fs(UiTokens.MIN_TEXT)
	draw_style_box(UiKit._box(UiKit.FIELD, UiKit.BORDER, UiTokens.RADIUS_SMALL), Rect2(Vector2.ZERO, size))
	draw_string(font, Vector2(12, 24), title_text, HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.55, UiKit.fs(UiTokens.SECONDARY), UiKit.MUTED)
	if series.size() < 2:
		draw_string(font, Vector2(12, size.y * 0.6), Loc.t("chart.no_data"), HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.fs(UiTokens.SECONDARY), UiKit.MUTED)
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
	var pad := (hi - lo) * 0.08
	hi += pad
	lo -= pad
	var area := _area()
	var y_of := func(v: float) -> float: return area.end.y - (v - lo) / (hi - lo) * area.size.y
	# Grid: 4 horizontal lines with values.
	for k in 4:
		var gv := lo + (hi - lo) * float(k) / 3.0
		var gy: float = y_of.call(gv)
		draw_line(Vector2(area.position.x, gy), Vector2(area.end.x, gy), Color(UiKit.TEXT, 0.07), 1.0)
		draw_string(font, Vector2(6, gy + small * 0.35), _fmt(gv), HORIZONTAL_ALIGNMENT_LEFT, area.position.x - 10, small, UiKit.MUTED)
	if lo < 0.0 and hi > 0.0:
		var y0: float = y_of.call(0.0)
		draw_line(Vector2(area.position.x, y0), Vector2(area.end.x, y0), Color(UiKit.TEXT, 0.25), 1.0)
	if not is_nan(reference):
		var yr: float = y_of.call(reference)
		draw_dashed_line(Vector2(area.position.x, yr), Vector2(area.end.x, yr), UiKit.ACCENT, 1.5, 6.0)
	var pts := PackedVector2Array()
	for i in series.size():
		var x := area.position.x + area.size.x * float(i) / float(maxi(series.size() - 1, 1))
		pts.append(Vector2(x, y_of.call(float(series[i]))))
	# Soft fill under the line.
	var poly := pts.duplicate()
	poly.append(Vector2(area.end.x, area.end.y))
	poly.append(Vector2(area.position.x, area.end.y))
	if poly.size() >= 3:
		draw_colored_polygon(poly, Color(color, 0.10))
	draw_polyline(pts, color, 2.5, true)
	draw_circle(pts[-1], 4.0, color)
	var last := _fmt(float(series[-1]))
	draw_string(bold, Vector2(size.x - 12 - bold.get_string_size(last, HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.fs(UiTokens.BODY)).x, 26), last, HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.fs(UiTokens.BODY), color)
	if x_labels.size() == 2:
		draw_string(font, Vector2(area.position.x, size.y - 8), str(x_labels[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, small, UiKit.MUTED)
		var xl := str(x_labels[1])
		draw_string(font, Vector2(area.end.x - font.get_string_size(xl, HORIZONTAL_ALIGNMENT_LEFT, -1, small).x, size.y - 8), xl, HORIZONTAL_ALIGNMENT_LEFT, -1, small, UiKit.MUTED)
	if _hover >= 0 and _hover < pts.size():
		var pt := pts[_hover]
		draw_line(Vector2(pt.x, area.position.y), Vector2(pt.x, area.end.y), Color(UiKit.TEXT, 0.3), 1.0)
		draw_circle(pt, 6.0, color)
		var txt := _fmt(float(series[_hover]))
		if _hover_label.is_valid():
			txt = str(_hover_label.call(_hover)) + "  " + txt
		var fsz := UiKit.fs(UiTokens.SECONDARY)
		var tw := bold.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x + 20
		var bx := clampf(pt.x - tw * 0.5, 2.0, size.x - tw - 2.0)
		var by := maxf(pt.y - fsz - 26.0, 2.0)
		draw_style_box(UiKit._box(UiKit.PANEL, color, 8), Rect2(bx, by, tw, fsz + 14))
		draw_string(bold, Vector2(bx + 10, by + fsz + 3), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, UiKit.TEXT)
