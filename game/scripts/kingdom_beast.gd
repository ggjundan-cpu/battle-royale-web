extends CharacterBody2D

signal player_hit(amount: int, origin: Vector2)
signal damaged(world_position: Vector2, amount: int)
signal defeated

enum State { PATROL, CHASE, TELEGRAPH, EXHAUSTED, FLEE, DEAD }

@export var max_hp: int = 360
var hp: int = 360
var target: CharacterBody2D
var state: State = State.PATROL
var state_timer: float = 0.0
var stamina: float = 100.0
var attack_index: int = -1
var attack_reach: float = 130.0
var attack_damage: int = 14
var aim := Vector2.LEFT
var patrol_direction: float = 1.0
var hit_flash: float = 0.0
var exit_timer: float = 0.0

func _ready() -> void:
	name = "Ashmaw"
	hp = max_hp
	collision_layer = 4
	collision_mask = 0

func set_target(value: CharacterBody2D) -> void:
	target = value

func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	hit_flash = maxf(0.0, hit_flash - delta)
	state_timer = maxf(0.0, state_timer - delta)
	if target == null or not is_instance_valid(target):
		velocity = Vector2.ZERO
		return
	var offset := target.global_position - global_position
	var distance := offset.length()
	if distance > 0.1:
		aim = offset.normalized()
	match state:
		State.PATROL:
			velocity = Vector2(patrol_direction * 38.0, 0.0)
			if distance < 440.0:
				state = State.CHASE
		State.CHASE:
			if distance > 620.0:
				state = State.PATROL
			elif distance <= 155.0 and state_timer <= 0.0:
				_begin_attack()
			else:
				velocity = aim * 72.0
		State.TELEGRAPH:
			velocity = Vector2.ZERO
			if state_timer <= 0.0:
				_strike(distance)
		State.EXHAUSTED:
			velocity = Vector2.ZERO
			stamina = minf(100.0, stamina + 20.0 * delta)
			if state_timer <= 0.0 and stamina >= 55.0:
				state = State.CHASE
		State.FLEE:
			velocity = -aim * 96.0
			exit_timer += delta
			if distance > 700.0 or exit_timer > 14.0:
				state = State.DEAD
				defeated.emit()
	move_and_slide()
	queue_redraw()

func _begin_attack() -> void:
	attack_index = (attack_index + 1) % 3
	var reaches := [138.0, 205.0, 265.0]
	var damages := [13, 18, 23]
	var windups := [0.66, 0.92, 1.12]
	attack_reach = reaches[attack_index]
	attack_damage = damages[attack_index]
	state_timer = windups[attack_index]
	stamina = maxf(0.0, stamina - 31.0)
	state = State.TELEGRAPH
	queue_redraw()

func _strike(distance: float) -> void:
	if distance <= attack_reach:
		player_hit.emit(attack_damage, global_position)
	if stamina <= 5.0:
		state = State.EXHAUSTED
		state_timer = 2.4
	else:
		state = State.CHASE
		state_timer = 0.82
	queue_redraw()

func take_hit(amount: int) -> void:
	if state == State.DEAD or amount <= 0:
		return
	hp = maxi(0, hp - amount)
	hit_flash = 0.24
	damaged.emit(global_position, amount)
	if hp <= 0:
		state = State.DEAD
		velocity = Vector2.ZERO
		defeated.emit()
	elif hp <= int(float(max_hp) * 0.22):
		state = State.FLEE
		exit_timer = 0.0
	else:
		state = State.CHASE
		state_timer = 0.25
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2(2, 12), 55.0, Color(0.08, 0.07, 0.06, 0.55))
	var hide := Color(0.88, 0.70, 0.43) if hit_flash > 0.0 else Color(0.58, 0.24, 0.16)
	draw_circle(Vector2.ZERO, 47.0, Color(0.15, 0.09, 0.08))
	draw_circle(Vector2.ZERO, 40.0, hide)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-25, -24), Vector2(-40, -55), Vector2(-5, -35)
	]), Color(0.76, 0.58, 0.31))
	draw_colored_polygon(PackedVector2Array([
		Vector2(25, -24), Vector2(40, -55), Vector2(5, -35)
	]), Color(0.76, 0.58, 0.31))
	draw_circle(Vector2(-15, -8), 6.0, Color(1.0, 0.75, 0.19))
	draw_circle(Vector2(15, -8), 6.0, Color(1.0, 0.75, 0.19))
	draw_rect(Rect2(-54, -78, 108, 8), Color(0.12, 0.07, 0.06))
	draw_rect(Rect2(-52, -76, 104.0 * float(hp) / float(max_hp), 4), Color(0.81, 0.22, 0.13))
	draw_rect(Rect2(-52, -66, 104.0 * stamina / 100.0, 4), Color(0.36, 0.75, 0.84))
	if state == State.TELEGRAPH:
		draw_arc(Vector2.ZERO, attack_reach, aim.angle() - 0.55, aim.angle() + 0.55, 28, Color(1.0, 0.25, 0.08, 0.9), 9.0)
		draw_circle(Vector2.ZERO, 49.0, Color(1.0, 0.24, 0.05, 0.22))
	if state == State.EXHAUSTED:
		draw_arc(Vector2.ZERO, 58.0, 0.0, TAU, 32, Color(0.45, 0.83, 1.0, 0.9), 4.0)
	if state == State.FLEE:
		draw_arc(Vector2.ZERO, 58.0, 0.0, TAU, 32, Color(1.0, 0.78, 0.28, 0.9), 3.0)
