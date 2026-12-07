extends Node2D

const JUMP_DURATION: float = 0.78
const SLIDE_DURATION: float = 0.68

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var ui_root: Control
var buttons: Dictionary = {}
var retry_button: Button
var objects: Array[Dictionary] = []
var current_lane: int = 1
var visual_lane: float = 1.0
var jump_timer: float = 0.0
var slide_timer: float = 0.0
var spawn_timer: float = 0.8
var distance_m: float = 0.0
var coins: int = 0
var game_over: bool = false

func _ready() -> void:
	rng.randomize()
	_create_controls()
	get_viewport().size_changed.connect(_layout_controls)
	_layout_controls()
	queue_redraw()

func _process(delta: float) -> void:
	if game_over:
		queue_redraw()
		return

	distance_m += delta * (18.0 + minf(distance_m / 1000.0, 12.0))
	visual_lane = move_toward(visual_lane, float(current_lane), delta * 9.0)
	jump_timer = maxf(0.0, jump_timer - delta)
	slide_timer = maxf(0.0, slide_timer - delta)
	spawn_timer -= delta

	if spawn_timer <= 0.0:
		_spawn_pattern()
		spawn_timer = maxf(0.88, 1.28 - distance_m / 5000.0) + rng.randf_range(0.0, 0.22)

	var object_speed: float = 0.30 + minf(distance_m / 6000.0, 0.15)
	for index in range(objects.size() - 1, -1, -1):
		var item: Dictionary = objects[index]
		var depth: float = float(item["depth"]) + delta * object_speed
		item["depth"] = depth
		if not bool(item["resolved"]) and depth >= 0.90:
			item["resolved"] = true
			if int(item["lane"]) == current_lane:
				_resolve_item(String(item["kind"]))
		if depth > 1.12:
			objects.remove_at(index)
		else:
			objects[index] = item

	queue_redraw()

func _spawn_pattern() -> void:
	var lane: int = rng.randi_range(0, 2)
	var roll: float = rng.randf()
	if roll < 0.26:
		for step in range(4):
			_add_object(lane, "coin", -float(step) * 0.12)
	elif roll < 0.50:
		_add_object(lane, "barrier", 0.0)
	elif roll < 0.72:
		_add_object(lane, "overhead", 0.0)
	else:
		_add_object(lane, "train", 0.0)

func _add_object(object_lane: int, kind: String, depth: float) -> void:
	objects.append({
		"lane": object_lane,
		"kind": kind,
		"depth": depth,
		"resolved": false
	})

func _resolve_item(kind: String) -> void:
	match kind:
		"coin":
			coins += 1
		"barrier":
			if jump_timer <= 0.0:
				_end_run()
		"overhead":
			if slide_timer <= 0.0:
				_end_run()
		"train":
			_end_run()

func _move_left() -> void:
	if not game_over:
		current_lane = maxi(0, current_lane - 1)

func _move_right() -> void:
	if not game_over:
		current_lane = mini(2, current_lane + 1)

func _jump() -> void:
	if not game_over and slide_timer <= 0.0:
		jump_timer = JUMP_DURATION

func _slide() -> void:
	if not game_over and jump_timer <= 0.0:
		slide_timer = SLIDE_DURATION

func _end_run() -> void:
	game_over = true
	if retry_button != null:
		retry_button.visible = true
	_layout_controls()
	queue_redraw()

func _restart() -> void:
	current_lane = 1
	visual_lane = 1.0
	jump_timer = 0.0
	slide_timer = 0.0
	spawn_timer = 0.8
	distance_m = 0.0
	coins = 0
	game_over = false
	objects.clear()
	_layout_controls()
	queue_redraw()

func _create_controls() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 2
	add_child(layer)

	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui_root)

	_add_button("left", "KIRI")
	_add_button("right", "KANAN")
	_add_button("jump", "LOMPAT")
	_add_button("slide", "MERUNDUK")
	_add_button("retry", "MAIN LAGI")
	retry_button = buttons["retry"] as Button
	retry_button.visible = false

