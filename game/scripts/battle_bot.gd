extends CharacterBody2D

signal shot_requested(origin: Vector2)
signal died

@export var max_health: float = 100.0

var health: float = 100.0
var target: Node2D
var attack_timer: float = 0.8
var strafe_sign: float = 1.0
var is_dead: bool = false
var body_color := Color(0.58, 0.28, 0.19)
var aim_direction := Vector2.LEFT

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	var collider := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 15.0
	collider.shape = shape
	add_child(collider)
	health = max_health

func set_target(value: Node2D, variant: int) -> void:
	target = value
	strafe_sign = 1.0 if variant % 2 == 0 else -1.0
	if variant % 3 == 1:
		body_color = Color(0.50, 0.48, 0.25)
	elif variant % 3 == 2:
		body_color = Color(0.25, 0.39, 0.48)

func _physics_process(delta: float) -> void:
	if is_dead or not is_instance_valid(target) or target.get("is_dead"):
		velocity = Vector2.ZERO
		return
	attack_timer -= delta
	var to_target: Vector2 = target.global_position - global_position
	var distance := to_target.length()
	if distance > 0.01:
		aim_direction = to_target / distance
	if distance > 300.0:
		velocity = aim_direction * 142.0
	elif distance < 185.0:
		velocity = -aim_direction * 95.0
	else:
		velocity = aim_direction.orthogonal() * 72.0 * strafe_sign
	move_and_slide()
	if distance < 470.0 and attack_timer <= 0.0:
		attack_timer = 1.05
		shot_requested.emit(global_position)
	queue_redraw()

func take_damage(amount: float) -> void:
	if is_dead:
		return
	health = maxf(0.0, health - amount)
	if health <= 0.0:
		is_dead = true
		died.emit()
		queue_free()
	else:
		queue_redraw()

func _draw() -> void:
	draw_circle(Vector2(2, 5), 19.0, Color(0.03, 0.05, 0.04, 0.55))
	draw_circle(Vector2.ZERO, 16.0, Color(0.10, 0.12, 0.12))
	draw_circle(Vector2.ZERO, 12.0, body_color)
	draw_circle(Vector2(-3, -4), 5.0, Color(0.78, 0.66, 0.48))
	draw_line(aim_direction * 5.0, aim_direction * 28.0, Color(0.10, 0.11, 0.11), 8.0)
	draw_line(aim_direction * 8.0, aim_direction * 30.0, Color(0.66, 0.69, 0.65), 4.0)
	draw_rect(Rect2(-18, -27, 36, 4), Color(0.12, 0.10, 0.09))
	draw_rect(Rect2(-18, -27, 36.0 * health / max_health, 4), Color(0.79, 0.20, 0.15))
