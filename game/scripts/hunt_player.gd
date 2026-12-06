extends CharacterBody2D

signal health_changed(value: float, maximum: float)
signal stamina_changed(value: float, maximum: float)

const MAP_SIZE := Vector2(2100.0, 1320.0)

@export var walk_speed: float = 205.0
@export var run_speed: float = 300.0
@export var max_health: float = 100.0
@export var max_stamina: float = 100.0

var health: float = 100.0
var stamina: float = 100.0
var move_input := Vector2.ZERO
var running := false
var exhausted := false
var walk_clock := 0.0

func _ready() -> void:
	name = "Pemburu"
	collision_layer = 2
	collision_mask = 0
	health = max_health
	stamina = max_stamina
	var collider := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 15.0
	collider.shape = shape
	add_child(collider)
	health_changed.emit(health, max_health)
	stamina_changed.emit(stamina, max_stamina)

func _physics_process(delta: float) -> void:
	walk_clock += delta * (10.0 if move_input.length_squared() > 0.02 else 2.0)
	if running and move_input.length_squared() > 0.02 and not exhausted:
		stamina = maxf(0.0, stamina - 25.0 * delta)
		if stamina <= 0.0:
			exhausted = true
			running = false
	else:
		stamina = minf(max_stamina, stamina + 18.0 * delta)
		if exhausted and stamina >= 30.0:
			exhausted = false
	var speed := run_speed if running and not exhausted else walk_speed
	velocity = move_input * speed
	move_and_slide()
	global_position.x = clampf(global_position.x, 36.0, MAP_SIZE.x - 36.0)
	global_position.y = clampf(global_position.y, 36.0, MAP_SIZE.y - 36.0)
	health_changed.emit(health, max_health)
	stamina_changed.emit(stamina, max_stamina)
	queue_redraw()

func set_move_input(value: Vector2) -> void:
	move_input = value.limit_length(1.0)

func set_running(active: bool) -> void:
	running = active and not exhausted

func _draw() -> void:
	var bob := sin(walk_clock) * 2.0 if move_input.length_squared() > 0.02 else 0.0
	draw_circle(Vector2(3, 10), 23.0, Color(0.04, 0.08, 0.06, 0.45))
	draw_ellipse(Vector2(-7, 13 + bob), Vector2(7, 10), Color(0.18, 0.14, 0.11))
	draw_ellipse(Vector2(7, 13 - bob), Vector2(7, 10), Color(0.18, 0.14, 0.11))
	draw_circle(Vector2.ZERO, 17.0, Color(0.15, 0.20, 0.20))
	draw_circle(Vector2(0, -2), 13.0, Color(0.31, 0.39, 0.35))
	draw_circle(Vector2(0, -13), 8.0, Color(0.74, 0.57, 0.40))
	draw_arc(Vector2(0, -14), 9.0, PI, TAU, 18, Color(0.18, 0.16, 0.13), 4.0)
	draw_line(Vector2(11, -1), Vector2(23, -15), Color(0.27, 0.18, 0.12), 5.0)
	draw_line(Vector2(22, -16), Vector2(32, -28), Color(0.76, 0.74, 0.64), 3.0)

func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for step in range(17):
		var angle := TAU * float(step) / 16.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)

func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	_draw_ellipse(center, radii, color)
