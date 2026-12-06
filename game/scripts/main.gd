extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player_3d.gd")
const VEHICLE_SCRIPT = preload("res://scripts/vehicle_controller.gd")
const WORLD_SCRIPT = preload("res://scripts/city_world.gd")
const CONTROLS_SCRIPT = preload("res://scripts/touch_controls_3d.gd")

var player: CharacterBody3D
var vehicle: CharacterBody3D
var camera: Camera3D
var controls: Control
var in_vehicle: bool = false
var camera_yaw: float = 0.0
var camera_pitch: float = 0.25
var status_timer: float = 0.0

func _ready() -> void:
	_setup_lighting()
	add_child(WORLD_SCRIPT.new())

	player = PLAYER_SCRIPT.new() as CharacterBody3D
	player.position = Vector3(0.0, 0.0, 10.0)
	add_child(player)

	vehicle = VEHICLE_SCRIPT.new() as CharacterBody3D
	vehicle.position = Vector3(4.0, 0.0, 5.5)
	add_child(vehicle)

	camera = Camera3D.new()
	camera.fov = 70.0
	camera.position = Vector3(0.0, 4.0, 9.0)
	add_child(camera)
	camera.make_current()

	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 5
	add_child(ui_layer)
	controls = CONTROLS_SCRIPT.new() as Control
	ui_layer.add_child(controls)
	controls.move_changed.connect(_on_move_changed)
	controls.look_changed.connect(_on_look_changed)
	controls.run_changed.connect(_on_run_changed)
	controls.interact_requested.connect(_on_interact)
	controls.set_mode(false, "Jelajahi kota, atau dekati coupe untuk mengemudi.")

func _process(delta: float) -> void:
	var focus: Node3D = vehicle if in_vehicle else player
	var distance := 11.0 if in_vehicle else 8.5
	var height := 4.0 + camera_pitch * 2.0
	var offset := Vector3(0.0, height, distance).rotated(Vector3.UP, camera_yaw)
	var desired_position := focus.global_position + offset
	camera.global_position = camera.global_position.lerp(desired_position, 1.0 - exp(-delta * 6.0))
	camera.look_at(focus.global_position + Vector3.UP * 1.0, Vector3.UP)
	if not in_vehicle:
		player.camera_yaw = camera_yaw
	if status_timer > 0.0:
		status_timer = maxf(0.0, status_timer - delta)
		if status_timer == 0.0:
			controls.set_mode(in_vehicle, "Jelajahi kota, atau dekati coupe untuk mengemudi.")

func _setup_lighting() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.57, 0.66, 0.72)
	environment.ambient_light_energy = 0.65
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	add_child(sun)

func _on_move_changed(value: Vector2) -> void:
	if in_vehicle:
		vehicle.set_drive_input(value)
	else:
		player.set_move_input(value)

func _on_look_changed(delta: Vector2) -> void:
	camera_yaw -= delta.x * 0.004
	camera_pitch = clampf(camera_pitch + delta.y * 0.0025, -0.1, 0.72)

func _on_run_changed(active: bool) -> void:
	if not in_vehicle:
		player.set_running(active)

func _on_interact() -> void:
	if in_vehicle:
		_exit_vehicle()
	elif player.global_position.distance_to(vehicle.global_position) <= 5.8:
		_enter_vehicle()
	else:
		_show_status("Coupe terlalu jauh. Dekati mobil untuk masuk.")

func _enter_vehicle() -> void:
	in_vehicle = true
	player.set_move_input(Vector2.ZERO)
	player.set_running(false)
	player.velocity = Vector3.ZERO
	player.visible = false
	player.set_physics_process(false)
	player.collision_layer = 0
	player.collision_mask = 0
	vehicle.set_driving(true)
	controls.set_mode(true, "Mengemudi: joystick kiri untuk gas, mundur, dan belok.")

func _exit_vehicle() -> void:
	in_vehicle = false
	vehicle.set_driving(false)
	player.global_position = vehicle.global_position + vehicle.global_transform.basis.x * 2.2
	player.visible = true
	player.set_physics_process(true)
	player.collision_layer = 1
	player.collision_mask = 1
	controls.set_mode(false, "Kamu keluar dari mobil. Dekati coupe untuk masuk lagi.")

func _show_status(message: String) -> void:
	status_timer = 2.5
	controls.set_status(message)
