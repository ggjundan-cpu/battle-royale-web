extends Control

signal move_changed(value: Vector2)
signal look_changed(delta: Vector2)
signal run_changed(active: bool)
signal jump_requested

var joystick_id: int = -1
var look_id: int = -1
var joystick_value: Vector2 = Vector2.ZERO
var last_look_position: Vector2 = Vector2.ZERO
var run_button: Button
var jump_button: Button
var title_label: Label
var location_label: Label
var health_bar: ProgressBar
var stamina_bar: ProgressBar

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(true)
	title_label = _make_label(25, Color(0.95, 0.78, 0.43))
	title_label.text = "VICE DISTRICT"
	location_label = _make_label(17, Color(0.91, 0.94, 0.91))
	location_label.text = "PANTAI SELATAN  /  JELAJAHI KOTA"
	health_bar = _make_bar(Color(0.76, 0.22, 0.17))
	stamina_bar = _make_bar(Color(0.24, 0.65, 0.49))
	run_button = _make_button("TAHAN\nLARI")
	run_button.button_down.connect(func() -> void: run_changed.emit(true))
	run_button.button_up.connect(func() -> void: run_changed.emit(false))
	jump_button = _make_button("LONCAT")
	jump_button.pressed.connect(func() -> void: jump_requested.emit())
	resized.connect(_layout)
	_layout()

func _make_label(font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label

func _make_bar(color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _bar_style(Color(0.035, 0.055, 0.06, 0.86)))
	bar.add_theme_stylebox_override("fill", _bar_style(color))
	add_child(bar)
	return bar

func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(5)
	return style

func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 19)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.10, 0.12, 0.9)
	style.border_color = Color(0.80, 0.65, 0.36, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	button.add_theme_stylebox_override("normal", style)
	add_child(button)
	return button

func _layout() -> void:
	if run_button == null:
		return
	var view := get_viewport_rect().size
	title_label.position = Vector2(26.0, 18.0)
	location_label.position = Vector2(28.0, 53.0)
	health_bar.position = Vector2(28.0, 87.0)
	health_bar.size = Vector2(230.0, 17.0)
	stamina_bar.position = Vector2(28.0, 111.0)
	stamina_bar.size = Vector2(230.0, 15.0)
	run_button.position = Vector2(view.x - 330.0, view.y - 126.0)
	run_button.size = Vector2(138.0, 88.0)
	jump_button.position = Vector2(view.x - 176.0, view.y - 156.0)
	jump_button.size = Vector2(142.0, 104.0)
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
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mouse := event as InputEventMouseButton
		if mouse.pressed:
			_start_touch(0, mouse.position)
		else:
			_end_touch(0)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_move_touch(0, (event as InputEventMouseMotion).position)

func _start_touch(id: int, point: Vector2) -> void:
	if _button_at(point):
		return
	var view := get_viewport_rect().size
	if point.x < view.x * 0.43 and point.y > view.y * 0.32 and joystick_id == -1:
		joystick_id = id
		_update_joystick(point)
	elif point.x > view.x * 0.43 and point.y > view.y * 0.20 and look_id == -1:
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
		queue_redraw()
	if id == look_id:
		look_id = -1

func _update_joystick(point: Vector2) -> void:
	var origin := Vector2(137.0, get_viewport_rect().size.y - 132.0)
	joystick_value = ((point - origin) / 74.0).limit_length(1.0)
	move_changed.emit(joystick_value)
	queue_redraw()

func _button_at(point: Vector2) -> bool:
	return run_button.get_global_rect().has_point(point) or jump_button.get_global_rect().has_point(point)

func set_health(value: float, maximum: float) -> void:
	health_bar.max_value = maximum
	health_bar.value = value

func set_stamina(value: float, maximum: float) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = value

func _draw() -> void:
	var origin := Vector2(137.0, get_viewport_rect().size.y - 132.0)
	draw_circle(origin, 74.0, Color(0.025, 0.045, 0.05, 0.48))
	draw_arc(origin, 74.0, 0.0, TAU, 48, Color(0.80, 0.70, 0.46, 0.65), 2.0)
	draw_circle(origin + joystick_value * 37.0, 28.0, Color(0.78, 0.83, 0.77, 0.68))
