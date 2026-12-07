class_name SliderTouchGuard
extends Control
## Transparent layer over a slider inside a scrolling page. A horizontal drag
## moves the slider. A vertical drag is left to the page, so a finger landing
## on a slider no longer blocks scrolling. A tap changes nothing (it may be
## meant to stop the page's scrolling).
## The slider itself ignores the pointer; the +/- buttons and typing the
## value still work as before.

const DECIDE_PX := 8.0

var slider: Slider
var _down := false
var _mode := ""   # "", "slide" or "scroll"
var _start := Vector2.ZERO


static func attach(s: Slider) -> SliderTouchGuard:
	var g := SliderTouchGuard.new()
	g.slider = s
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.mouse_filter = Control.MOUSE_FILTER_PASS
	g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.add_child(g)
	return g


func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.button_index == MOUSE_BUTTON_LEFT:
		if mb.pressed:
			_down = true
			_mode = ""
			_start = mb.position
		elif _down:
			# Not accepted: the scroll container must see the release too.
			_down = false
			_mode = ""
		return
	var mm := event as InputEventMouseMotion
	if mm == null or not _down:
		return
	if _mode == "":
		var d := mm.position - _start
		if absf(d.x) >= DECIDE_PX and absf(d.x) > absf(d.y):
			_mode = "slide"
		elif absf(d.y) >= DECIDE_PX:
			_mode = "scroll"
	if _mode == "slide":
		_set_from(mm.position.x)
		accept_event()


func _set_from(x: float) -> void:
	if slider == null or size.x <= 0.0:
		return
	var grabber := 12.0
	var t := clampf((x - grabber) / maxf(size.x - grabber * 2.0, 1.0), 0.0, 1.0)
	slider.value = slider.min_value + t * (slider.max_value - slider.min_value)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _mode != "slide":
		_down = false
		_mode = ""
