extends CharacterBody3D

@export var max_speed: float = 23.0
@export var acceleration: float = 14.0
@export var braking: float = 22.0
@export var steering_speed: float = 1.45

var drive_input: Vector2 = Vector2.ZERO
var driving: bool = false
var speed: float = 0.0
var gravity_strength: float = 24.0

func _ready() -> void:
	name = "District Coupe"
	collision_layer = 2
	collision_mask = 1

	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.15, 1.15, 4.25)
	collider.shape = shape
	collider.position.y = 0.68
	add_child(collider)
	_build_car()

func _physics_process(delta: float) -> void:
	if driving:
		_drive(delta)
	else:
		speed = move_toward(speed, 0.0, braking * delta)
		velocity.x = 0.0
		velocity.z = 0.0

	if not is_on_floor():
		velocity.y -= gravity_strength * delta
	elif velocity.y < 0.0:
		velocity.y = -0.2
	move_and_slide()

func set_drive_input(value: Vector2) -> void:
	drive_input = value.limit_length(1.0)

func set_driving(active: bool) -> void:
	driving = active
	if not active:
		drive_input = Vector2.ZERO
		speed = 0.0
		velocity = Vector3.ZERO

func _drive(delta: float) -> void:
	var throttle := -drive_input.y
	var target_speed := throttle * max_speed
	var rate := acceleration if absf(target_speed) > absf(speed) else braking
	speed = move_toward(speed, target_speed, rate * delta)

	if absf(speed) > 0.5:
		var steering_factor := clampf(absf(speed) / 7.0, 0.25, 1.0)
		rotation.y -= drive_input.x * steering_speed * steering_factor * signf(speed) * delta

	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed

func _build_car() -> void:
	var body_mat := _material(Color(0.72, 0.22, 0.12), 0.32)
	var roof_mat := _material(Color(0.15, 0.28, 0.33), 0.3)
	var glass_mat := _material(Color(0.26, 0.50, 0.57), 0.24)
	var tire_mat := _material(Color(0.035, 0.04, 0.045), 0.9)
	var trim_mat := _material(Color(0.78, 0.78, 0.68), 0.35)

	_add_box(Vector3(0.0, 0.57, 0.0), Vector3(2.0, 0.48, 4.0), body_mat)
	_add_box(Vector3(0.0, 1.03, -0.18), Vector3(1.55, 0.60, 2.05), roof_mat)
	_add_box(Vector3(0.0, 1.05, -1.23), Vector3(1.40, 0.43, 0.05), glass_mat)
	_add_box(Vector3(0.0, 1.05, 0.91), Vector3(1.35, 0.42, 0.05), glass_mat)
	_add_box(Vector3(0.0, 0.64, -2.02), Vector3(1.72, 0.14, 0.12), trim_mat)
	_add_box(Vector3(0.0, 0.64, 2.02), Vector3(1.72, 0.14, 0.12), _material(Color(0.85, 0.16, 0.09), 0.35))

	for side in [-1.0, 1.0]:
		for axle in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.39
			wheel_mesh.bottom_radius = 0.39
			wheel_mesh.height = 0.28
			wheel.mesh = wheel_mesh
			wheel.material_override = tire_mat
			wheel.position = Vector3(side * 1.02, 0.38, axle)
			wheel.rotation.z = PI * 0.5
			add_child(wheel)

func _add_box(at: Vector3, size: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	add_child(instance)

func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
