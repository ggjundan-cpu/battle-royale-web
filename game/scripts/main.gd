extends Node2D

const WORLD_SCRIPT = preload("res://scripts/kingdom_world.gd")
const HERO_SCRIPT = preload("res://scripts/kingdom_hero.gd")
const BEAST_SCRIPT = preload("res://scripts/kingdom_beast.gd")
const UI_SCRIPT = preload("res://scripts/kingdom_ui.gd")

var hero: CharacterBody2D
var beast: CharacterBody2D
var controls: Control
var camera: Camera2D
var shake_time: float = 0.0
var shake_power: float = 0.0
var hitstop_active: bool = false
var floating_texts: Array[Dictionary] = []
var ended: bool = false

func _ready() -> void:
	var world: Node2D = WORLD_SCRIPT.new()
	add_child(world)
	hero = HERO_SCRIPT.new()
	hero.position = Vector2(620, 740)
	add_child(hero)
	beast = BEAST_SCRIPT.new()
	beast.position = Vector2(910, 740)
	beast.set_target(hero)
	add_child(beast)
	hero.attack_requested.connect(_on_attack)
	hero.health_changed.connect(_on_hero_health)
	hero.stamina_changed.connect(_on_hero_stamina)
	hero.potion_changed.connect(_on_potions)
	hero.weapon_changed.connect(_on_weapon)
	hero.defeated.connect(_on_hero_defeated)
	beast.player_hit.connect(_on_beast_hit)
	beast.damaged.connect(_on_beast_damaged)
	beast.defeated.connect(_on_beast_defeated)
	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 2200
	camera.limit_bottom = 1400
	hero.add_child(camera)
	camera.make_current()
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	controls = UI_SCRIPT.new()
	layer.add_child(controls)
	controls.move_changed.connect(hero.set_move_input)
	controls.run_changed.connect(hero.set_running)
	controls.attack_requested.connect(hero.attack)
	controls.dodge_requested.connect(hero.dodge)
	controls.potion_requested.connect(hero.use_potion)
	controls.weapon_swap_requested.connect(hero.swap_weapon)
	controls.restart_requested.connect(_restart)
	controls.set_health(hero.health, hero.max_health)
	controls.set_stamina(hero.stamina, hero.max_stamina)
	controls.set_beast_hp(beast.hp, beast.max_hp)
	controls.set_potions(hero.potions)
	controls.set_weapon(hero.weapon_names[hero.weapon_index])

func _process(delta: float) -> void:
	if shake_time > 0.0 and camera != null:
		shake_time = maxf(0.0, shake_time - delta)
		camera.offset = Vector2(randf_range(-shake_power, shake_power), randf_range(-shake_power, shake_power))
	else:
		camera.offset = Vector2.ZERO
	for index in range(floating_texts.size() - 1, -1, -1):
		var entry: Dictionary = floating_texts[index]
		entry["time"] = float(entry["time"]) - delta
		entry["position"] = entry["position"] + Vector2(0, -32.0 * delta)
		if float(entry["time"]) <= 0.0:
			floating_texts.remove_at(index)
		else:
			floating_texts[index] = entry
	queue_redraw()

func _on_attack(origin: Vector2, direction: Vector2, damage: int, reach: float) -> void:
	if ended or not is_instance_valid(beast) or beast.state == beast.State.DEAD:
		return
	var offset := beast.global_position - origin
	if offset.length() <= reach and absf(direction.angle_to(offset.normalized())) < 0.82:
		beast.take_hit(damage)
		shake_time = 0.12
		shake_power = 5.0
		_start_hitstop()

func _start_hitstop() -> void:
	if hitstop_active:
		return
	hitstop_active = true
	hero.set_physics_process(false)
	beast.set_physics_process(false)
	await get_tree().create_timer(0.055, true, false, true).timeout
	if is_instance_valid(hero):
		hero.set_physics_process(true)
	if is_instance_valid(beast) and beast.state != beast.State.DEAD:
		beast.set_physics_process(true)
	hitstop_active = false

func _on_beast_hit(amount: int, origin: Vector2) -> void:
	hero.take_damage(amount)
	_add_float_text(hero.global_position, "-%d" % amount, Color(1.0, 0.35, 0.25))
	shake_time = 0.18
	shake_power = 7.0

func _on_beast_damaged(position: Vector2, amount: int) -> void:
	_add_float_text(position, str(amount), Color(1.0, 0.88, 0.47))
	controls.set_beast_hp(beast.hp, beast.max_hp)

func _on_hero_health(value: float, maximum: float) -> void:
	controls.set_health(value, maximum)

func _on_hero_stamina(value: float, maximum: float) -> void:
	controls.set_stamina(value, maximum)

func _on_potions(count: int) -> void:
	if controls != null:
		controls.set_potions(count)

func _on_weapon(name: String) -> void:
	if controls != null:
		controls.set_weapon(name)

func _on_hero_defeated() -> void:
	ended = true
	controls.set_message("KESATRIA TUMBANG  •  Coba lagi dan hindari aba-aba merah.", true)

func _on_beast_defeated() -> void:
	ended = true
	controls.set_message("ASHMAW KALAH  •  Jalan kerajaan kembali aman!", true)

func _add_float_text(point: Vector2, text: String, color: Color) -> void:
	floating_texts.append({"position": point, "text": text, "color": color, "time": 0.8})

func _restart() -> void:
	get_tree().reload_current_scene()

func _draw() -> void:
	for entry in floating_texts:
		var point: Vector2 = entry["position"]
		var tint: Color = entry["color"]
		draw_string(ThemeDB.fallback_font, point, str(entry["text"]), HORIZONTAL_ALIGNMENT_CENTER, -1, 25, tint)
