extends Node2D

const WORLD_SCRIPT = preload("res://scripts/battle_world.gd")
const PLAYER_SCRIPT = preload("res://scripts/battle_player.gd")
const BOT_SCRIPT = preload("res://scripts/battle_bot.gd")
const CONTROLS_SCRIPT = preload("res://scripts/battle_controls.gd")

var world
var player
var controls
var bots: Array = []
var zone_radius: float = 650.0
var zone_clock: float = 90.0
var zone_damage_clock: float = 1.0
var hud_clock: float = 0.0

func _ready() -> void:
	world = WORLD_SCRIPT.new()
	add_child(world)
	player = PLAYER_SCRIPT.new()
	player.position = Vector2(1100, 700)
	add_child(player)
	player.fire_requested.connect(_on_player_fire)
	player.health_changed.connect(_on_health_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	player.ammo_changed.connect(_on_ammo_changed)
	player.defeated.connect(_on_player_defeated)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 2200
	camera.limit_bottom = 1400
	player.add_child(camera)
	camera.make_current()
	var spawn_points: Array[Vector2] = [
		Vector2(700, 430), Vector2(1510, 420), Vector2(1650, 850),
		Vector2(620, 880), Vector2(1120, 370), Vector2(1050, 1110),
		Vector2(350, 720), Vector2(1850, 650)
	]
	for index in range(spawn_points.size()):
		var bot = BOT_SCRIPT.new()
		bot.position = spawn_points[index]
		bot.set_target(player, index)
		bot.shot_requested.connect(_on_bot_shot)
		bot.died.connect(_on_bot_died)
		add_child(bot)
		bots.append(bot)
	world.set_zone(Vector2(1100, 700), zone_radius)
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	controls = CONTROLS_SCRIPT.new()
	layer.add_child(controls)
	controls.move_changed.connect(player.set_move_input)
	controls.aim_changed.connect(_on_aim_changed)
	controls.fire_changed.connect(player.set_firing)
	controls.sprint_changed.connect(player.set_sprinting)
	controls.reload_requested.connect(player.request_reload)
	controls.medkit_requested.connect(player.use_medkit)
	_refresh_hud()
	controls.set_message("Loot, cari perlindungan, lalu bertahan di zona aman.")

func _process(delta: float) -> void:
	zone_clock -= delta
	if zone_clock <= 0.0:
		zone_radius = maxf(250.0, zone_radius - 95.0)
		zone_clock = 22.0
		world.set_zone(Vector2(1100, 700), zone_radius)
		controls.set_message("ZONA MENYEMPIT  •  segera bergerak ke dalam lingkaran.")
	zone_damage_clock -= delta
	if zone_damage_clock <= 0.0:
		zone_damage_clock = 1.0
		if player != null and not player.is_dead and player.global_position.distance_to(Vector2(1100, 700)) > zone_radius:
			player.take_damage(6.0)
	hud_clock -= delta
	if hud_clock <= 0.0:
		hud_clock = 0.4
		_refresh_hud()

func _on_aim_changed(delta: Vector2) -> void:
	var direction := player.aim_direction.rotated(delta.x * 0.008)
	player.set_aim_direction(direction)

func _on_player_fire(origin: Vector2, direction: Vector2) -> void:
	var best_target
	var best_distance := 500.0
	for bot in bots:
		if not is_instance_valid(bot) or bot.is_dead:
			continue
		var offset: Vector2 = bot.global_position - origin
		var distance := offset.length()
		if distance < best_distance and distance > 0.01 and absf(direction.angle_to(offset / distance)) < 0.20:
			best_target = bot
			best_distance = distance
	if best_target != null:
		best_target.take_damage(34.0)

func _on_bot_shot(origin: Vector2) -> void:
	if player != null and not player.is_dead and origin.distance_to(player.global_position) < 470.0:
		player.take_damage(8.0)

func _on_bot_died() -> void:
	controls.set_message("MUSUH TERSINGKIR  •  terus bergerak.")
	if _alive_count() == 1:
		controls.set_message("BOOYAH! Kamu bertahan paling akhir.")

func _on_player_defeated() -> void:
	controls.set_message("KAMU TERSINGKIR  •  hasilkan damage dan coba lagi.")

func _on_health_changed(value: float, maximum: float) -> void:
	if controls != null:
		controls.set_health(value, maximum)

func _on_stamina_changed(value: float, maximum: float) -> void:
	if controls != null:
		controls.set_stamina(value, maximum)

func _on_ammo_changed(loaded: int, reserve: int) -> void:
	if controls != null:
		controls.set_ammo(loaded, reserve)

func _alive_count() -> int:
	var total := 0 if player != null and player.is_dead else 1
	for bot in bots:
		if is_instance_valid(bot) and not bot.is_dead:
			total += 1
	return total

func _refresh_hud() -> void:
	if controls == null:
		return
	var remaining := maxi(0, ceili(zone_clock))
	controls.set_status(_alive_count(), "ZONA %02d:%02d" % [remaining / 60, remaining % 60])
