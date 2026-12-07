class_name UiIcon
extends Control
## Line icons drawn in code on a 24x24 grid (no image files). Every icon used
## by the interface is defined here so the set stays consistent.

const NAMES := ["home", "map", "news", "advisor", "more", "back", "settings", "pause", "play", "speed",
	"economy", "government", "society", "industry", "diplomacy", "defense", "infra", "tech", "search",
	"plus", "minus", "center", "layers", "star", "chevron", "close", "history", "trophy", "save",
	"palette", "chart", "ranking", "help", "store", "exit", "alert", "info", "check", "up", "down", "flat"]

var icon := "home"
var color := Color.WHITE
var line_width := 2.0


func _init(name_v: String = "home", col: Color = Color.WHITE, size_v: float = UiTokens.ICON) -> void:
	icon = name_v
	color = col
	custom_minimum_size = Vector2(size_v, size_v)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_icon(name_v: String, col: Color) -> void:
	icon = name_v
	color = col
	queue_redraw()


func _p(x: float, y: float) -> Vector2:
	var s := minf(size.x, size.y) / 24.0
	var o := (size - Vector2(24, 24) * s) * 0.5
	return o + Vector2(x, y) * s


func _l(pts: Array) -> void:
	var arr := PackedVector2Array()
	for q in pts:
		arr.append(_p(q[0], q[1]))
	draw_polyline(arr, color, _w(), true)


func _w() -> float:
	return line_width * minf(size.x, size.y) / 24.0


func _c(x: float, y: float, r: float, filled := false) -> void:
	var s := minf(size.x, size.y) / 24.0
	if filled:
		draw_circle(_p(x, y), r * s, color)
	else:
		draw_arc(_p(x, y), r * s, 0, TAU, 32, color, _w(), true)


func _r(x: float, y: float, w: float, h: float) -> void:
	_l([[x, y], [x + w, y], [x + w, y + h], [x, y + h], [x, y]])


