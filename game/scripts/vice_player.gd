extends CharacterBody3D

signal health_changed(value: float, maximum: float)
signal stamina_changed(value: float, maximum: float)

@export var walk_speed: float = 5.2
@export var sprint_speed: float = 8.0
@export var acceleration: float = 20.0
@export var jump_velocity: float = 6.2
@export var max_health: float = 100.0
@export var max_stamina: float = 100.0

var health: float = 100.0
var stamina: float = 100.0
var move_input: Vector2 = Vector2.ZERO
var camera_yaw: float = 0.0
var running: bool = false
var exhausted: bool = false
var jump_queued: bool = false
var walk_clock: float = 0.0
var status_clock: float = 0.0
var left_leg: MeshInstance3D
var right_leg: MeshInstance3D

func _ready() -> void:
	name = "VicePlayer"
	collision_layer = 1
	collision_mask = 1
	health = max_health
	stamina = max_stamina
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.36
	shape.height = 1.75
	collider.shape = shape
	collider.position.y = 0.88
	add_child(collider)
	_build_character()
	health_changed.emit(health, max_health)
	stamina_changed.emit(stamina, max_stamina)

func _physics_process(delta: float) -> void:
	var direction := Vector3(move_input.x, 0.0, move_input.y)
	direction = direction.rotated(Vector3.UP, camera_yaw).limit_length(1.0)
	var moving := direction.length_squared() > 0.01
	if running and moving and not exhausted:
		stamina = maxf(0.0, stamina - 22.0 * delta)
		if stamina <= 0.0:
			exhausted = true
			running = false
	else:
		stamina = minf(max_stamina, stamina + 17.0 * delta)
		if exhausted and stamina >= 30.0:
			exhausted = false

	var speed := sprint_speed if running and not exhausted else walk_speed
	if exhausted:
		speed *= 0.72
	velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
	if is_on_floor():
		if jump_queued:
			velocity.y = jump_velocity
		elif velocity.y < 0.0:
			velocity.y = -0.2
	else:
		velocity.y -= 20.0 * delta
	jump_queued = false

	if moving:
		var facing := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, facing, minf(1.0, delta * 10.0))
		walk_clock += delta * (13.0 if running else 8.0)
	else:
		walk_clock = move_toward(walk_clock, 0.0, delta * 5.0)
	left_leg.rotation.x = sin(walk_clock) * 0.42 if moving else 0.0
	right_leg.rotation.x = -sin(walk_clock) * 0.42 if moving else 0.0
	move_and_slide()

	status_clock -= delta
	if status_clock <= 0.0:
		status_clock = 0.15
		stamina_changed.emit(stamina, max_stamina)

func set_move_input(value: Vector2) -> void:
	move_input = value.limit_length(1.0)

func set_running(active: bool) -> void:
	running = active and not exhausted

func request_jump() -> void:
	jump_queued = true

func take_damage(amount: float) -> void:
	health = maxf(0.0, health - amount)
	health_changed.emit(health, max_health)

func _build_character() -> void:
	var jacket := _material(Color(0.12, 0.25, 0.29), 0.72)
	var pants := _material(Color(0.12, 0.14, 0.16), 0.82)
	var skin := _material(Color(0.66, 0.46, 0.34), 0.75)
	var accent := _material(Color(0.83, 0.49, 0.20), 0.5)
	_add_box(Vector3(0.0, 1.12, 0.0), Vector3(0.62, 0.70, 0.34), jacket)
	_add_sphere(Vector3(0.0, 1.72, 0.0), 0.21, skin)
	left_leg = _add_box(Vector3(-0.17, 0.48, 0.0), Vector3(0.23, 0.62, 0.27), pants)
	right_leg = _add_box(Vector3(0.17, 0.48, 0.0), Vector3(0.23, 0.62, 0.27), pants)
	for side in [-1.0, 1.0]:
		_add_box(Vector3(side * 0.39, 1.12, 0.0), Vector3(0.18, 0.58, 0.22), jacket)
		_add_box(Vector3(side * 0.17, 0.16, -0.04), Vector3(0.25, 0.16, 0.36), accent)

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

func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
