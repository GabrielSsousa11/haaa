class_name MapView
extends Control
## Interactive world map.
## * Polygons are triangulated once and batched into one mesh per level of
##   detail (two draw calls for fills + borders, instead of thousands of nodes).
## * Recolouring a layer only rewrites the vertex colour array.
## * Picking uses a uniform grid index over polygon bounding boxes, then an
##   exact point-in-polygon test; the smallest containing country wins (enclaves).
## * Mouse, touch drag, pinch and trackpad gestures. Frame-rate independent.

signal country_clicked(id: String)

const MAP_PATH := "res://data/maps/world.json"
const CELL := 50.0
const LOD_SWITCH := 2.5        # zoom factor (relative to fit) where the detailed LOD starts
const MICRO_AREA := 6.0        # bbox area (map units^2) under which a marker is drawn

var layer: String = "political"
var selected: String = ""
var highlight_player: String = ""

var _label_order: Array = []
var _features: Array = []      # {id, kind, label: Vector2, rings_hi: Array[PackedVector2Array], bbox: Rect2, area}
var _meshes := {}              # "hi"/"lo" -> ArrayMesh fills
var _borders := {}             # "hi"/"lo" -> ArrayMesh lines
var _arrays := {}              # "hi"/"lo" -> {verts, idx, ranges: Array[Vector2i]}
var _grid := {}
var _world_rect := Rect2()
var _zoom := 1.0
var _fit := 1.0
## Pixels on the right covered by other UI; fitting and focusing centre on the visible part.
var inset_right := 0.0
var inset_left := 0.0
var _offset := Vector2.ZERO
var _touches := {}
var _drag_moved := 0.0
var _press_pos := Vector2.ZERO
var _loaded := false


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_load()
	resized.connect(_fit_view)
	call_deferred("_fit_view")


func _load() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MAP_PATH))
	if not parsed is Dictionary:
		push_error("map data missing")
		return
	var fails := 0
	for lod in ["hi", "lo"]:
		_arrays[lod] = {"verts": PackedVector2Array(), "idx": PackedInt32Array(), "ranges": [], "lines": PackedVector2Array()}
	var minp := Vector2(INF, INF)
	var maxp := Vector2(-INF, -INF)
	for f in parsed["features"]:
		var feat := {"id": str(f["id"]), "kind": str(f["kind"]), "label": Vector2(f["label"][0], f["label"][1]), "rings_hi": []}
		var bb := Rect2()
		var first := true
		for lod in ["hi", "lo"]:
			var arr: Dictionary = _arrays[lod]
			var start: int = arr["verts"].size()
			for flat in f[lod]:
				var ring := PackedVector2Array()
				for i in range(0, flat.size(), 2):
					ring.append(Vector2(flat[i], flat[i + 1]))
				var tri := Geometry2D.triangulate_polygon(ring)
				if tri.is_empty():
					# Self-touching source ring: let Clipper clean it, then retry.
					var cleaned := Geometry2D.offset_polygon(ring, 0.01)
					if not cleaned.is_empty():
						ring = cleaned[0]
						tri = Geometry2D.triangulate_polygon(ring)
				if tri.is_empty():
					fails += 1
					continue
				var base: int = arr["verts"].size()
				arr["verts"].append_array(ring)
				for t in tri:
					arr["idx"].append(base + t)
				for i in ring.size():
					arr["lines"].append(ring[i])
					arr["lines"].append(ring[(i + 1) % ring.size()])
				if lod == "hi":
					feat["rings_hi"].append(ring)
					var r := Rect2(ring[0], Vector2.ZERO)
					for p in ring:
						r = r.expand(p)
					bb = r if first else bb.merge(r)
					first = false
			arr["ranges"].append(Vector2i(start, arr["verts"].size() - start))
		feat["bbox"] = bb
		feat["area"] = bb.get_area()
		minp = minp.min(bb.position)
		maxp = maxp.max(bb.end)
		_features.append(feat)
	_world_rect = Rect2(minp, maxp - minp)
	_build_grid()
	for lod in ["hi", "lo"]:
		var lines := ArrayMesh.new()
		var la := []
		la.resize(Mesh.ARRAY_MAX)
		la[Mesh.ARRAY_VERTEX] = _arrays[lod]["lines"]
		lines.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, la)
		_borders[lod] = lines
	_loaded = true
	recolor()
	if fails > 0:
		print("map: %d rings could not be triangulated and were skipped" % fails)


