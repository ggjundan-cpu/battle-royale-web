class_name TouchJoystick
extends Control

var center := Vector2.ZERO
var radius := 110.0
var knob := Vector2.ZERO
var output := Vector2.ZERO
var active := false
var touch_index := -1

func _ready() -> void:
	custom_minimum_size = Vector2(radius * 2, radius * 2)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _gui_input(_e: InputEvent) -> void:
	pass

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not active and event.position.x < 400.0:
			active = true
			touch_index = event.index
			center = event.position
			knob = Vector2.ZERO
		elif not event.pressed and event.index == touch_index:
			active = false
			touch_index = -1
			knob = Vector2.ZERO
			output = Vector2.ZERO
			queue_redraw()
	elif event is InputEventScreenDrag and active and event.index == touch_index:
		var d: Vector2 = event.position - center
		knob = d.limit_length(radius * 0.6)
		output = d / (radius * 0.6)
		if output.length() > 1.0:
			output = output.normalized()
		queue_redraw()

func _draw() -> void:
	var c := center if active else Vector2(size.x * 0.5, size.y * 0.5)
	if not active:
		c = Vector2(radius + 20, radius + 20)
	draw_circle(c, radius, Color(1, 1, 1, 0.08))
	draw_arc(c, radius, 0, TAU, 40, Color(1, 1, 1, 0.25), 3.0)
	draw_circle(c + knob, 42.0, Color(1, 1, 1, 0.35))
