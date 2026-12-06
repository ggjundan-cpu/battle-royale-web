extends CharacterBody3D

signal died

@export var max_health: float = 90.0
@export var attack_damage: float = 16.0
@export var move_speed: float = 3.0

enum BrainState { PATROL, CHASE, WINDUP, RECOVER, DEAD }

var health: float = 90.0
var state: int = BrainState.PATROL
var target: CharacterBody3D
var home_position: Vector3
var state_timer: float = 0.0
var attack_cooldown: float = 0.0
var body_material: StandardMaterial3D

func _ready() -> void:
	name = "Ashen Wraith"
	health = max_health
	home_position = global_position
	collision_layer = 4
	collision_mask = 1

	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.43
	capsule.height = 2.0
	collider.shape = capsule
	collider.position.y = 1.0
	add_child(collider)
	_build_wraith()

func set_target(value: CharacterBody3D) -> void:
	target = value

func _physics_process(delta: float) -> void:
	if state == BrainState.DEAD:
		state_timer -= delta
		if state_timer <= 0.0:
			queue_free()
		return
	if target == null:
		return

	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	state_timer = maxf(0.0, state_timer - delta)
	var distance := global_position.distance_to(target.global_position)
	var toward := target.global_position - global_position
	toward.y = 0.0

	match state:
		BrainState.PATROL:
			velocity.x = move_toward(velocity.x, 0.0, 9.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 9.0 * delta)
			if distance < 20.0:
				state = BrainState.CHASE
		BrainState.CHASE:
			if distance > 34.0:
				state = BrainState.PATROL
				velocity.x = 0.0
				velocity.z = 0.0
			elif distance <= 2.45 and attack_cooldown <= 0.0:
				state = BrainState.WINDUP
				state_timer = 0.82
				attack_cooldown = 1.4
				body_material.albedo_color = Color(0.84, 0.39, 0.19)
			else:
				_move_toward(toward, delta)
		BrainState.WINDUP:
			velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
			if state_timer <= 0.0:
				if distance <= 3.0 and target.has_method("take_damage"):
					target.call("take_damage", attack_damage)
				state = BrainState.RECOVER
				state_timer = 0.72
				body_material.albedo_color = Color(0.39, 0.19, 0.48)
		BrainState.RECOVER:
			velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
			if state_timer <= 0.0:
				state = BrainState.CHASE
				body_material.albedo_color = Color(0.48, 0.30, 0.58)

	if toward.length_squared() > 0.02 and state != BrainState.DEAD:
		rotation.y = lerp_angle(rotation.y, atan2(-toward.x, -toward.z), delta * 7.0)
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	elif velocity.y < 0.0:
		velocity.y = -0.2
	move_and_slide()

func _move_toward(direction: Vector3, delta: float) -> void:
	var normalized := direction.normalized()
	velocity.x = move_toward(velocity.x, normalized.x * move_speed, 8.0 * delta)
	velocity.z = move_toward(velocity.z, normalized.z * move_speed, 8.0 * delta)

func take_damage(amount: float) -> void:
	if state == BrainState.DEAD:
		return
	health = maxf(0.0, health - amount)
	if health <= 0.0:
		state = BrainState.DEAD
		state_timer = 1.0
		velocity = Vector3.ZERO
		died.emit()
	else:
		state = BrainState.CHASE
		body_material.albedo_color = Color(0.95, 0.63, 0.24)

func _build_wraith() -> void:
	body_material = StandardMaterial3D.new()
	body_material.albedo_color = Color(0.48, 0.30, 0.58)
	body_material.roughness = 0.65
	var core := MeshInstance3D.new()
	var core_mesh := CapsuleMesh.new()
	core_mesh.radius = 0.55
	core_mesh.height = 1.75
	core.mesh = core_mesh
	core.position.y = 1.0
	core.material_override = body_material
	add_child(core)

	var eye_material := StandardMaterial3D.new()
	eye_material.albedo_color = Color(1.0, 0.29, 0.08)
	eye_material.emission_enabled = true
	eye_material.emission = Color(0.9, 0.12, 0.02)
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.085
		eye_mesh.height = 0.17
		eye.mesh = eye_mesh
		eye.position = Vector3(side * 0.18, 1.45, -0.45)
		eye.material_override = eye_material
		add_child(eye)