func _build_grid() -> void:
	for i in _features.size():
		var bb: Rect2 = _features[i]["bbox"]
		for gx in range(floori(bb.position.x / CELL), floori(bb.end.x / CELL) + 1):
			for gy in range(floori(bb.position.y / CELL), floori(bb.end.y / CELL) + 1):
				var key := Vector2i(gx, gy)
				if not _grid.has(key):
					_grid[key] = []
				_grid[key].append(i)


## Rewrites vertex colours for the current layer.
func recolor() -> void:
	if not _loaded:
		return
	var w: WorldState = GameManager.world
	for lod in ["hi", "lo"]:
		var arr: Dictionary = _arrays[lod]
		var colors := PackedColorArray()
		colors.resize(arr["verts"].size())
		for i in _features.size():
			var f: Dictionary = _features[i]
			var col := MapLayers.NEUTRAL
			if f["kind"] == "disputed":
				col = MapLayers.DISPUTED
			elif f["kind"] == "country" and w != null:
				col = MapLayers.color(layer, w.country(f["id"]), w)
			elif f["kind"] == "country":
				col = Color("55607a")
			var rg: Vector2i = arr["ranges"][i]
			for v in range(rg.x, rg.x + rg.y):
				colors[v] = col
		var mesh := ArrayMesh.new()
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = arr["verts"]
		a[Mesh.ARRAY_COLOR] = colors
		a[Mesh.ARRAY_INDEX] = arr["idx"]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		_meshes[lod] = mesh
	queue_redraw()


func set_layer(id: String) -> void:
	layer = id
	recolor()


func _fit_view() -> void:
	if _world_rect.size.x <= 0.0 or size.x <= 0.0:
		return
	var vis := Vector2(maxf(size.x - inset_right - inset_left, size.x * 0.3), size.y)
	_fit = minf(vis.x / _world_rect.size.x, vis.y / _world_rect.size.y) * 0.95
	_zoom = _fit
	_offset = Vector2(inset_left, 0.0) + vis * 0.5 - _world_rect.get_center() * _zoom
	queue_redraw()


func to_map(screen: Vector2) -> Vector2:
	return (screen - _offset) / _zoom


func to_screen(map_pos: Vector2) -> Vector2:
	return map_pos * _zoom + _offset


func _zoom_at(screen_pos: Vector2, factor: float) -> void:
	var before := to_map(screen_pos)
	_zoom = clampf(_zoom * factor, _fit * 0.8, _fit * 60.0)
	_offset = screen_pos - before * _zoom
	_clamp_offset()
	queue_redraw()


func _clamp_offset() -> void:
	var w := _world_rect.size * _zoom
	var margin := size * 0.5
	var minx := size.x - w.x - _world_rect.position.x * _zoom - margin.x
	var maxx := -_world_rect.position.x * _zoom + margin.x
	var miny := size.y - w.y - _world_rect.position.y * _zoom - margin.y
	var maxy := -_world_rect.position.y * _zoom + margin.y
	_offset.x = clampf(_offset.x, minf(minx, maxx), maxf(minx, maxx))
	_offset.y = clampf(_offset.y, minf(miny, maxy), maxf(miny, maxy))


## Zoom buttons of the fullscreen map (pinch and wheel still work).
func zoom_by(factor: float) -> void:
	_zoom_at(size * 0.5, factor)


## Back to the whole world.
func reset_view() -> void:
	_fit_view()


## Centres the view on a country and zooms in.
func focus(id: String) -> void:
	for f in _features:
		if f["id"] == id:
			var bb: Rect2 = f["bbox"]
			var target := clampf(minf(size.x / maxf(bb.size.x, 1.0), size.y / maxf(bb.size.y, 1.0)) * 0.5, _fit * 1.5, _fit * 40.0)
			_zoom = target
			_offset = size * 0.5 - bb.get_center() * _zoom
			_clamp_offset()
			queue_redraw()
			return


