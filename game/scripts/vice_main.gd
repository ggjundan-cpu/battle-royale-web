extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/vice_player.gd")
const WORLD_SCRIPT = preload("res://scripts/vice_world.gd")
const CONTROLS_SCRIPT = preload("res://scripts/vice_controls.gd")

var player: CharacterBody3D
var controls: Control
var camera_pivot: Node3D
var camera_yaw: float = 0.0
var camera_pitch: float = -0.12

func _ready() -> void:
	_setup_lighting()
	var world: Node3D = WORLD_SCRIPT.new()
	add_child(world)
	player = PLAYER_SCRIPT.new()
	player.position = Vector3(0.0, 0.15, 12.0)
	add_child(player)
	camera_pivot = Node3D.new()
	camera_pivot.name = "FollowCameraPivot"
	add_child(camera_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 6.2
	arm.margin = 0.25
	arm.collision_mask = 1
	camera_pivot.add_child(arm)
	var camera := Camera3D.new()
	camera.fov = 70.0
	arm.add_child(camera)
	camera.make_current()
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	controls = CONTROLS_SCRIPT.new()
	layer.add_child(controls)
	controls.move_changed.connect(player.set_move_input)
	controls.look_changed.connect(_on_look_changed)
	controls.run_changed.connect(player.set_running)
	controls.jump_requested.connect(player.request_jump)
	player.health_changed.connect(controls.set_health)
	player.stamina_changed.connect(controls.set_stamina)
	controls.set_health(player.health, player.max_health)
	controls.set_stamina(player.stamina, player.max_stamina)
	_update_camera()

func _process(_delta: float) -> void:
	_update_camera()

func _on_look_changed(delta: Vector2) -> void:
	camera_yaw -= delta.x * 0.006
	camera_pitch = clampf(camera_pitch - delta.y * 0.004, -0.65, 0.2)
	player.camera_yaw = camera_yaw

func _update_camera() -> void:
	if player == null or camera_pivot == null:
		return
	camera_pivot.global_position = player.global_position + Vector3(0.0, 1.45, 0.0)
	camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0.0)

func _setup_lighting() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.22, 0.39, 0.48)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.64, 0.71, 0.75)
	environment.ambient_light_energy = 0.75
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)
	var sunlight := DirectionalLight3D.new()
	sunlight.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sunlight.light_color = Color(1.0, 0.84, 0.66)
	sunlight.light_energy = 1.25
	sunlight.shadow_enabled = true
	add_child(sunlight)
