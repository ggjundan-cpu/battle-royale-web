extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player_3d.gd")
const WORLD_SCRIPT = preload("res://scripts/city_world.gd")
const NPC_SCRIPT = preload("res://scripts/story_npc.gd")
const WRAITH_SCRIPT = preload("res://scripts/ashen_wraith.gd")
const CONTROLS_SCRIPT = preload("res://scripts/touch_controls_3d.gd")

var player: CharacterBody3D
var npc: Node3D
var wraith: CharacterBody3D
var camera: Camera3D
var controls: Control
var camera_yaw: float = 0.0
var camera_pitch: float = 0.24
var quest_stage: int = 0
var message_timer: float = 0.0
var hitstop_timer: float = 0.0
var story_finished: bool = false

func _ready() -> void:
	_setup_lighting()
	add_child(WORLD_SCRIPT.new())
	player = PLAYER_SCRIPT.new() as CharacterBody3D
	player.position = Vector3(0.0, 0.0, 9.0)
	add_child(player)
	player.health_changed.connect(_on_health_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	player.defeated.connect(_on_player_defeated)
	npc = NPC_SCRIPT.new() as Node3D
	npc.position = Vector3(3.0, 0.0, 1.0)
	add_child(npc)
	camera = Camera3D.new()
	camera.fov = 68.0
	add_child(camera)
	camera.make_current()
	var ui := CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	controls = CONTROLS_SCRIPT.new() as Control
	ui.add_child(controls)
	controls.move_changed.connect(_on_move_changed)
	controls.look_changed.connect(_on_look_changed)
	controls.run_changed.connect(_on_run_changed)
	controls.attack_requested.connect(_on_attack)
	controls.dodge_requested.connect(_on_dodge)
	controls.interact_requested.connect(_on_interact)
	controls.set_quest("CERITA  •  Temui Kapten Elowen di dekat gerbang.")
	controls.set_message("Aurenthal: jalan batu menuju gerbang lama.")
	_on_health_changed(player.health, player.max_health)
	_on_stamina_changed(player.stamina, player.max_stamina)

func _process(delta: float) -> void:
	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - delta)
		Engine.time_scale = 0.12 if hitstop_timer > 0.0 else 1.0
	if player != null:
		var focus := player.global_position
		var distance := 8.5
		var height := 4.2 + camera_pitch * 2.0
		var offset := Vector3(0.0, height, distance).rotated(Vector3.UP, camera_yaw)
		camera.global_position = camera.global_position.lerp(focus + offset, 1.0 - exp(-delta * 6.0))
		camera.look_at(focus + Vector3.UP * 1.0, Vector3.UP)
		player.camera_yaw = camera_yaw
		if quest_stage == 1 and player.global_position.distance_to(Vector3(0.0, 0.0, -18.0)) < 7.0:
			_start_wraith_encounter()
	if message_timer > 0.0:
		message_timer = maxf(0.0, message_timer - delta)
		if message_timer == 0.0:
			controls.set_message("Jelajahi, bicara dengan warga, dan ikuti penanda cerita.")

func _start_wraith_encounter() -> void:
	quest_stage = 2
	wraith = WRAITH_SCRIPT.new() as CharacterBody3D
	wraith.position = Vector3(0.0, 0.0, -12.0)
	add_child(wraith)
	wraith.set_target(player)
	wraith.died.connect(_on_wraith_died)
	controls.set_quest("MISI  •  Kalahkan arwah yang menjaga reruntuhan.")
	_show_message("Reruntuhan berdenyut. Sesuatu terbangun di balik batu.")

func _on_interact() -> void:
	if player.is_defeated:
		player.is_defeated = false
		player.health = player.max_health
		player.global_position = Vector3(3.0, 0.0, 1.0)
		_on_health_changed(player.health, player.max_health)
		_show_message("Elowen menolongmu. Kembali ke perjalanan.")
		return
	if player.global_position.distance_to(npc.global_position) > 4.5:
		_show_message("Belum ada yang bisa dijangkau. Dekati Kapten Elowen.")
		return
	if quest_stage == 0:
		quest_stage = 1
		controls.set_quest("MISI  •  Selidiki reruntuhan di utara.")
		_show_message("Elowen: Raja Aldric tewas, tetapi mahkotanya berbisik dari reruntuhan.")
	elif quest_stage == 3:
		quest_stage = 4
		story_finished = true
		controls.set_quest("BAB I SELESAI  •  Jejak mahkota mengarah ke utara.")
		_show_message("Elowen: Pecahan ini bukti pengkhianatan. Perjalananmu baru dimulai.")
	elif story_finished:
		_show_message("Elowen: Tiga faksi memburu pecahan mahkota. Pilih sekutumu dengan bijak.")
	else:
		_show_message("Elowen: Ikuti jalan batu ke reruntuhan di utara.")
func _on_wraith_died() -> void:
	quest_stage = 3
	controls.set_quest("MISI  •  Kembali ke Elowen membawa pecahan mahkota.")
	_show_message("Arwah lenyap. Sebuah pecahan mahkota jatuh di antara batu.")

func _on_attack() -> void:
	if player.is_defeated:
		return
	player.request_attack()
	if wraith != null and is_instance_valid(wraith):
		if player.global_position.distance_to(wraith.global_position) < 3.2:
			hitstop_timer = 0.09
			_shake_camera()

func _on_dodge() -> void:
	player.request_dodge()

func _on_move_changed(value: Vector2) -> void:
	player.set_move_input(value)

func _on_look_changed(delta: Vector2) -> void:
	camera_yaw -= delta.x * 0.004
	camera_pitch = clampf(camera_pitch + delta.y * 0.0025, -0.05, 0.70)

func _on_run_changed(active: bool) -> void:
	player.set_running(active)

func _on_health_changed(value: float, maximum: float) -> void:
	if controls != null:
		controls.set_health(value, maximum)

func _on_stamina_changed(value: float, maximum: float) -> void:
	if controls != null:
		controls.set_stamina(value, maximum)

func _on_player_defeated() -> void:
	controls.set_quest("KALAH  •  Tekan BICARA untuk bangkit di dekat Elowen.")
	_show_message("Perjalanan belum berakhir. Elowen menunggumu di gerbang.")

func _show_message(text: String) -> void:
	controls.set_message(text)
	message_timer = 5.0

func _shake_camera() -> void:
	var original := camera.position
	camera.position = original + Vector3(0.08, 0.0, 0.0)
	var tween := create_tween()
	tween.tween_property(camera, "position", original, 0.08)

func _setup_lighting() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.54, 0.60, 0.66)
	environment.ambient_light_energy = 0.72
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -31.0, 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)
