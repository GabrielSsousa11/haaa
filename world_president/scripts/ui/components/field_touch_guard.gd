class_name FieldTouchGuard
extends Control
## Transparent layer over a text field inside a scrolling page, while the
## field is not being edited. A drag scrolls the page; a tap focuses the
## field (which opens the keyboard). Once focused, the field gets the pointer
## directly again (caret, selection). While not being edited the field is
## not focusable, so it is skipped by keyboard focus navigation.

const TAP_PX := 10.0

var field: Control  # LineEdit or TextEdit
var _down := false
var _start := Vector2.ZERO
var _moved := false


static func attach(f: Control) -> void:
	if f.has_meta("touch_guard"):
		return
	var g := FieldTouchGuard.new()
	g.field = f
	f.set_meta("touch_guard", true)
	g.mouse_filter = Control.MOUSE_FILTER_PASS
	g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.mouse_default_cursor_shape = Control.CURSOR_IBEAM
	f.add_child(g)
	f.focus_entered.connect(g._sync)
	f.focus_exited.connect(g._sync)
	g._sync.call_deferred()


func _sync() -> void:
	if field == null or not is_instance_valid(field):
		return
	var editing := field.has_focus() or not bool(field.get("editable"))
	visible = not editing
	field.mouse_filter = Control.MOUSE_FILTER_STOP if editing else Control.MOUSE_FILTER_IGNORE
	# Godot focuses the nearest focusable ancestor of a pressed control, which
	# would focus the field as soon as a scroll starts on it. Only a real tap
	# (below) makes it focusable.
	field.focus_mode = Control.FOCUS_ALL if editing else Control.FOCUS_NONE


func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.button_index == MOUSE_BUTTON_LEFT:
		if mb.pressed:
			_down = true
			_moved = false
			_start = mb.position
		elif _down:
			_down = false
			if not _moved and Rect2(Vector2.ZERO, size).has_point(mb.position):
				field.focus_mode = Control.FOCUS_ALL
				focus(field)
				if field is LineEdit:
					(field as LineEdit).caret_column = (field as LineEdit).text.length()
		return
	var mm := event as InputEventMouseMotion
	if mm != null and _down and mm.position.distance_to(_start) > TAP_PX:
		_moved = true


## Focuses a text field from code (works whether or not it has a guard).
static func focus(f: Control) -> void:
	f.focus_mode = Control.FOCUS_ALL
	f.grab_focus()
