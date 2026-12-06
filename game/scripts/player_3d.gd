extends CharacterBody3D

@export var walk_speed: float = 5.2
@export var run_speed: float = 8.0
@export var acceleration: float = 18.0
@export var gravity_strength: float = 24.0

var move_input: Vector2 = Vector2.ZERO
var camera_yaw: float = 0.0
var running: bool = false

func _ready() -> void:
	name = "Protagonist"
	collision_layer = 1
	collision_mask = 1

	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.36
	capsule.height = 1.9
	collider.shape = capsule
	collider.position.y = 0.95
	add_child(collider)
	_build_character()
	_create_shadow()

func _physics_process(delta: float) -> void:
	var local_direction := Vector3(move_input.x, 0.0, move_input.y)
	var world_direction := local_direction.rotated(Vector3.UP, camera_yaw).limit_length(1.0)
	var speed := run_speed if running else walk_speed
	var desired_velocity := world_direction * speed

	velocity.x = move_toward(velocity.x, desired_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, desired_velocity.z, acceleration * delta)
	if not is_on_floor():
		velocity.y -= gravity_strength * delta
	elif velocity.y < 0.0:
		velocity.y = -0.2

	if world_direction.length_squared() > 0.01:
		var target_angle := atan2(-world_direction.x, -world_direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, minf(1.0, delta * 11.0))
	move_and_slide()

func set_move_input(value: Vector2) -> void:
	move_input = value.limit_length(1.0)

func set_running(active: bool) -> void:
	running = active

func _build_character() -> void:
	var jacket := _material(Color(0.12, 0.28, 0.34))
	var trousers := _material(Color(0.16, 0.19, 0.22))
	var skin := _material(Color(0.62, 0.39, 0.27))
	var shoes := _material(Color(0.07, 0.08, 0.09))
	_add_box(Vector3(0.0, 1.16, 0.0), Vector3(0.68, 0.83, 0.38), jacket)
	_add_sphere(Vector3(0.0, 1.83, 0.0), 0.25, skin)

	for side in [-1.0, 1.0]:
		var leg := _add_box(Vector3(side * 0.18, 0.48, 0.0), Vector3(0.25, 0.62, 0.31), trousers)
		leg.rotation.z = side * -0.035
		_add_box(Vector3(side * 0.18, 0.14, -0.035), Vector3(0.28, 0.20, 0.43), shoes)
		var arm := _add_box(Vector3(side * 0.48, 1.15, 0.0), Vector3(0.20, 0.68, 0.23), jacket)
		arm.rotation.z = side * -0.08
		_add_sphere(Vector3(side * 0.49, 0.78, 0.0), 0.12, skin)

func _create_shadow() -> void:
	var shadow := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.48
	mesh.bottom_radius = 0.48
	mesh.height = 0.025
	shadow.mesh = mesh
	shadow.position.y = 0.025
	shadow.material_override = _material(Color(0.06, 0.08, 0.09, 0.38))
	add_child(shadow)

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

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	return material