func _add_button(action: String, label: String) -> void:
	var button: Button = Button.new()
	button.text = label
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color(1.0, 0.97, 0.85))

	var normal_style: StyleBoxFlat = StyleBoxFlat.new()
	normal_style.bg_color = Color(0.06, 0.12, 0.18, 0.82)
	normal_style.corner_radius_top_left = 14
	normal_style.corner_radius_top_right = 14
	normal_style.corner_radius_bottom_left = 14
	normal_style.corner_radius_bottom_right = 14
	normal_style.border_width_left = 2
	normal_style.border_width_top = 2
	normal_style.border_width_right = 2
	normal_style.border_width_bottom = 2
	normal_style.border_color = Color(0.35, 0.78, 0.85, 0.95)
	button.add_theme_stylebox_override("normal", normal_style)

	var pressed_style: StyleBoxFlat = normal_style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.15, 0.38, 0.43, 0.95)
	button.add_theme_stylebox_override("pressed", pressed_style)
	ui_root.add_child(button)
	buttons[action] = button
	button.pressed.connect(_on_action_pressed.bind(action))

func _on_action_pressed(action: String) -> void:
	match action:
		"left":
			_move_left()
		"right":
			_move_right()
		"jump":
			_jump()
		"slide":
			_slide()
		"retry":
			_restart()

func _layout_controls() -> void:
	if ui_root == null:
		return
	var size: Vector2 = get_viewport_rect().size
	var left_button: Button = buttons.get("left") as Button
	var right_button: Button = buttons.get("right") as Button
	var jump_button: Button = buttons.get("jump") as Button
	var slide_button: Button = buttons.get("slide") as Button
	if left_button == null or right_button == null or jump_button == null or slide_button == null:
		return

	left_button.position = Vector2(24.0, size.y - 94.0)
	left_button.size = Vector2(92.0, 68.0)
	right_button.position = Vector2(126.0, size.y - 94.0)
	right_button.size = Vector2(92.0, 68.0)
	jump_button.position = Vector2(size.x - 206.0, size.y - 98.0)
	jump_button.size = Vector2(96.0, 72.0)
	slide_button.position = Vector2(size.x - 104.0, size.y - 98.0)
	slide_button.size = Vector2(96.0, 72.0)

	if retry_button != null:
		retry_button.position = Vector2(size.x * 0.5 - 110.0, size.y * 0.58)
		retry_button.size = Vector2(220.0, 72.0)
		retry_button.visible = game_over
func _draw() -> void:
	var size: Vector2 = get_viewport_rect().size
	_draw_scenery(size)
	_draw_objects(size)
	_draw_runner(size)
	_draw_hud(size)

func _draw_scenery(size: Vector2) -> void:
	var center_x: float = size.x * 0.5
	var horizon_y: float = size.y * 0.34
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.96, 0.57, 0.38))
	draw_rect(Rect2(0.0, horizon_y, size.x, size.y - horizon_y), Color(0.30, 0.36, 0.39))
	draw_circle(Vector2(size.x * 0.79, size.y * 0.19), size.y * 0.075, Color(1.0, 0.82, 0.51))

	for building in range(8):
		var width: float = size.x * 0.075
		var height: float = size.y * (0.18 + float((building * 7) % 5) * 0.045)
		var left_x: float = float(building) * width * 0.78
		var right_x: float = size.x - left_x - width
		var tint: Color = Color(0.24, 0.28, 0.35).lerp(Color(0.45, 0.31, 0.36), float(building % 3) * 0.22)
		draw_rect(Rect2(left_x, horizon_y - height, width, height), tint)
		draw_rect(Rect2(right_x, horizon_y - height * 0.9, width, height * 0.9), tint.darkened(0.12))

	var road_points: PackedVector2Array = PackedVector2Array([
		Vector2(center_x - size.x * 0.065, horizon_y),
		Vector2(center_x + size.x * 0.065, horizon_y),
		Vector2(center_x + size.x * 0.40, size.y),
		Vector2(center_x - size.x * 0.40, size.y)
	])
	draw_colored_polygon(road_points, Color(0.17, 0.22, 0.27))

	for side in [-1.0, 1.0]:
		var top: Vector2 = Vector2(center_x + side * size.x * 0.07, horizon_y)
		var bottom: Vector2 = Vector2(center_x + side * size.x * 0.39, size.y)
		draw_line(top, bottom, Color(0.97, 0.73, 0.40), 5.0, true)

	for lane_edge in [-1.0, 1.0]:
		var top_edge: Vector2 = Vector2(center_x + lane_edge * size.x * 0.022, horizon_y)
		var bottom_edge: Vector2 = Vector2(center_x + lane_edge * size.x * 0.16, size.y)
		draw_line(top_edge, bottom_edge, Color(0.62, 0.73, 0.76, 0.72), 3.0, true)

	for tie in range(1, 11):
		var progress: float = float(tie) / 11.0
		var y: float = horizon_y + pow(progress, 1.35) * (size.y - horizon_y)
		var half_width: float = lerpf(size.x * 0.065, size.x * 0.39, progress)
		draw_line(
			Vector2(center_x - half_width, y),
			Vector2(center_x + half_width, y),
			Color(0.46, 0.47, 0.45, 0.55),
			2.0 + progress * 2.0,
			true
		)

