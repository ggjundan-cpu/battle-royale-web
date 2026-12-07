extends Control

signal move_changed(value: Vector2)
signal run_changed(active: bool)
signal attack_requested
signal dodge_requested
signal potion_requested
signal weapon_swap_requested
signal restart_requested

var joystick_id: int = -1
var joystick_value := Vector2.ZERO
var attack_button: Button
var dodge_button: Button
var potion_button: Button
var weapon_button: Button
var run_button: Button
var restart_button: Button
var title_label: Label
var quest_label: Label
var message_label: Label
var weapon_label: Label
var potion_label: Label
var hp_bar: ProgressBar
var stamina_bar: ProgressBar
var beast_bar: ProgressBar

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(true)
	title_label = _label(23, Color(0.95, 0.82, 0.52))
	title_label.text = "ARUNIKA  /  PERBATASAN HARLOW"
	quest_label = _label(16, Color(0.91, 0.91, 0.83))
	quest_label.text = "MISI 01  •  TAHAN ASHMAW DI JALAN KERAJAAN"
	message_label = _label(16, Color(0.97, 0.87, 0.64))
	message_label.text = "Ashmaw mendekat. Amati aba-aba merah sebelum menghindar."
	weapon_label = _label(14, Color(0.91, 0.83, 0.64))
	potion_label = _label(14, Color(0.91, 0.83, 0.64))
	hp_bar = _bar(Color(0.76, 0.20, 0.16))
	stamina_bar = _bar(Color(0.34, 0.72, 0.43))
	beast_bar = _bar(Color(0.90, 0.31, 0.16))
	attack_button = _button("TEBAS")
	dodge_button = _button("GULING")
	potion_button = _button("RAMUAN")
	weapon_button = _button("SENJATA")
	run_button = _button("TAHAN LARI")
	restart_button = _button("COBA LAGI")
	restart_button.visible = false
	attack_button.button_down.connect(func() -> void: attack_requested.emit())
	dodge_button.pressed.connect(func() -> void: dodge_requested.emit())
	potion_button.pressed.connect(func() -> void: potion_requested.emit())
	weapon_button.pressed.connect(func() -> void: weapon_swap_requested.emit())
	run_button.button_down.connect(func() -> void: run_changed.emit(true))
	run_button.button_up.connect(func() -> void: run_changed.emit(false))
	restart_button.pressed.connect(func() -> void: restart_requested.emit())
	resized.connect(_layout)
	_layout()

func _label(size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label

func _bar(color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _style(Color(0.03, 0.05, 0.04, 0.86)))
	bar.add_theme_stylebox_override("fill", _style(color))
	add_child(bar)
	return bar

func _style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(7)
	return style

func _button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 15)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.09, 0.08, 0.91)
	style.border_color = Color(0.80, 0.68, 0.42)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	button.add_theme_stylebox_override("normal", style)
	add_child(button)
	return button

func _layout() -> void:
	if attack_button == null:
		return
	var view := get_viewport_rect().size
	title_label.position = Vector2(24, 15)
	quest_label.position = Vector2(26, 48)
	message_label.position = Vector2(view.x * 0.31, 20)
	message_label.size = Vector2(view.x * 0.42, 32)
	hp_bar.position = Vector2(26, 78)
	hp_bar.size = Vector2(218, 16)
	stamina_bar.position = Vector2(26, 100)
	stamina_bar.size = Vector2(218, 13)
	beast_bar.position = Vector2(view.x - 305, 25)
	beast_bar.size = Vector2(270, 15)
	weapon_label.position = Vector2(27, 121)
	potion_label.position = Vector2(150, 121)
	attack_button.position = Vector2(view.x - 148, view.y - 158)
	attack_button.size = Vector2(124, 124)
	dodge_button.position = Vector2(view.x - 280, view.y - 154)
	dodge_button.size = Vector2(112, 78)
	potion_button.position = Vector2(view.x - 410, view.y - 154)
	potion_button.size = Vector2(112, 78)
	weapon_button.position = Vector2(view.x - 280, view.y - 68)
	weapon_button.size = Vector2(112, 62)
	run_button.position = Vector2(view.x - 410, view.y - 68)
	run_button.size = Vector2(112, 62)
	restart_button.position = Vector2(view.x * 0.5 - 110, view.y * 0.5 + 38)
	restart_button.size = Vector2(220, 64)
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
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and joystick_id == 0:
		_update_stick((event as InputEventMouseMotion).position)

func _start_stick(id: int, point: Vector2) -> void:
	if _over_button(point):
		return
	var view := get_viewport_rect().size
	if point.x < view.x * 0.40 and point.y > view.y * 0.32 and joystick_id == -1:
		joystick_id = id
		_update_stick(point)

func _update_stick(point: Vector2) -> void:
	var origin := _stick_origin()
	joystick_value = ((point - origin) / 72.0).limit_length(1.0)
	move_changed.emit(joystick_value)
	queue_redraw()

func _end_stick(id: int) -> void:
	if id == joystick_id:
		joystick_id = -1
		joystick_value = Vector2.ZERO
		move_changed.emit(Vector2.ZERO)
		queue_redraw()

func _over_button(point: Vector2) -> bool:
	for button in [attack_button, dodge_button, potion_button, weapon_button, run_button, restart_button]:
		if button.visible and button.get_global_rect().has_point(point):
			return true
	return false

func _stick_origin() -> Vector2:
	return Vector2(138.0, get_viewport_rect().size.y - 132.0)

func set_health(value: float, maximum: float) -> void:
	hp_bar.max_value = maximum
	hp_bar.value = value

func set_stamina(value: float, maximum: float) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = value

func set_beast_hp(value: float, maximum: float) -> void:
	beast_bar.max_value = maximum
	beast_bar.value = value

func set_potions(count: int) -> void:
	potion_label.text = "RAMUAN  %d" % count
	potion_button.text = "RAMUAN %d" % count

func set_weapon(name: String) -> void:
	weapon_label.text = "SENJATA  %s" % name
	weapon_button.text = name

func set_message(text: String, show_retry: bool = false) -> void:
	message_label.text = text
	restart_button.visible = show_retry
	queue_redraw()

func _draw() -> void:
	var origin := _stick_origin()
	draw_circle(origin, 71.0, Color(0.02, 0.04, 0.03, 0.48))
	draw_arc(origin, 71.0, 0.0, TAU, 48, Color(0.80, 0.71, 0.48, 0.72), 2.0)
	draw_circle(origin + joystick_value * 36.0, 27.0, Color(0.84, 0.77, 0.61, 0.76))
