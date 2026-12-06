extends Control

signal move_changed(value: Vector2)
signal aim_changed(value: Vector2)
signal fire_changed(active: bool)
signal sprint_changed(active: bool)
signal reload_requested
signal medkit_requested

var joystick_id: int = -1
var look_id: int = -1
var joystick_value := Vector2.ZERO
var last_look_position := Vector2.ZERO
var fire_button: Button
var sprint_button: Button
var reload_button: Button
var medkit_button: Button
var title_label: Label
var status_label: Label
var message_label: Label
var ammo_label: Label
var hp_bar: ProgressBar
var stamina_bar: ProgressBar

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(true)
	fire_button = _make_button("TEMBAK")
	fire_button.button_down.connect(func() -> void: fire_changed.emit(true))
	fire_button.button_up.connect(func() -> void: fire_changed.emit(false))
	sprint_button = _make_button("LARI")
	sprint_button.button_down.connect(func() -> void: sprint_changed.emit(true))
	sprint_button.button_up.connect(func() -> void: sprint_changed.emit(false))
	reload_button = _make_button("ISI ULANG")
	reload_button.pressed.connect(func() -> void: reload_requested.emit())
	medkit_button = _make_button("MEDKIT")
	medkit_button.pressed.connect(func() -> void: medkit_requested.emit())
	title_label = _make_label(22, Color(0.94, 0.84, 0.56))
	title_label.text = "LAST DROP  /  ZONA 02"
	status_label = _make_label(17, Color(0.93, 0.94, 0.86))
	message_label = _make_label(16, Color(0.94, 0.82, 0.57))
	ammo_label = _make_label(20, Color(0.97, 0.96, 0.84))
	hp_bar = _make_bar(Color(0.76, 0.18, 0.14))
	stamina_bar = _make_bar(Color(0.26, 0.68, 0.45))
	resized.connect(_layout)
	_layout()

func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 17)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.09, 0.11, 0.88)
	style.border_color = Color(0.73, 0.65, 0.43, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(40 if caption == "TEMBAK" else 16)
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
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _bar_style(Color(0.03, 0.05, 0.05, 0.85)))
	bar.add_theme_stylebox_override("fill", _bar_style(color))
	add_child(bar)
	return bar

func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(5)
	return style

func _layout() -> void:
	if fire_button == null:
		return
	var view := get_viewport_rect().size
	title_label.position = Vector2(25, 18)
	status_label.position = Vector2(25, 48)
	hp_bar.position = Vector2(25, 78)
	hp_bar.size = Vector2(235, 17)
	stamina_bar.position = Vector2(25, 101)
	stamina_bar.size = Vector2(235, 14)
	message_label.position = Vector2(view.x * 0.34, 20)
	message_label.size = Vector2(view.x * 0.40, 32)
	ammo_label.position = Vector2(view.x - 330, 30)
	fire_button.position = Vector2(view.x - 170, view.y - 172)
	fire_button.size = Vector2(140, 140)
	sprint_button.position = Vector2(view.x - 335, view.y - 104)
	sprint_button.size = Vector2(145, 62)
	reload_button.position = Vector2(view.x - 335, view.y - 184)
	reload_button.size = Vector2(145, 62)
	medkit_button.position = Vector2(view.x - 180, view.y - 270)
	medkit_button.size = Vector2(150, 62)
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
	if point.x < view.x * 0.42 and point.y > view.y * 0.30 and joystick_id == -1:
		joystick_id = id
		_update_joystick(point)
	elif point.x > view.x * 0.42 and point.y > view.y * 0.25 and look_id == -1:
		look_id = id
		last_look_position = point

func _move_touch(id: int, point: Vector2) -> void:
	if id == joystick_id:
		_update_joystick(point)
	elif id == look_id:
		aim_changed.emit(point - last_look_position)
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
	var origin := Vector2(140, get_viewport_rect().size.y - 135)
	joystick_value = ((point - origin) / 75.0).limit_length(1.0)
	move_changed.emit(joystick_value)
	queue_redraw()

func _button_at(point: Vector2) -> bool:
	return fire_button.get_global_rect().has_point(point) \
		or sprint_button.get_global_rect().has_point(point) \
		or reload_button.get_global_rect().has_point(point) \
		or medkit_button.get_global_rect().has_point(point)

func set_health(value: float, maximum: float) -> void:
	hp_bar.max_value = maximum
	hp_bar.value = value

func set_stamina(value: float, maximum: float) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = value

func set_ammo(loaded: int, reserve: int) -> void:
	ammo_label.text = "AMMO  %02d / %03d" % [loaded, reserve]

func set_status(alive: int, zone_text: String) -> void:
	status_label.text = "TERSISA  %02d    •    %s" % [alive, zone_text]

func set_message(text: String) -> void:
	message_label.text = text

func _draw() -> void:
	var origin := Vector2(140, get_viewport_rect().size.y - 135)
	draw_circle(origin, 74, Color(0.02, 0.04, 0.04, 0.50))
	draw_arc(origin, 74, 0.0, TAU, 48, Color(0.77, 0.70, 0.52, 0.65), 2.0)
	draw_circle(origin + joystick_value * 37, 28, Color(0.80, 0.75, 0.61, 0.68))