func _draw_objects(size: Vector2) -> void:
	var center_x: float = size.x * 0.5
	var horizon_y: float = size.y * 0.34
	for item in objects:
		var depth: float = clampf(float(item["depth"]), 0.0, 1.0)
		var lane: int = int(item["lane"])
		var kind: String = String(item["kind"])
		var x: float = center_x + float(lane - 1) * size.x * (0.025 + depth * 0.135)
		var y: float = horizon_y + pow(depth, 1.4) * size.y * 0.47
		var scale: float = 0.30 + depth * 0.82

		if kind == "coin":
			var radius: float = size.y * 0.027 * scale
			draw_circle(Vector2(x, y), radius, Color(1.0, 0.78, 0.18))
			draw_circle(Vector2(x, y), radius * 0.62, Color(1.0, 0.92, 0.52))
			draw_arc(Vector2(x, y), radius * 0.78, 0.0, TAU, 20, Color(0.93, 0.51, 0.10), 2.0)
		elif kind == "barrier":
			var obstacle_size: Vector2 = Vector2(size.x * 0.095, size.y * 0.075) * scale
			var rect: Rect2 = Rect2(Vector2(x - obstacle_size.x * 0.5, y - obstacle_size.y), obstacle_size)
			draw_rect(rect, Color(0.75, 0.28, 0.18))
			draw_rect(Rect2(rect.position + Vector2(0.0, obstacle_size.y * 0.34), Vector2(obstacle_size.x, obstacle_size.y * 0.22)), Color(1.0, 0.82, 0.43))
		elif kind == "overhead":
			var bar_width: float = size.x * 0.11 * scale
			draw_line(Vector2(x - bar_width, y - size.y * 0.12 * scale), Vector2(x + bar_width, y - size.y * 0.12 * scale), Color(0.20, 0.82, 0.87), 9.0 * scale, true)
			draw_line(Vector2(x - bar_width, y - size.y * 0.12 * scale), Vector2(x - bar_width, y), Color(0.16, 0.52, 0.62), 5.0 * scale, true)
			draw_line(Vector2(x + bar_width, y - size.y * 0.12 * scale), Vector2(x + bar_width, y), Color(0.16, 0.52, 0.62), 5.0 * scale, true)
		else:
			var train_size: Vector2 = Vector2(size.x * 0.12, size.y * 0.16) * scale
			var train_rect: Rect2 = Rect2(Vector2(x - train_size.x * 0.5, y - train_size.y), train_size)
			draw_rect(train_rect, Color(0.28, 0.57, 0.69))
			draw_rect(Rect2(train_rect.position + Vector2(train_size.x * 0.13, train_size.y * 0.16), train_size * Vector2(0.74, 0.28)), Color(0.76, 0.88, 0.84))
			draw_rect(Rect2(train_rect.position + Vector2(train_size.x * 0.12, train_size.y * 0.70), train_size * Vector2(0.76, 0.12)), Color(0.95, 0.69, 0.29))

