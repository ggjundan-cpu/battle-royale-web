extends CharacterBody2D

signal fired(origin: Vector2, direction: Vector2)

@export var walk_speed: float = 245.0
@export var sprint_speed: float = 350.0

var move_input: Vector2 = Vector2.ZERO
var aim_direction: Vector2 = Vector2.RIGHT
var sprinting: bool = false
var firing: bool = false
var fire_timer: float = 0.0

func _ready() -> void:
	name = "Player"
	z_index = 2

	var collider := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 15.0
	collider.shape = shape
	add_child(collider)

	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	camera.make_current()
	add_child(camera)

func _physics_process(delta: float) -> void:
	fire_timer = maxf(0.0, fire_timer - delta)
	var speed := sprint_speed if sprinting else walk_speed
	velocity = move_input * speed
	move_and_slide()

	if firing and fire_timer <= 0.0:
		fired.emit(global_position + aim_direction * 22.0, aim_direction)
		fire_timer = 0.16

	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 17.0, Color(0.08, 0.16, 0.17))
	draw_circle(Vector2.ZERO, 13.0, Color(0.22, 0.66, 0.58))
	draw_circle(Vector2(-3.0, -3.0), 5.0, Color(0.76, 0.83, 0.70))
	draw_line(Vector2.ZERO, aim_direction * 27.0, Color(0.16, 0.12, 0.09), 7.0)
	draw_line(Vector2.ZERO, aim_direction * 27.0, Color(0.84, 0.76, 0.55), 3.0)

func set_move_input(value: Vector2) -> void:
	move_input = value.limit_length(1.0)

func set_aim_direction(value: Vector2) -> void:
	if value.length_squared() > 0.01:
		aim_direction = value.normalized()

func set_firing(active: bool) -> void:
	firing = active

func set_sprinting(active: bool) -> void:
	sprinting = active
