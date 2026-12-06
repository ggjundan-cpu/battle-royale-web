extends CharacterBody2D

signal health_changed(value: float, maximum: float)
signal stamina_changed(value: float, maximum: float)
signal ammo_changed(loaded: int, reserve: int)
signal fire_requested(origin: Vector2, direction: Vector2)
signal defeated

@export var walk_speed: float = 225.0
@export var sprint_speed: float = 330.0
@export var max_health: float = 100.0
@export var max_stamina: float = 100.0

var health: float = 100.0
var stamina: float = 100.0
var loaded_ammo: int = 30
var reserve_ammo: int = 120
var medkits: int = 2
var move_input := Vector2.ZERO
var aim_direction := Vector2.RIGHT
var firing: bool = false
var sprinting: bool = false
var is_dead: bool = false
var shot_timer: float = 0.0
var reload_timer: float = 0.0
var hud_timer: float = 0.0
var exhausted: bool = false

func _ready() -> void:
	name = "Player"
	collision_layer = 2
	collision_mask = 1
	var collider := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 15.0
	collider.shape = shape
	add_child(collider)
	health_changed.emit(health, max_health)
	stamina_changed.emit(stamina, max_stamina)
	ammo_changed.emit(loaded_ammo, reserve_ammo)

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	shot_timer = maxf(0.0, shot_timer - delta)
	if reload_timer > 0.0:
		reload_timer -= delta
		if reload_timer <= 0.0:
			var amount := mini(30 - loaded_ammo, reserve_ammo)
			loaded_ammo += amount
			reserve_ammo -= amount
			ammo_changed.emit(loaded_ammo, reserve_ammo)
	if sprinting and move_input.length_squared() > 0.02 and not exhausted:
		stamina = maxf(0.0, stamina - 24.0 * delta)
		if stamina <= 0.0:
			exhausted = true
			sprinting = false
	else:
		stamina = minf(max_stamina, stamina + 17.0 * delta)
		if exhausted and stamina >= 30.0:
			exhausted = false
	velocity = move_input * (sprint_speed if sprinting and not exhausted else walk_speed)
	move_and_slide()
	if firing and shot_timer <= 0.0 and reload_timer <= 0.0:
		_fire()
	hud_timer -= delta
	if hud_timer <= 0.0:
		hud_timer = 0.12
		stamina_changed.emit(stamina, max_stamina)
	queue_redraw()

func _fire() -> void:
	if loaded_ammo <= 0:
		request_reload()
		return
	loaded_ammo -= 1
	shot_timer = 0.17
	ammo_changed.emit(loaded_ammo, reserve_ammo)
	fire_requested.emit(global_position, aim_direction)

func set_move_input(value: Vector2) -> void:
	move_input = value.limit_length(1.0)

func set_aim_direction(value: Vector2) -> void:
	if value.length_squared() > 0.01:
		aim_direction = value.normalized()
		queue_redraw()

func set_firing(active: bool) -> void:
	firing = active

func set_sprinting(active: bool) -> void:
	sprinting = active and not exhausted

func request_reload() -> void:
	if reload_timer > 0.0 or loaded_ammo >= 30 or reserve_ammo <= 0 or is_dead:
		return
	reload_timer = 1.45

func use_medkit() -> void:
	if medkits <= 0 or health >= max_health or is_dead:
		return
	medkits -= 1
	health = minf(max_health, health + 45.0)
	health_changed.emit(health, max_health)

func take_damage(amount: float) -> void:
	if is_dead:
		return
	health = maxf(0.0, health - amount)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		is_dead = true
		firing = false
		velocity = Vector2.ZERO
		defeated.emit()

func _draw() -> void:
	draw_circle(Vector2(2, 5), 19.0, Color(0.04, 0.07, 0.06, 0.55))
	draw_circle(Vector2.ZERO, 16.0, Color(0.12, 0.20, 0.24))
	draw_circle(Vector2.ZERO, 12.0, Color(0.25, 0.48, 0.43))
	draw_circle(Vector2(-3, -4), 5.0, Color(0.79, 0.68, 0.51))
	draw_line(aim_direction * 5.0, aim_direction * 28.0, Color(0.12, 0.13, 0.12), 8.0)
	draw_line(aim_direction * 8.0, aim_direction * 30.0, Color(0.75, 0.75, 0.65), 4.0)
