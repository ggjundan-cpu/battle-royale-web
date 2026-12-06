extends CharacterBody2D

signal attack_requested(origin: Vector2, direction: Vector2, power: int, reach: float)
signal hud_changed(hp: int, stamina: float, exhausted: bool)
signal hitstop_requested()
signal weapon_changed(name: String)

@export var walk_speed: float = 205.0
@export var sprint_speed: float = 325.0
@export var max_hp: int = 100
@export var max_stamina: float = 100.0

var hp: int = 100
var stamina: float = 100.0
var move_input: Vector2 = Vector2.ZERO
var aim_direction: Vector2 = Vector2.RIGHT
var sprinting: bool = false
var firing: bool = false
var exhausted: bool = false
var attack_timer: float = 0.0
var attack_cooldown: float = 0.0
var dodge_timer: float = 0.0
var invulnerability_timer: float = 0.0
var dodge_direction: Vector2 = Vector2.ZERO
var attack_area: Area2D
var _attack_hit: bool = false
var item_uses: int = 3
var weapon_index: int = 0
var _hud_timer: float = 0.0

func _ready() -> void:
	name = "Player"
	z_index = 2

	var collider := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 15.0
	collider.shape = shape
	add_child(collider)

	var hurtbox := Area2D.new()
	hurtbox.name = "Hurtbox"
	hurtbox.collision_layer = 2
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	add_child(hurtbox)
	var hurt_shape := CollisionShape2D.new()
	var hurt_circle := CircleShape2D.new()
	hurt_circle.radius = 18.0
	hurt_shape.shape = hurt_circle
	hurtbox.add_child(hurt_shape)

	attack_area = Area2D.new()
	attack_area.name = "AttackHitbox"
	attack_area.collision_layer = 0
	attack_area.collision_mask = 4
	attack_area.monitoring = false
	attack_area.monitorable = false
	add_child(attack_area)
	var attack_shape := CollisionShape2D.new()
	var attack_circle := CircleShape2D.new()
	attack_circle.radius = 45.0
	attack_shape.shape = attack_circle
	attack_area.add_child(attack_shape)
	attack_area.area_entered.connect(_on_attack_area_entered)

	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	camera.make_current()
	add_child(camera)
	hud_changed.emit(hp, stamina, exhausted)

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	dodge_timer = maxf(0.0, dodge_timer - delta)
	invulnerability_timer = maxf(0.0, invulnerability_timer - delta)

	if sprinting and move_input.length_squared() > 0.04 and attack_timer <= 0.0 and dodge_timer <= 0.0 and not exhausted:
		stamina = maxf(0.0, stamina - 25.0 * delta)
		if stamina <= 0.0:
			exhausted = true
			sprinting = false
	elif attack_timer <= 0.0 and dodge_timer <= 0.0:
		stamina = minf(max_stamina, stamina + (9.0 if exhausted else 21.0) * delta)
		if exhausted and stamina >= 30.0:
			exhausted = false

	if firing:
		_try_attack()
	if attack_timer <= 0.0:
		attack_area.monitoring = false

	var speed := sprint_speed if sprinting and not exhausted else walk_speed
	if exhausted:
		speed *= 0.72
	if attack_timer > 0.0:
		velocity = Vector2.ZERO
	elif dodge_timer > 0.0:
		velocity = dodge_direction * 510.0
	else:
		velocity = move_input * speed
	move_and_slide()

	_hud_timer -= delta
	if _hud_timer <= 0.0:
		_hud_timer = 0.12
		hud_changed.emit(hp, stamina, exhausted)
	queue_redraw()

func _try_attack() -> void:
	if attack_cooldown > 0.0 or attack_timer > 0.0 or dodge_timer > 0.0 or exhausted or stamina < 18.0:
		return
	stamina = maxf(0.0, stamina - 18.0)
	if stamina <= 0.0:
		exhausted = true
	_attack_hit = false
	attack_timer = 0.42
	attack_cooldown = 0.48
	attack_area.position = aim_direction * 48.0
	attack_area.rotation = aim_direction.angle()
	attack_area.monitoring = true
	attack_requested.emit(global_position, aim_direction, 34, 96.0)

func _on_attack_area_entered(area: Area2D) -> void:
	if _attack_hit or attack_timer <= 0.0:
		return
	var target := area.get_parent()
	if target != null and target.has_method("take_hit"):
		target.take_hit(34)
		_attack_hit = true
		hitstop_requested.emit()

func cycle_weapon() -> void:
	weapon_index = (weapon_index + 1) % 3
	var weapon_names: Array[String] = ["PEDANG", "PALU", "BUSUR"]
	weapon_changed.emit(weapon_names[weapon_index])

func try_dodge() -> void:
	if exhausted or stamina < 28.0 or attack_timer > 0.0 or dodge_timer > 0.0:
		return
	stamina -= 28.0
	if stamina <= 0.0:
		exhausted = true
	dodge_direction = move_input.normalized() if move_input.length_squared() > 0.04 else -aim_direction
	dodge_timer = 0.24
	invulnerability_timer = 0.32
	sprinting = false

func receive_hit(amount: int) -> void:
	if invulnerability_timer > 0.0 or hp <= 0:
		return
	var final_damage := amount
	if exhausted:
		final_damage = roundi(float(amount) * 1.5)
	hp = maxi(0, hp - final_damage)
	hitstop_requested.emit()
	hud_changed.emit(hp, stamina, exhausted)

func use_item() -> void:
	if item_uses <= 0 or hp >= max_hp:
		return
	item_uses -= 1
	hp = mini(max_hp, hp + 35)
	hud_changed.emit(hp, stamina, exhausted)

func _draw() -> void:
	draw_circle(Vector2.ZERO, 19.0, Color(0.08, 0.16, 0.17))
	draw_circle(Vector2.ZERO, 14.0, Color(0.22, 0.66, 0.58))
	draw_circle(Vector2(-3.0, -4.0), 5.0, Color(0.76, 0.83, 0.70))
	draw_line(Vector2.ZERO, aim_direction * 31.0, Color(0.16, 0.12, 0.09), 8.0)
	draw_line(Vector2.ZERO, aim_direction * 31.0, Color(0.84, 0.76, 0.55), 3.0)
	if attack_timer > 0.0:
		draw_arc(aim_direction * 39.0, 52.0, -0.8, 0.8, 18, Color(1.0, 0.89, 0.53, 0.9), 5.0)
	if dodge_timer > 0.0:
		draw_circle(Vector2.ZERO, 25.0, Color(0.62, 0.84, 0.88, 0.3))

func set_move_input(value: Vector2) -> void:
	move_input = value.limit_length(1.0)

func set_aim_direction(value: Vector2) -> void:
	if value.length_squared() > 0.01:
		aim_direction = value.normalized()

func set_firing(active: bool) -> void:
	firing = active

func set_sprinting(active: bool) -> void:
	sprinting = active and not exhausted

