class_name CompareChart
extends Control
## Two monthly paths on the same axes: without the decision (reference,
## dashed, muted) and with it (accent). Used by WORLD FORECAST.

var reference: Array = []
var policy: Array = []
var title_text := ""
var unit := "pct"   # "pct" shares (0.05 = 5%); "index" relative to the first point; "num" plain numbers
var legend_ref := ""
var legend_pol := ""


func setup(title_t: String, ref: Array, pol: Array, unit_t: String = "pct", leg_ref: String = "", leg_pol: String = "") -> CompareChart:
	title_text = title_t
	legend_ref = leg_ref
	legend_pol = leg_pol
	reference = ref
	policy = pol
	unit = unit_t
	custom_minimum_size = Vector2(0, 200)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_PASS
	return self


func _fmt(v: float) -> String:
	if unit == "index":
		return Loc.num(v, 1)
	if unit == "num":
		return Loc.num(v, 2)
	return Loc.pct(v, 1)


func _values(a: Array) -> Array:
	if unit != "index" or a.is_empty():
		return a
	var base := maxf(float(a[0]), 1e-12) if reference.is_empty() else maxf(float(reference[0]), 1e-12)
	return a.map(func(v: float) -> float: return float(v) / base * 100.0)


func _draw() -> void:
	var font := UiKit.font("regular")
	var small := UiKit.fs(UiTokens.MIN_TEXT)
	draw_style_box(UiKit._box(UiKit.FIELD, UiKit.BORDER, UiTokens.RADIUS_SMALL), Rect2(Vector2.ZERO, size))
	draw_string(font, Vector2(12, 22), title_text, HORIZONTAL_ALIGNMENT_LEFT, size.x - 24, UiKit.fs(UiTokens.SECONDARY), UiKit.MUTED)
	var ref := _values(reference)
	var pol := _values(policy)
	if ref.size() < 2 or pol.size() < 2:
		return
	var lo := INF
	var hi := -INF
	for v in ref + pol:
		lo = minf(lo, float(v))
		hi = maxf(hi, float(v))
	var span := maxf(hi - lo, 0.002 if unit == "pct" else (0.02 if unit == "num" else 0.2))
	hi = lo + span
	lo -= span * 0.1
	hi += span * 0.1
	var area := Rect2(Vector2(56, 34), Vector2(maxf(size.x - 68, 10), maxf(size.y - 70, 10)))
	for k in 3:
		var gv := lo + (hi - lo) * float(k) / 2.0
		var gy := area.end.y - (gv - lo) / (hi - lo) * area.size.y
		draw_line(Vector2(area.position.x, gy), Vector2(area.end.x, gy), Color(UiKit.TEXT, 0.07), 1.0)
		draw_string(font, Vector2(6, gy + small * 0.35), _fmt(gv), HORIZONTAL_ALIGNMENT_LEFT, area.position.x - 8, small, UiKit.MUTED)
	var lines := [[ref, UiKit.MUTED, true], [pol, UiKit.ACCENT, false]]
	for ln in lines:
		var vals: Array = ln[0]
		var pts := PackedVector2Array()
		for i in vals.size():
			var x := area.position.x + area.size.x * float(i) / float(maxi(vals.size() - 1, 1))
			pts.append(Vector2(x, area.end.y - (float(vals[i]) - lo) / (hi - lo) * area.size.y))
		if bool(ln[2]):
			for i in pts.size() - 1:
				draw_dashed_line(pts[i], pts[i + 1], ln[1], 2.0, 5.0)
		else:
			draw_polyline(pts, ln[1], 2.5, true)
	# Legend.
	var ly := size.y - 14
	draw_dashed_line(Vector2(12, ly - 4), Vector2(30, ly - 4), UiKit.MUTED, 2.0, 4.0)
	draw_string(font, Vector2(34, ly), legend_ref if legend_ref != "" else Loc.t("forecast.without"), HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.45, small, UiKit.MUTED)
	draw_line(Vector2(size.x * 0.5, ly - 4), Vector2(size.x * 0.5 + 18, ly - 4), UiKit.ACCENT, 2.5)
	draw_string(font, Vector2(size.x * 0.5 + 22, ly), legend_pol if legend_pol != "" else Loc.t("forecast.with"), HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.45, small, UiKit.TEXT)
