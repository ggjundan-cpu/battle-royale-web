extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player_controller.gd")
const TOUCH_SCRIPT = preload("res://scripts/touch_controls.gd")

var player

func _ready() -> void:
	_create_arena()
	player = PLAYER_SCRIPT.new()
	player.position = Vector2.ZERO
	add_child(player)

	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 5
	add_child(ui_layer)
	var controls = TOUCH_SCRIPT.new()
	ui_layer.add_child(controls)
	controls.move_changed.connect(player.set_move_input)
	controls.aim_changed.connect(player.set_aim_direction)
	controls.fire_changed.connect(player.set_firing)
	controls.sprint_changed.connect(player.set_sprinting)
	player.attack_requested.connect(_show_attack)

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

func _show_shot(origin: Vector2, direction: Vector2) -> void:
	var tracer := Line2D.new()
	tracer.width = 3.0
	tracer.default_color = Color(1.0, 0.83, 0.38, 0.9)
	tracer.add_point(origin)
	tracer.add_point(origin + direction * 360.0)
	add_child(tracer)
	var tween := create_tween()
	tween.tween_property(tracer, "modulate:a", 0.0, 0.12)
	tween.tween_callback(tracer.queue_free)
