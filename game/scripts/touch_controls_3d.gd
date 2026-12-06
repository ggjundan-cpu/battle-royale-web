extends Control

signal move_changed(value: Vector2)
signal look_changed(delta: Vector2)
signal run_changed(active: bool)
signal interact_requested()

var joystick_id: int = -1
var look_id: int = -1
var joystick_value: Vector2 = Vector2.ZERO
var last_look_position: Vector2 = Vector2.ZERO
var action_button: Button
var run_button: Button
var hud_label: Label
var in_vehicle: bool = false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(true)

	action_button = _make_button("MASUK MOBIL")
	action_button.button_down.connect(_on_action_pressed)
	run_button = _make_button("LARI")
	run_button.button_down.connect(func() -> void: run_changed.emit(true))
	run_button.button_up.connect(func() -> void: run_changed.emit(false))

	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 22)
	hud_label.add_theme_color_override("font_color", Color(0.94, 0.96, 0.90))
	hud_label.text = "VICE DISTRICT  |  Pesisir Selatan"
	add_child(hud_label)
	resized.connect(_layout_controls)
	_layout_controls()

func _make_button(label_text: String) -> Button:
	var button := Button.new()
	button.text = label_text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 19)
	add_child(button)
	return button

func _layout_controls() -> void:
	if action_button == null or run_button == null:
		return
	var view := get_viewport_rect().size
	action_button.position = Vector2(view.x - 210.0, view.y - 190.0)
	action_button.size = Vector2(185.0, 82.0)
	run_button.position = Vector2(view.x - 395.0, view.y - 130.0)
	run_button.size = Vector2(145.0, 76.0)
	hud_label.position = Vector2(28.0, 22.0)
	hud_label.size = Vector2(680.0, 94.0)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_start_touch(touch.index, touch.position)
		else:
			_end_touch(touch.index)
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		_move_touch(drag.index, drag.position)
	elif event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT:
			if mouse.pressed:
				_start_touch(0, mouse.position)
			else:
				_end_touch(0)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_move_touch(0, (event as InputEventMouseMotion).position)

func _start_touch(id: int, point: Vector2) -> void:
	if _is_button_point(point):
		return
	var view := get_viewport_rect().size
	if point.x < view.x * 0.40 and point.y > view.y * 0.36 and joystick_id == -1:
		joystick_id = id
		_update_joystick(point)
	elif point.x > view.x * 0.42 and point.y > view.y * 0.25 and look_id == -1:
		look_id = id
		last_look_position = point

func _move_touch(id: int, point: Vector2) -> void:
	if id == joystick_id:
		_update_joystick(point)
	elif id == look_id:
		look_changed.emit(point - last_look_position)
		last_look_position = point

func _end_touch(id: int) -> void:
	if id == joystick_id:
		joystick_id = -1
		joystick_value = Vector2.ZERO
		move_changed.emit(Vector2.ZERO)
	if id == look_id:
		look_id = -1

func _update_joystick(point: Vector2) -> void:
	var origin := Vector2(142.0, get_viewport_rect().size.y - 137.0)
	joystick_value = ((point - origin) / 78.0).limit_length(1.0)
	move_changed.emit(joystick_value)
	queue_redraw()

func _is_button_point(point: Vector2) -> bool:
	return action_button.get_global_rect().has_point(point) or run_button.get_global_rect().has_point(point)

func _on_action_pressed() -> void:
	interact_requested.emit()

func set_mode(vehicle_mode: bool, status: String) -> void:
	in_vehicle = vehicle_mode
	action_button.text = "KELUAR MOBIL" if in_vehicle else "MASUK MOBIL"
	run_button.visible = not in_vehicle
	hud_label.text = "VICE DISTRICT  |  Pesisir Selatan\n%s" % status

func set_status(status: String) -> void:
	hud_label.text = "VICE DISTRICT  |  Pesisir Selatan\n%s" % status

func _draw() -> void:
	var origin := Vector2(142.0, get_viewport_rect().size.y - 137.0)
	draw_circle(origin, 78.0, Color(0.025, 0.055, 0.065, 0.42))
	draw_arc(origin, 78.0, 0.0, TAU, 48, Color(0.78, 0.88, 0.83, 0.52), 2.0)
	draw_circle(origin + joystick_value * 42.0, 31.0, Color(0.72, 0.87, 0.80, 0.58))
