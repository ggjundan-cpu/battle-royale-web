extends CharacterBody3D

signal health_changed(value: float, maximum: float)
signal stamina_changed(value: float, maximum: float)
signal defeated

@export var walk_speed: float = 5.2
@export var run_speed: float = 8.0
@export var acceleration: float = 20.0
@export var gravity_strength: float = 24.0
@export var max_health: float = 100.0
@export var max_stamina: float = 100.0

var health: float = 100.0
var stamina: float = 100.0
var move_input: Vector2 = Vector2.ZERO
var camera_yaw: float = 0.0
var running: bool = false
var exhausted: bool = false
var attack_cooldown: float = 0.0
var attack_animation: float = 0.0
var dodge_timer: float = 0.0
var invulnerability_timer: float = 0.0
var dodge_direction: Vector3 = Vector3.ZERO
var is_defeated: bool = false
var weapon: MeshInstance3D

func _ready() -> void:
	name = "EldoriaHero"
	health = max_health
	stamina = max_stamina
	collision_layer = 1
	collision_mask = 1

	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.36
	capsule.height = 1.8
	collider.shape = capsule
	collider.position.y = 0.9
	add_child(collider)
	_build_character()
	health_changed.emit(health, max_health)
	stamina_changed.emit(stamina, max_stamina)

func _physics_process(delta: float) -> void:
	if is_defeated:
		return

	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_animation = maxf(0.0, attack_animation - delta)
	dodge_timer = maxf(0.0, dodge_timer - delta)
	invulnerability_timer = maxf(0.0, invulnerability_timer - delta)

	var direction := Vector3(move_input.x, 0.0, move_input.y)
	direction = direction.rotated(Vector3.UP, camera_yaw).limit_length(1.0)

	if running and direction.length_squared() > 0.01 and stamina > 0.0 and not exhausted:
		stamina = maxf(0.0, stamina - 23.0 * delta)
		if stamina <= 0.0:
			exhausted = true
			running = false
			stamina_changed.emit(stamina, max_stamina)
	else:
		var old_stamina := stamina
		stamina = minf(max_stamina, stamina + 17.0 * delta)
		if exhausted and stamina >= 32.0:
			exhausted = false
		if floorf(old_stamina) != floorf(stamina):
			stamina_changed.emit(stamina, max_stamina)

	if dodge_timer > 0.0:
		velocity.x = dodge_direction.x * 14.0
		velocity.z = dodge_direction.z * 14.0
	else:
		var speed := walk_speed
		if running and not exhausted and stamina > 0.0:
			speed = run_speed
		velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)

	if not is_on_floor():
		velocity.y -= gravity_strength * delta
	elif velocity.y < 0.0:
		velocity.y = -0.2

	if direction.length_squared() > 0.01:
		var facing_angle := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, facing_angle, minf(1.0, delta * 12.0))

	if weapon != null:
		var swing_progress := 1.0 - attack_animation / 0.30
		weapon.rotation.x = sin(swing_progress * PI) * 1.65

	move_and_slide()

func set_move_input(value: Vector2) -> void:
	move_input = value.limit_length(1.0)

func set_running(active: bool) -> void:
	running = active and not exhausted

func request_attack() -> void:
	if is_defeated or attack_cooldown > 0.0 or stamina < 12.0:
		return
	stamina -= 12.0
	stamina_changed.emit(stamina, max_stamina)
	attack_cooldown = 0.52
	attack_animation = 0.30
	_perform_attack()

func request_dodge() -> void:
	if is_defeated or dodge_timer > 0.0 or stamina < 24.0:
		return
	stamina -= 24.0
	stamina_changed.emit(stamina, max_stamina)
	var direction := Vector3(move_input.x, 0.0, move_input.y).rotated(Vector3.UP, camera_yaw)
	dodge_direction = direction.normalized() if direction.length_squared() > 0.01 else -global_transform.basis.z
	dodge_timer = 0.34
	invulnerability_timer = 0.28

func _perform_attack() -> void:
	var shape := SphereShape3D.new()
	shape.radius = 1.55
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	var forward := -global_transform.basis.z
	query.transform = Transform3D(Basis.IDENTITY, global_position + Vector3.UP * 1.0 + forward * 1.2)
	query.collision_mask = 4
	query.collide_with_areas = false
	var hits := get_world_3d().direct_space_state.intersect_shape(query, 8)
	for hit in hits:
		var target: Object = hit.get("collider")
		if target != null and target.has_method("take_damage"):
			target.call("take_damage", 28.0)
			break

func take_damage(amount: float) -> void:
	if is_defeated or invulnerability_timer > 0.0:
		return
	health = maxf(0.0, health - amount)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		is_defeated = true
		running = false
		velocity = Vector3.ZERO
		defeated.emit()

func heal(amount: float) -> void:
	if is_defeated:
		return
	health = minf(max_health, health + amount)
	health_changed.emit(health, max_health)

func _build_character() -> void:
	var coat := _material(Color(0.24, 0.28, 0.34))
	var leather := _material(Color(0.20, 0.12, 0.08))
	var skin := _material(Color(0.69, 0.48, 0.34))
	var steel := _material(Color(0.70, 0.77, 0.82), 0.32)

	_add_box(Vector3(0.0, 1.12, 0.0), Vector3(0.62, 0.72, 0.34), coat)
	_add_sphere(Vector3(0.0, 1.72, 0.0), 0.22, skin)
	for side in [-1.0, 1.0]:
		_add_box(Vector3(side * 0.17, 0.48, 0.0), Vector3(0.23, 0.58, 0.27), leather)
		_add_box(Vector3(side * 0.17, 0.14, -0.04), Vector3(0.25, 0.18, 0.36), leather)
		_add_box(Vector3(side * 0.40, 1.12, 0.0), Vector3(0.18, 0.61, 0.22), coat)

	weapon = _add_box(Vector3(0.55, 1.04, -0.30), Vector3(0.10, 0.82, 0.12), steel)
	weapon.rotation.z = -0.25
	_add_box(Vector3(0.55, 0.67, -0.30), Vector3(0.28, 0.08, 0.13), leather)

func _add_box(at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	add_child(instance)
	return instance

func _add_sphere(at: Vector3, radius: float, material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	add_child(instance)

func _material(color: Color, roughness: float = 0.78) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
