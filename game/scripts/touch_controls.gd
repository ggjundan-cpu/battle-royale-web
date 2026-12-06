extends Control

signal move_changed(value: Vector2)
signal aim_changed(value: Vector2)
signal fire_changed(active: bool)
signal sprint_changed(active: bool)
signal dodge_requested()
signal item_requested()
signal weapon_switch_requested()

var joystick_id: int = -1
var aim_id: int = -1
var joystick_value: Vector2 = Vector2.ZERO
var fire_button: Button
var sprint_button: Button
var dodge_button: Button
var item_button: Button
var weapon_button: Button
var hud_label: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(true)

	fire_button = Button.new()
	fire_button.text = "SERANG"
	fire_button.focus_mode = Control.FOCUS_NONE
	fire_button.add_theme_font_size_override("font_size", 24)
	add_child(fire_button)
	fire_button.button_down.connect(_on_fire_down)
	fire_button.button_up.connect(_on_fire_up)

	sprint_button = Button.new()
	sprint_button.text = "LARI"
	sprint_button.toggle_mode = true
	sprint_button.focus_mode = Control.FOCUS_NONE
	sprint_button.add_theme_font_size_override("font_size", 18)
	add_child(sprint_button)
	sprint_button.toggled.connect(_on_sprint_toggled)

	dodge_button = Button.new()
	dodge_button.text = "MENGELAK"
	dodge_button.focus_mode = Control.FOCUS_NONE
	dodge_button.add_theme_font_size_override("font_size", 18)
	add_child(dodge_button)
	dodge_button.pressed.connect(_on_dodge_pressed)

	item_button = Button.new()
	item_button.text = "MEDKIT"
	item_button.focus_mode = Control.FOCUS_NONE
	item_button.add_theme_font_size_override("font_size", 18)
	add_child(item_button)
	item_button.pressed.connect(_on_item_pressed)

	hud_label = Label.new()
	hud_label.text = "LAST ZONE / TRAINING\nHP 100    AMMO --"
	hud_label.add_theme_font_size_override("font_size", 22)
	hud_label.add_theme_color_override("font_color", Color(0.94, 0.97, 0.88))
	add_child(hud_label)

	resized.connect(_layout_controls)
	_layout_controls()
	queue_redraw()

func _layout_controls() -> void:
	var viewport_size := get_viewport_rect().size
	if fire_button == null:
		return
	fire_button.position = Vector2(viewport_size.x - 180.0, viewport_size.y - 225.0)
	fire_button.size = Vector2(150.0, 120.0)
	dodge_button.position = Vector2(viewport_size.x - 325.0, viewport_size.y - 165.0)
	dodge_button.size = Vector2(125.0, 76.0)
	item_button.position = Vector2(viewport_size.x - 180.0, viewport_size.y - 320.0)
	item_button.size = Vector2(125.0, 70.0)
	weapon_button.position = Vector2(viewport_size.x - 325.0, viewport_size.y - 320.0)
	weapon_button.size = Vector2(125.0, 70.0)
	sprint_button.position = Vector2(viewport_size.x - 325.0, viewport_size.y - 78.0)
	sprint_button.size = Vector2(125.0, 62.0)
	hud_label.position = Vector2(28.0, 24.0)
	hud_label.size = Vector2(475.0, 108.0)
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
		if mouse.button_index == MOUSE_BUTTON_LEFT and mouse.pressed:
			_start_touch(0, mouse.position)
		elif mouse.button_index == MOUSE_BUTTON_LEFT and not mouse.pressed:
			_end_touch(0)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_move_touch(0, (event as InputEventMouseMotion).position)

func _start_touch(id: int, point: Vector2) -> void:
	if _is_action_button_point(point):
		return
	var viewport_size := get_viewport_rect().size
	if point.x < viewport_size.x * 0.42 and point.y > viewport_size.y * 0.38 and joystick_id == -1:
		joystick_id = id
		_update_joystick(point)
	elif point.x > viewport_size.x * 0.45 and point.y < viewport_size.y - 250.0 and aim_id == -1:
		aim_id = id
		_emit_aim(point)
	queue_redraw()

func _move_touch(id: int, point: Vector2) -> void:
	if id == joystick_id:
		_update_joystick(point)
	elif id == aim_id:
		_emit_aim(point)
	queue_redraw()

func _end_touch(id: int) -> void:
	if id == joystick_id:
		joystick_id = -1
		joystick_value = Vector2.ZERO
		move_changed.emit(Vector2.ZERO)
	if id == aim_id:
		aim_id = -1
	queue_redraw()

func _update_joystick(point: Vector2) -> void:
	var origin := Vector2(145.0, get_viewport_rect().size.y - 135.0)
	joystick_value = ((point - origin) / 78.0).limit_length(1.0)
	move_changed.emit(joystick_value)

func _emit_aim(point: Vector2) -> void:
	var direction := point - get_viewport_rect().size * 0.5
	if direction.length_squared() > 25.0:
		aim_changed.emit(direction.normalized())

func _on_fire_down() -> void:
	fire_changed.emit(true)

func _on_fire_up() -> void:
	fire_changed.emit(false)

func _on_sprint_toggled(active: bool) -> void:
	sprint_changed.emit(active)

func _draw() -> void:
	var origin := Vector2(145.0, get_viewport_rect().size.y - 135.0)
	draw_circle(origin, 78.0, Color(0.03, 0.08, 0.08, 0.30))
	draw_arc(origin, 78.0, 0.0, TAU, 48, Color(0.84, 0.93, 0.87, 0.56), 2.0)
	draw_circle(origin + joystick_value * 42.0, 31.0, Color(0.76, 0.88, 0.80, 0.55))
func _is_action_button_point(point: Vector2) -> bool:
	return fire_button.get_global_rect().has_point(point) \
		or sprint_button.get_global_rect().has_point(point) \
		or dodge_button.get_global_rect().has_point(point) \
		or item_button.get_global_rect().has_point(point) \
		or weapon_button.get_global_rect().has_point(point)

func _on_dodge_pressed() -> void:
	dodge_requested.emit()

func _on_item_pressed() -> void:
	item_requested.emit()

func _on_weapon_pressed() -> void:
	weapon_switch_requested.emit()

func update_weapon(weapon_name: String) -> void:
	weapon_button.text = weapon_name

func update_hud(hp: int, stamina: float, is_exhausted: bool) -> void:
	var state_text := "TERENGAH" if is_exhausted else "SIAP"
	hud_label.text = "ASHMAW / TANAH PERBURUAN\nHP %d / 100    STAMINA %d / 100\n%s" % [hp, roundi(stamina), state_text]
