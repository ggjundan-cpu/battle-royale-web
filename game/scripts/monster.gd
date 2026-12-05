extends CharacterBody2D

signal player_hit(amount: int)
signal damaged(world_position: Vector2, amount: int)
signal defeated()

enum State { PATROL, CHASE, TELEGRAPH, EXHAUSTED, FLEE }

@export var max_hp: int = 420
@export var move_speed: float = 78.0

var hp: int = 420
var monster_stamina: float = 100.0
var state: State = State.PATROL
var target: CharacterBody2D
var patrol_origin: Vector2 = Vector2(260.0, 40.0)
var patrol_direction: float = 1.0
var state_timer: float = 0.0
var attack_index: int = 0
var aim_direction: Vector2 = Vector2.LEFT
var attack_reach: float = 120.0
var attack_damage: int = 16
var defeated_once: bool = false

func _ready() -> void:
	name = "Ashmaw"
	hp = max_hp
	position = patrol_origin
	collision_layer = 4
	collision_mask = 1
	var body_shape := CollisionShape2D.new()
	var body_circle := CircleShape2D.new()
	body_circle.radius = 42.0
	body_shape.shape = body_circle
	add_child(body_shape)
	var hurtbox := Area2D.new()
	hurtbox.name = "Hurtbox"
	hurtbox.collision_layer = 4
	hurtbox.collision_mask = 0
	add_child(hurtbox)
	var hurt_shape := CollisionShape2D.new()
	var hurt_circle := CircleShape2D.new()
	hurt_circle.radius = 50.0
	hurt_shape.shape = hurt_circle
	hurtbox.add_child(hurt_shape)

func _physics_process(delta: float) -> void:
	if defeated_once:
		return
	state_timer = maxf(0.0, state_timer - delta)
	if target == null or not is_instance_valid(target):
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var to_target := target.global_position - global_position
	var distance := to_target.length()
	if distance > 0.1:
		aim_direction = to_target.normalized()

	match state:
		State.PATROL:
			_patrol(delta)
			if distance < 430.0:
				state = State.CHASE
		State.CHASE:
			velocity = aim_direction * move_speed
			if distance < 205.0 and state_timer <= 0.0:
				_begin_attack()
			elif distance > 620.0:
				state = State.PATROL
		State.TELEGRAPH:
			velocity = Vector2.ZERO
			if state_timer <= 0.0:
				_strike()
		State.EXHAUSTED:
			velocity = Vector2.ZERO
			monster_stamina = minf(100.0, monster_stamina + 18.0 * delta)
			if state_timer <= 0.0 and monster_stamina >= 55.0:
				state = State.CHASE
		State.FLEE:
			velocity = -aim_direction * move_speed * 1.2
			if distance > 900.0:
				state = State.PATROL
	move_and_slide()
	queue_redraw()

func _patrol(delta: float) -> void:
	if absf(global_position.x - patrol_origin.x) > 155.0:
		patrol_direction *= -1.0
	velocity = Vector2(patrol_direction * move_speed * 0.45, 0.0)
	monster_stamina = minf(100.0, monster_stamina + 12.0 * delta)

func _begin_attack() -> void:
	attack_index = (attack_index + 1) % 3
	attack_reach = [125.0, 185.0, 245.0][attack_index]
	attack_damage = [16, 22, 28][attack_index]
	state = State.TELEGRAPH
	state_timer = [0.72, 0.95, 1.12][attack_index]
	monster_stamina = maxf(0.0, monster_stamina - 29.0)
	queue_redraw()

func _strike() -> void:
	var distance := global_position.distance_to(target.global_position)
	if distance <= attack_reach and target.has_method("receive_hit"):
		target.receive_hit(attack_damage)
	if monster_stamina <= 5.0:
		state = State.EXHAUSTED
		state_timer = 2.8
	else:
		state = State.CHASE
		state_timer = 0.85
	queue_redraw()

func take_hit(amount: int) -> void:
	if defeated_once or amount <= 0:
		return
	hp = maxi(0, hp - amount)
	damaged.emit(global_position, amount)
	if hp <= 0:
		defeated_once = true
		velocity = Vector2.ZERO
		defeated.emit()
	elif hp <= int(float(max_hp) * 0.22):
		state = State.FLEE
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 51.0, Color(0.12, 0.09, 0.08))
	draw_circle(Vector2.ZERO, 43.0, Color(0.61, 0.24, 0.15))
	draw_circle(Vector2(-17.0, -8.0), 8.0, Color(0.96, 0.67, 0.18))
	draw_circle(Vector2(17.0, -8.0), 8.0, Color(0.96, 0.67, 0.18))
	draw_line(Vector2(-35.0, 29.0), Vector2(35.0, 29.0), Color(0.15, 0.07, 0.06), 5.0)
	draw_rect(Rect2(-52.0, -69.0, 104.0, 8.0), Color(0.12, 0.08, 0.08))
	draw_rect(Rect2(-50.0, -67.0, 100.0 * float(hp) / float(max_hp), 4.0), Color(0.82, 0.22, 0.16))
	draw_rect(Rect2(-50.0, -57.0, 100.0 * monster_stamina / 100.0, 4.0), Color(0.27, 0.74, 0.84))
	if state == State.TELEGRAPH:
		draw_arc(Vector2.ZERO, attack_reach, aim_direction.angle() - 0.48, aim_direction.angle() + 0.48, 24, Color(1.0, 0.28, 0.12, 0.82), 8.0)
		draw_circle(Vector2.ZERO, 57.0, Color(1.0, 0.25, 0.08, 0.20))
	if state == State.EXHAUSTED:
		draw_arc(Vector2.ZERO, 62.0, 0.0, TAU, 28, Color(0.48, 0.80, 0.95, 0.85), 4.0)
	if state == State.FLEE:
		draw_arc(Vector2.ZERO, 59.0, 0.0, TAU, 28, Color(0.97, 0.78, 0.35, 0.8), 3.0)
