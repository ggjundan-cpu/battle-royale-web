extends Control

signal move_changed(value: Vector2)
signal run_changed(active: bool)

var joystick_id: int = -1
var joystick_value := Vector2.ZERO
var run_button: Button
var title_label: Label
var quest_label: Label
var message_label: Label
var health_bar: ProgressBar
var stamina_bar: ProgressBar

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(true)
	title_label = _make_label(24, Color(0.92, 0.79, 0.51))
	title_label.text = "EMBERFANG  /  HUTAN HARLOW"
	quest_label = _make_label(17, Color(0.91, 0.91, 0.82))
	quest_label.text = "JEJAK ASHMAW  •  Telusuri hutan dan bersiap berburu"
	health_bar = _make_bar(Color(0.70, 0.20, 0.15))
	stamina_bar = _make_bar(Color(0.36, 0.66, 0.39))
	message_label = _make_label(16, Color(0.92, 0.85, 0.67))
	message_label.text = "Jelajahi jalur setapak. Monster bersembunyi di balik pepohonan."
	run_button = Button.new()
	run_button.text = "TAHAN\nLARI"
	run_button.focus_mode = Control.FOCUS_NONE
	run_button.add_theme_font_size_override("font_size", 17)
	_style_button(run_button, false)
	run_button.button_down.connect(func() -> void: run_changed.emit(true))
	run_button.button_up.connect(func() -> void: run_changed.emit(false))
	add_child(run_button)
	resized.connect(_layout)
	_layout()

func _make_label(size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label

func _make_bar(color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _bar_style(Color(0.04, 0.06, 0.05, 0.82)))
	bar.add_theme_stylebox_override("fill", _bar_style(color))
	add_child(bar)
	return bar

func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(6)
	return style

func _style_button(button: Button, _large: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.10, 0.09, 0.88)
	style.border_color = Color(0.75, 0.64, 0.40, 0.94)
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	button.add_theme_stylebox_override("normal", style)

func _layout() -> void:
	if run_button == null:
		return
	var view := get_viewport_rect().size
	title_label.position = Vector2(26, 18)
	quest_label.position = Vector2(28, 53)
	quest_label.size = Vector2(minf(view.x * 0.58, 700.0), 30)
	health_bar.position = Vector2(28, 91)
	health_bar.size = Vector2(235, 17)
	stamina_bar.position = Vector2(28, 115)
	stamina_bar.size = Vector2(235, 15)
	message_label.position = Vector2(28, view.y - 47)
	message_label.size = Vector2(minf(view.x * 0.58, 700.0), 28)
	run_button.position = Vector2(view.x - 181, view.y - 133)
	run_button.size = Vector2(145, 92)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_start_stick(touch.index, touch.position)
		else:
			_end_stick(touch.index)
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == joystick_id:
			_update_stick(drag.position)
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mouse := event as InputEventMouseButton
		if mouse.pressed:
			_start_stick(0, mouse.position)
		else:
			_end_stick(0)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if joystick_id == 0:
			_update_stick((event as InputEventMouseMotion).position)

func _start_stick(id: int, point: Vector2) -> void:
	var origin := _stick_origin()
	if run_button.get_global_rect().has_point(point):
		return
	if point.x < get_viewport_rect().size.x * 0.43 and point.y > get_viewport_rect().size.y * 0.32 and joystick_id == -1:
		joystick_id = id
		_update_stick(point)

func _update_stick(point: Vector2) -> void:
	joystick_value = ((point - _stick_origin()) / 72.0).limit_length(1.0)
	move_changed.emit(joystick_value)
	queue_redraw()

func _end_stick(id: int) -> void:
	if id == joystick_id:
		joystick_id = -1
		joystick_value = Vector2.ZERO
		move_changed.emit(Vector2.ZERO)
		queue_redraw()

func _stick_origin() -> Vector2:
	return Vector2(137.0, get_viewport_rect().size.y - 132.0)

func set_health(value: float, maximum: float) -> void:
	health_bar.max_value = maximum
	health_bar.value = value

func set_stamina(value: float, maximum: float) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = value

func _draw() -> void:
	var origin := _stick_origin()
	draw_circle(origin, 72.0, Color(0.02, 0.04, 0.03, 0.48))
	draw_arc(origin, 72.0, 0.0, TAU, 48, Color(0.75, 0.67, 0.46, 0.66), 2.0)
	draw_circle(origin + joystick_value * 36.0, 27.0, Color(0.79, 0.73, 0.59, 0.72))
