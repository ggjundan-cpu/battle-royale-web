extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player_controller.gd")
const TOUCH_SCRIPT = preload("res://scripts/touch_controls.gd")
const MONSTER_SCRIPT = preload("res://scripts/monster.gd")

var player
var monster

func _ready() -> void:
	_create_arena()
	player = PLAYER_SCRIPT.new()
	player.position = Vector2.ZERO
	add_child(player)

	monster = MONSTER_SCRIPT.new()
	add_child(monster)
	monster.target = player
	monster.damaged.connect(_show_damage)
	monster.defeated.connect(_on_monster_defeated)
	player.hitstop_requested.connect(_apply_hitstop)

	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 5
	add_child(ui_layer)
	var controls = TOUCH_SCRIPT.new()
	ui_layer.add_child(controls)
	controls.move_changed.connect(player.set_move_input)
	controls.aim_changed.connect(player.set_aim_direction)
	controls.fire_changed.connect(player.set_firing)
	controls.sprint_changed.connect(player.set_sprinting)
	controls.dodge_requested.connect(player.try_dodge)
	controls.item_requested.connect(player.use_item)
	controls.weapon_switch_requested.connect(player.cycle_weapon)
	player.weapon_changed.connect(controls.update_weapon)
	player.hud_changed.connect(controls.update_hud)
	player.attack_requested.connect(_show_attack)
	controls.update_hud(player.hp, player.stamina, player.exhausted)

func _draw() -> void:
	draw_rect(Rect2(Vector2(-1800.0, -1800.0), Vector2(3600.0, 3600.0)), Color(0.22, 0.39, 0.28))
	draw_rect(Rect2(-1800.0, -145.0, 3600.0, 290.0), Color(0.27, 0.29, 0.27))
	draw_rect(Rect2(-145.0, -1800.0, 290.0, 3600.0), Color(0.27, 0.29, 0.27))
	draw_rect(Rect2(-1800.0, -8.0, 3600.0, 16.0), Color(0.76, 0.70, 0.48))
	draw_rect(Rect2(-8.0, -1800.0, 16.0, 3600.0), Color(0.76, 0.70, 0.48))
	for index in range(36):
		var x := -1750.0 + float(index) * 100.0
		draw_rect(Rect2(x, -4.0, 46.0, 8.0), Color(0.83, 0.82, 0.68))
		var y := -1750.0 + float(index) * 100.0
		draw_rect(Rect2(-4.0, y, 8.0, 46.0), Color(0.83, 0.82, 0.68))
	for index in range(48):
		var x := -950.0 + float((index * 173) % 1900)
		var y := -950.0 + float((index * 281) % 1900)
		draw_circle(Vector2(x, y), 13.0, Color(0.16, 0.31, 0.22))
		draw_circle(Vector2(x - 3.0, y - 4.0), 7.0, Color(0.23, 0.42, 0.27))

func _create_arena() -> void:
	_add_obstacle(Vector2(-330.0, -320.0), Vector2(150.0, 120.0), Color(0.48, 0.43, 0.34))
	_add_obstacle(Vector2(15.0, -360.0), Vector2(170.0, 130.0), Color(0.48, 0.43, 0.34))
	_add_obstacle(Vector2(340.0, -310.0), Vector2(145.0, 115.0), Color(0.48, 0.43, 0.34))
	_add_obstacle(Vector2(-380.0, 310.0), Vector2(155.0, 125.0), Color(0.48, 0.43, 0.34))
	_add_obstacle(Vector2(340.0, 340.0), Vector2(170.0, 130.0), Color(0.48, 0.43, 0.34))
	_add_obstacle(Vector2(-700.0, 20.0), Vector2(80.0, 160.0), Color(0.38, 0.39, 0.34))
	_add_obstacle(Vector2(720.0, -40.0), Vector2(100.0, 150.0), Color(0.38, 0.39, 0.34))

func _add_obstacle(center: Vector2, size: Vector2, color: Color) -> void:
	var body := StaticBody2D.new()
	body.position = center
	add_child(body)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(-size.x * 0.5, -size.y * 0.5),
		Vector2(size.x * 0.5, -size.y * 0.5),
		Vector2(size.x * 0.5, size.y * 0.5),
		Vector2(-size.x * 0.5, size.y * 0.5)
	])
	visual.color = color
	body.add_child(visual)

func _show_attack(origin: Vector2, direction: Vector2, power: int, reach: float) -> void:
	var tracer := Line2D.new()
	tracer.width = 3.0 + float(power) / 20.0
	tracer.default_color = Color(1.0, 0.83, 0.38, 0.9)
	tracer.add_point(origin)
	tracer.add_point(origin + direction * reach)
	add_child(tracer)
	var tween := create_tween()
	tween.tween_property(tracer, "modulate:a", 0.0, 0.12)
	tween.tween_callback(tracer.queue_free)
func _show_damage(world_position: Vector2, amount: int) -> void:
	var damage_label := Label.new()
	damage_label.text = str(amount)
	damage_label.position = world_position + Vector2(-12.0, -48.0)
	damage_label.add_theme_font_size_override("font_size", 28)
	damage_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.43))
	add_child(damage_label)
	var tween := create_tween()
	tween.tween_property(damage_label, "position:y", damage_label.position.y - 42.0, 0.45)
	tween.parallel().tween_property(damage_label, "modulate:a", 0.0, 0.45)
	tween.tween_callback(damage_label.queue_free)

func _on_monster_defeated() -> void:
	var message := Label.new()
	message.text = "ASHMAW DITAKLUKKAN"
	message.position = Vector2(-130.0, -120.0)
	message.add_theme_font_size_override("font_size", 32)
	message.add_theme_color_override("font_color", Color(1.0, 0.84, 0.43))
	add_child(message)

func _apply_hitstop() -> void:
	Engine.time_scale = 0.08
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		var shake := Vector2(randf_range(-7.0, 7.0), randf_range(-5.0, 5.0))
		var tween := create_tween()
		tween.tween_property(camera, "offset", shake, 0.025)
		tween.tween_property(camera, "offset", Vector2.ZERO, 0.06)
	get_tree().create_timer(0.07, true, false, true).timeout.connect(func() -> void:
		Engine.time_scale = 1.0
	)