func _draw_runner(size: Vector2) -> void:
	var x: float = size.x * 0.5 + (visual_lane - 1.0) * size.x * 0.16
	var ground_y: float = size.y * 0.80
	var lift: float = 0.0
	if jump_timer > 0.0:
		var jump_progress: float = 1.0 - jump_timer / JUMP_DURATION
		lift = sin(jump_progress * PI) * size.y * 0.18

	_draw_ellipse(Vector2(x, ground_y + 12.0), Vector2(size.x * 0.045, size.y * 0.018), Color(0.04, 0.06, 0.08, 0.38))
	var body_y: float = ground_y - lift
	if slide_timer > 0.0:
		draw_rect(Rect2(x - 32.0, body_y - 28.0, 64.0, 25.0), Color(0.12, 0.70, 0.73))
		draw_circle(Vector2(x + 33.0, body_y - 21.0), 15.0, Color(0.94, 0.69, 0.48))
		draw_line(Vector2(x - 22.0, body_y - 5.0), Vector2(x - 45.0, body_y + 8.0), Color(0.13, 0.20, 0.34), 10.0, true)
	else:
		draw_line(Vector2(x - 12.0, body_y - 22.0), Vector2(x - 22.0, body_y + 12.0), Color(0.13, 0.20, 0.34), 11.0, true)
		draw_line(Vector2(x + 12.0, body_y - 22.0), Vector2(x + 20.0, body_y + 12.0), Color(0.13, 0.20, 0.34), 11.0, true)
		draw_rect(Rect2(x - 22.0, body_y - 75.0, 44.0, 57.0), Color(0.12, 0.70, 0.73))
		draw_line(Vector2(x - 18.0, body_y - 63.0), Vector2(x - 36.0, body_y - 37.0), Color(0.94, 0.69, 0.48), 9.0, true)
		draw_line(Vector2(x + 18.0, body_y - 63.0), Vector2(x + 34.0, body_y - 38.0), Color(0.94, 0.69, 0.48), 9.0, true)
		draw_circle(Vector2(x, body_y - 91.0), 20.0, Color(0.94, 0.69, 0.48))
		draw_rect(Rect2(x - 21.0, body_y - 109.0, 42.0, 9.0), Color(0.96, 0.48, 0.20))
		draw_circle(Vector2(x, body_y - 115.0), 9.0, Color(0.96, 0.48, 0.20))

func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for step in range(20):
		var angle: float = TAU * float(step) / 20.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)

func _draw_hud(size: Vector2) -> void:
	draw_rect(Rect2(20.0, 18.0, 275.0, 82.0), Color(0.05, 0.10, 0.15, 0.72))
	draw_string(ThemeDB.fallback_font, Vector2(34.0, 49.0), "LARI REL SENJA", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1.0, 0.88, 0.62))
	draw_string(ThemeDB.fallback_font, Vector2(34.0, 82.0), "Jarak %dm   Koin %d" % [int(distance_m), coins], HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color.WHITE)

	if game_over:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.04, 0.08, 0.70))
		draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.5 - 250.0, size.y * 0.40), "LARI BERAKHIR", HORIZONTAL_ALIGNMENT_CENTER, 500.0, 42, Color(1.0, 0.84, 0.50))
		draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.5 - 250.0, size.y * 0.48), "Jarak %dm   •   Koin %d" % [int(distance_m), coins], HORIZONTAL_ALIGNMENT_CENTER, 500.0, 25, Color.WHITE)
func draw_ellipse(center: Vector2, radii: Vector2, tint: Color) -> void:
	_draw_ellipse(center, radii, tint)

func _draw_ellipse(center: Vector2, radii: Vector2, tint: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for index in range(24):
		var angle: float = TAU * float(index) / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, tint)