func _draw() -> void:
	match icon:
		"home":
			_l([[3, 11], [12, 3], [21, 11]]); _l([[5, 9.5], [5, 21], [19, 21], [19, 9.5]]); _l([[10, 21], [10, 15], [14, 15], [14, 21]])
		"map":
			_c(12, 12, 9); _l([[3, 12], [21, 12]]); _l([[12, 3], [12, 21]])
			var s := minf(size.x, size.y) / 24.0
			draw_arc(_p(12, 12), 4.5 * s, -PI / 2, PI / 2, 16, color, _w(), true)
			draw_arc(_p(12, 12), 4.5 * s, PI / 2, PI * 1.5, 16, color, _w(), true)
		"news":
			_r(3, 4, 15, 16); _l([[18, 8], [21, 8], [21, 18], [19.5, 20]]); _l([[6, 8], [15, 8]]); _l([[6, 12], [15, 12]]); _l([[6, 16], [12, 16]])
		"advisor":
			_c(12, 9, 6); _l([[9.5, 15], [9.5, 18], [14.5, 18], [14.5, 15]]); _l([[10, 21], [14, 21]])
		"more":
			_c(5, 12, 1.8, true); _c(12, 12, 1.8, true); _c(19, 12, 1.8, true)
		"back":
			_l([[15, 4], [7, 12], [15, 20]])
		"chevron":
			_l([[9, 5], [16, 12], [9, 19]])
		"settings":
			_c(12, 12, 3.5)
			for i in 8:
				var a := TAU * i / 8.0
				_l([[12 + cos(a) * 6.5, 12 + sin(a) * 6.5], [12 + cos(a) * 9.5, 12 + sin(a) * 9.5]])
			_c(12, 12, 6.5)
		"pause":
			var s2 := minf(size.x, size.y) / 24.0
			draw_rect(Rect2(_p(6, 4), Vector2(4, 16) * s2), color)
			draw_rect(Rect2(_p(14, 4), Vector2(4, 16) * s2), color)
		"play":
			draw_colored_polygon(PackedVector2Array([_p(7, 4), _p(20, 12), _p(7, 20)]), color)
		"speed":
			_l([[4, 5], [11, 12], [4, 19]]); _l([[12, 5], [19, 12], [12, 19]])
		"economy":
			_l([[3, 20], [21, 20]]); _l([[4, 16], [9, 11], [13, 14], [20, 6]]); _l([[15, 6], [20, 6], [20, 11]])
		"government":
			_l([[3, 9], [12, 3], [21, 9]]); _l([[3, 21], [21, 21]]); _l([[3, 9], [21, 9]])
			for x in [6, 10, 14, 18]:
				_l([[x, 11], [x, 19]])
		"society":
			_c(8, 8, 3); _c(16, 8, 3); _l([[2, 20], [2, 17], [5, 14], [11, 14], [14, 17], [14, 20]]); _l([[13, 14], [19, 14], [22, 17], [22, 20]])
		"industry":
			_l([[3, 21], [3, 10], [9, 14], [9, 10], [15, 14], [15, 4], [20, 4], [20, 21], [3, 21]])
		"diplomacy":
			_l([[2, 12], [6, 8], [10, 10], [14, 8], [18, 8], [22, 12]]); _l([[6, 8], [6, 14], [10, 18], [12, 18], [18, 12], [18, 8]]); _l([[10, 10], [14, 14]])
		"defense":
			_l([[12, 3], [20, 6], [20, 12], [17, 18], [12, 21], [7, 18], [4, 12], [4, 6], [12, 3]])
		"infra":
			_l([[2, 18], [22, 18]]); _l([[4, 18], [4, 10]]); _l([[20, 18], [20, 10]]); _l([[2, 10], [22, 10]])
			var s3 := minf(size.x, size.y) / 24.0
			draw_arc(_p(12, 18), 6 * s3, PI, TAU, 16, color, _w(), true)
		"tech":
			_r(6, 6, 12, 12); _r(9.5, 9.5, 5, 5)
			for k in [9, 12, 15]:
				_l([[k, 3], [k, 6]]); _l([[k, 18], [k, 21]]); _l([[3, k], [6, k]]); _l([[18, k], [21, k]])
		"search":
			_c(10.5, 10.5, 6.5); _l([[15.5, 15.5], [21, 21]])
		"plus":
			_l([[12, 5], [12, 19]]); _l([[5, 12], [19, 12]])
		"minus":
			_l([[5, 12], [19, 12]])
		"center":
			_c(12, 12, 6); _c(12, 12, 1.8, true); _l([[12, 2], [12, 5]]); _l([[12, 19], [12, 22]]); _l([[2, 12], [5, 12]]); _l([[19, 12], [22, 12]])
		"layers":
			_l([[12, 4], [21, 9], [12, 14], [3, 9], [12, 4]]); _l([[3, 13.5], [12, 18.5], [21, 13.5]])
		"star":
			var pts: Array = []
			for i in 11:
				var a := -PI / 2 + PI * i / 5.0
				var r := 9.0 if i % 2 == 0 else 4.0
				pts.append([12 + cos(a) * r, 12.5 + sin(a) * r])
			_l(pts)
		"close":
			_l([[6, 6], [18, 18]]); _l([[18, 6], [6, 18]])
		"history":
			_c(12, 12, 8.5); _l([[12, 7], [12, 12], [15.5, 14]])
		"trophy":
			_l([[7, 4], [17, 4], [17, 9], [15, 13], [12, 14], [9, 13], [7, 9], [7, 4]]); _l([[12, 14], [12, 18]]); _l([[8, 20], [16, 20]])
			_l([[7, 6], [4, 6], [4, 8], [7, 10]]); _l([[17, 6], [20, 6], [20, 8], [17, 10]])
		"save":
			_l([[4, 4], [17, 4], [20, 7], [20, 20], [4, 20], [4, 4]]); _r(8, 4, 8, 5); _r(7, 13, 10, 7)
		"palette":
			_c(12, 12, 9); _c(8, 10, 1.4, true); _c(12, 7.5, 1.4, true); _c(16, 10, 1.4, true); _c(10, 15.5, 1.8, true)
		"chart":
			_l([[3, 3], [3, 21], [21, 21]]); _r(6, 13, 3, 8); _r(11, 9, 3, 12); _r(16, 5, 3, 16)
		"ranking":
			_r(3, 12, 5, 9); _r(9.5, 6, 5, 15); _r(16, 9, 5, 12)
		"help":
			_c(12, 12, 9); _l([[9.5, 9.5], [10, 8], [12, 7], [14, 8], [14.5, 9.5], [12, 12], [12, 14]]); _c(12, 17, 1.2, true)
		"store":
			_l([[3, 8], [21, 8], [19, 20], [5, 20], [3, 8]]); _l([[8, 8], [8, 6], [10, 4], [14, 4], [16, 6], [16, 8]])
		"exit":
			_l([[14, 4], [5, 4], [5, 20], [14, 20]]); _l([[10, 12], [21, 12]]); _l([[17, 8], [21, 12], [17, 16]])
		"alert":
			_l([[12, 3], [22, 20], [2, 20], [12, 3]]); _l([[12, 9], [12, 14]]); _c(12, 17, 1.1, true)
		"info":
			_c(12, 12, 9); _l([[12, 11], [12, 17]]); _c(12, 7.5, 1.1, true)
		"check":
			_l([[4, 12], [10, 18], [20, 6]])
		"up":
			draw_colored_polygon(PackedVector2Array([_p(12, 5), _p(20, 17), _p(4, 17)]), color)
		"down":
			draw_colored_polygon(PackedVector2Array([_p(4, 7), _p(20, 7), _p(12, 19)]), color)
		"flat":
			_l([[5, 12], [19, 12]])
