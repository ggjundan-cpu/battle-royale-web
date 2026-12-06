extends Control

signal move_changed(value: Vector2)
signal look_changed(delta: Vector2)
signal run_changed(active: bool)
signal attack_requested
signal dodge_requested
signal interact_requested

var joystick_id: int = -1
var look_id: int = -1
var joystick_value: Vector2 = Vector2.ZERO
var last_look_position: Vector2 = Vector2.ZERO
var attack_button: Button
var dodge_button: Button
var interact_button: Button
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
	attack_button = _make_button("SERANG")
	attack_button.pressed.connect(func() -> void: attack_requested.emit())
	dodge_button = _make_button("MENGELAK")
	dodge_button.pressed.connect(func() -> void: dodge_requested.emit())
	interact_button = _make_button("BICARA")
	interact_button.pressed.connect(func() -> void: interact_requested.emit())
	run_button = _make_button("LARI")
	run_button.button_down.connect(func() -> void: run_changed.emit(true))
	run_button.button_up.connect(func() -> void: run_changed.emit(false))
	title_label = _make_label(24, Color(0.98, 0.84, 0.52))
	title_label.text = "THE CROWN OF ELDORIA"
	quest_label = _make_label(18, Color(0.94, 0.93, 0.83))
	message_label = _make_label(16, Color(0.94, 0.82, 0.61))
	health_bar = _make_bar(Color(0.69, 0.16, 0.14))
	stamina_bar = _make_bar(Color(0.20, 0.55, 0.33))
	resized.connect(_layout_controls)
	_layout_controls()

func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 18)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.12, 0.15, 0.89)
	style.border_color = Color(0.78, 0.64, 0.35, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	button.add_theme_stylebox_override("normal", style)
	add_child(button)
	return button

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
	bar.value = 100.0
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _bar_style(Color(0.04, 0.05, 0.06, 0.86)))
	bar.add_theme_stylebox_override("fill", _bar_style(color))
	add_child(bar)
	return bar

func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(5)
	return style

func _layout_controls() -> void:
	if attack_button == null:
		return
	var view := get_viewport_rect().size
	title_label.position = Vector2(26.0, 18.0)
	quest_label.position = Vector2(28.0, 58.0)
	quest_label.size = Vector2(530.0, 50.0)
	health_bar.position = Vector2(28.0, 110.0)
	health_bar.size = Vector2(250.0, 18.0)
	stamina_bar.position = Vector2(28.0, 136.0)
	stamina_bar.size = Vector2(250.0, 18.0)
	message_label.position = Vector2(28.0, view.y - 62.0)
	message_label.size = Vector2(620.0, 40.0)
	attack_button.position = Vector2(view.x - 178.0, view.y - 184.0)
	attack_button.size = Vector2(150.0, 72.0)
	dodge_button.position = Vector2(view.x - 347.0, view.y - 115.0)
	dodge_button.size = Vector2(148.0, 66.0)
	interact_button.position = Vector2(view.x - 178.0, view.y - 279.0)
	interact_button.size = Vector2(150.0, 66.0)
	run_button.position = Vector2(view.x - 347.0, view.y - 191.0)
	run_button.size = Vector2(148.0, 66.0)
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
	if point.x < view.x * 0.42 and point.y > view.y * 0.35 and joystick_id == -1:
		joystick_id = id
		_update_joystick(point)
	elif point.x > view.x * 0.42 and point.y > view.y * 0.24 and look_id == -1:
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
	var origin := Vector2(140.0, get_viewport_rect().size.y - 132.0)
	joystick_value = ((point - origin) / 76.0).limit_length(1.0)
	move_changed.emit(joystick_value)
	queue_redraw()

func _button_at(point: Vector2) -> bool:
	return attack_button.get_global_rect().has_point(point) \
		or dodge_button.get_global_rect().has_point(point) \
		or interact_button.get_global_rect().has_point(point) \
		or run_button.get_global_rect().has_point(point)

func set_quest(text: String) -> void:
	quest_label.text = text

func set_message(text: String) -> void:
	message_label.text = text

func set_health(value: float, maximum: float) -> void:
	health_bar.max_value = maximum
	health_bar.value = value

func set_stamina(value: float, maximum: float) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = value

func _draw() -> void:
	var origin := Vector2(140.0, get_viewport_rect().size.y - 132.0)
	draw_circle(origin, 76.0, Color(0.025, 0.04, 0.045, 0.52))
	draw_arc(origin, 76.0, 0.0, TAU, 48, Color(0.77, 0.69, 0.49, 0.65), 2.0)
	draw_circle(origin + joystick_value * 39.0, 29.0, Color(0.78, 0.73, 0.58, 0.67))