func pick(screen_pos: Vector2) -> String:
	var p := to_map(screen_pos)
	var best := ""
	var best_area := INF
	var cell := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
	for i in _grid.get(cell, []):
		var f: Dictionary = _features[i]
		if f["kind"] != "country" or not (f["bbox"] as Rect2).grow(0.01).has_point(p):
			continue
		for ring in f["rings_hi"]:
			if Geometry2D.is_point_in_polygon(p, ring) and f["area"] < best_area:
				best = f["id"]
				best_area = f["area"]
	# Micro-states: markers are easier to hit than their polygons.
	for f in _features:
		if f["kind"] == "country" and f["area"] < MICRO_AREA:
			if to_screen(f["label"]).distance_to(screen_pos) < 14.0:
				return f["id"]
	return best


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_zoom_at(mb.position, 1.15)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_zoom_at(mb.position, 1.0 / 1.15)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_press_pos = mb.position
				_drag_moved = 0.0
			elif _drag_moved < 10.0:
				_tap(mb.position)
		accept_event()
	elif event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		var mm := event as InputEventMouseMotion
		_offset += mm.relative
		_drag_moved += mm.relative.length()
		_clamp_offset()
		queue_redraw()
		accept_event()
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_touches[st.index] = st.position
			_drag_moved = 0.0
		else:
			_touches.erase(st.index)
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if _touches.size() >= 2 and _touches.has(sd.index):
			var other_idx: int = _touches.keys().filter(func(k: int) -> bool: return k != sd.index)[0]
			var other: Vector2 = _touches[other_idx]
			var before: float = (_touches[sd.index] as Vector2).distance_to(other)
			var after: float = sd.position.distance_to(other)
			_touches[sd.index] = sd.position
			if before > 1.0:
				_zoom_at((sd.position + other) * 0.5, after / before)
			_drag_moved += 20.0
		accept_event()
	elif event is InputEventMagnifyGesture:
		var mg := event as InputEventMagnifyGesture
		_zoom_at(mg.position, mg.factor)
	elif event is InputEventPanGesture:
		_offset -= (event as InputEventPanGesture).delta * 20.0
		_clamp_offset()
		queue_redraw()


func _tap(pos: Vector2) -> void:
	var id := pick(pos)
	if id != "":
		selected = id
		queue_redraw()
		country_clicked.emit(id)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.OCEAN)
	if not _loaded:
		return
	var lod := "hi" if _zoom > _fit * LOD_SWITCH else "lo"
	draw_set_transform(_offset, 0.0, Vector2(_zoom, _zoom))
	draw_mesh(_meshes[lod], null)
	draw_mesh(_borders[lod], null, Transform2D(), Color(0.04, 0.06, 0.12, 0.85))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var font := get_theme_default_font()
	for f in _features:
		if f["kind"] != "country":
			continue
		var sp := to_screen(f["label"])
		if not Rect2(Vector2(-50, -50), size + Vector2(100, 100)).has_point(sp):
			continue
		if f["area"] < MICRO_AREA:
			draw_circle(sp, 4.0, Color(0.85, 0.75, 0.45, 0.9))
		if f["id"] == highlight_player:
			draw_circle(sp, 6.0, UiKit.ACCENT)
			draw_arc(sp, 10.0, 0.0, TAU, 24, UiKit.ACCENT, 2.0)
	# Selection outline.
	for f in _features:
		if f["id"] == selected:
			for ring in f["rings_hi"]:
				var pts := PackedVector2Array()
				for p in ring:
					pts.append(to_screen(p))
				pts.append(pts[0])
				draw_polyline(pts, UiKit.ACCENT, 2.0, true)
	# Labels for countries large enough on screen; larger countries first, overlaps skipped.
	if _label_order.is_empty():
		_label_order = _features.filter(func(x): return x["kind"] == "country")
		_label_order.sort_custom(func(a, b): return float(a.get("area", 0.0)) > float(b.get("area", 0.0)))
	var placed: Array[Rect2] = []
	for f in _label_order:
		var bb: Rect2 = f["bbox"]
		var w := bb.size.x * _zoom
		var name := Loc.country_name(f["id"])
		var fs := 14 if w < 160 else 18
		var tw := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if w > tw + 16:
			var sp := to_screen(f["label"])
			var rect := Rect2(sp - Vector2(tw * 0.5 + 3, fs), Vector2(tw + 6, fs + 8))
			var free := true
			for r in placed:
				if r.intersects(rect):
					free = false
					break
			if free and Rect2(Vector2.ZERO, size).has_point(sp):
				placed.append(rect)
				draw_string(font, sp - Vector2(tw * 0.5, -5) + Vector2(1, 1), name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.6))
				draw_string(font, sp - Vector2(tw * 0.5, -5), name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, 0.9))
