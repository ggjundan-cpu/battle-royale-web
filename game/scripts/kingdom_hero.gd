extends CharacterBody2D

signal health_changed(value: float, maximum: float)
signal stamina_changed(value: float, maximum: float)
signal attack_requested(origin: Vector2, direction: Vector2, damage: int, reach: float)
signal defeated
signal potion_changed(count: int)
signal weapon_changed(name: String)

const MAP_SIZE := Vector2(2200.0, 1400.0)

@export var max_health: float = 100.0
@export var max_stamina: float = 100.0

var health: float = 100.0
var stamina: float = 100.0
var move_input := Vector2.ZERO
var facing := Vector2.RIGHT
var running := false
var exhausted := false
var dead := false
var invulnerable: float = 0.0
var attack_lock: float = 0.0
var attack_clock: float = 0.0
var hit_flash: float = 0.0
var potions: int = 2
var weapon_index: int = 0
var weapon_names := ["PEDANG", "PALU"]
var weapon_damage := [42, 68]
var weapon_reach := [142.0, 125.0]
var weapon_cost := [17.0, 29.0]
var stamina_clock: float = 0.0

func _ready() -> void:
	name = "Kesatria"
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
	potion_changed.emit(potions)
	weapon_changed.emit(weapon_names[weapon_index])

func _physics_process(delta: float) -> void:
	if dead:
		return
	invulnerable = maxf(0.0, invulnerable - delta)
	attack_lock = maxf(0.0, attack_lock - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	if attack_lock <= 0.0 and move_input.length_squared() > 0.03:
		facing = move_input.normalized()
	if running and move_input.length_squared() > 0.03 and not exhausted:
		stamina = maxf(0.0, stamina - 23.0 * delta)
		if stamina <= 0.0:
			exhausted = true
			running = false
	else:
		stamina = minf(max_stamina, stamina + 17.0 * delta)
		if exhausted and stamina >= 30.0:
			exhausted = false
	var speed := 0.0 if attack_lock > 0.0 else (295.0 if running and not exhausted else 205.0)
	velocity = move_input * speed
	move_and_slide()
	global_position.x = clampf(global_position.x, 28.0, MAP_SIZE.x - 28.0)
	global_position.y = clampf(global_position.y, 28.0, MAP_SIZE.y - 28.0)
	stamina_clock -= delta
	if stamina_clock <= 0.0:
		stamina_clock = 0.12
		stamina_changed.emit(stamina, max_stamina)
	queue_redraw()

func set_move_input(value: Vector2) -> void:
	move_input = value.limit_length(1.0)

func set_running(active: bool) -> void:
	running = active and not exhausted and not dead

func attack() -> void:
	if dead or attack_lock > 0.0 or stamina < weapon_cost[weapon_index]:
		return
	stamina -= weapon_cost[weapon_index]
	stamina_changed.emit(stamina, max_stamina)
	attack_lock = 0.42 if weapon_index == 0 else 0.72
	attack_clock = attack_lock
	attack_requested.emit(global_position, facing, weapon_damage[weapon_index], weapon_reach[weapon_index])
	queue_redraw()

func dodge() -> void:
	if dead or attack_lock > 0.0 or stamina < 28.0:
		return
	stamina -= 28.0
	stamina_changed.emit(stamina, max_stamina)
	invulnerable = 0.52
	var direction := move_input.normalized() if move_input.length_squared() > 0.03 else facing
	global_position += direction * 92.0
	global_position.x = clampf(global_position.x, 28.0, MAP_SIZE.x - 28.0)
	global_position.y = clampf(global_position.y, 28.0, MAP_SIZE.y - 28.0)

func use_potion() -> void:
	if dead or potions <= 0 or health >= max_health:
		return
	potions -= 1
	health = minf(max_health, health + 38.0)
	health_changed.emit(health, max_health)
	potion_changed.emit(potions)

func swap_weapon() -> void:
	weapon_index = (weapon_index + 1) % weapon_names.size()
	weapon_changed.emit(weapon_names[weapon_index])

func take_damage(amount: int) -> void:
	if dead or invulnerable > 0.0:
		return
	health = maxf(0.0, health - float(amount))
	hit_flash = 0.25
	health_changed.emit(health, max_health)
	if health <= 0.0:
		dead = true
		defeated.emit()
	queue_redraw()

func _draw() -> void:
	var body := Color(0.88, 0.80, 0.59) if hit_flash > 0.0 else Color(0.26, 0.39, 0.43)
	draw_circle(Vector2(3, 10), 23.0, Color(0.04, 0.07, 0.05, 0.48))
	draw_ellipse(Vector2(-7, 11), Vector2(7, 9), Color(0.23, 0.18, 0.13))
	draw_ellipse(Vector2(7, 11), Vector2(7, 9), Color(0.23, 0.18, 0.13))
	draw_circle(Vector2.ZERO, 17.0, body.darkened(0.2))
	draw_circle(Vector2(0, -3), 13.0, body)
	draw_circle(Vector2(0, -15), 8.0, Color(0.78, 0.59, 0.41))
	draw_arc(Vector2(0, -16), 9.0, PI, TAU, 18, Color(0.78, 0.67, 0.38), 4.0)
	var blade_color := Color(0.85, 0.79, 0.58) if weapon_index == 0 else Color(0.39, 0.31, 0.24)
	var blade_end := facing * (37.0 if attack_lock > 0.0 else 28.0)
	draw_line(facing * 8.0, blade_end, blade_color, 6.0)
	if invulnerable > 0.0:
		draw_arc(Vector2.ZERO, 26.0, 0.0, TAU, 24, Color(0.55, 0.85, 1.0, 0.8), 3.0)

func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for step in range(17):
		var angle := TAU * float(step) / 16.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)
