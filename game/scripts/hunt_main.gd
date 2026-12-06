extends Node2D

const WORLD_SCRIPT = preload("res://scripts/hunt_world.gd")
const PLAYER_SCRIPT = preload("res://scripts/hunt_player.gd")
const CONTROLS_SCRIPT = preload("res://scripts/hunt_controls.gd")

var player: CharacterBody2D
var controls: Control

func _ready() -> void:
	var world := WORLD_SCRIPT.new()
	add_child(world)
	player = PLAYER_SCRIPT.new()
	player.position = Vector2(1060, 680)
	add_child(player)
	player.health_changed.connect(_on_health_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 2100
	camera.limit_bottom = 1320
	player.add_child(camera)
	camera.make_current()
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	controls = CONTROLS_SCRIPT.new()
	layer.add_child(controls)
	controls.move_changed.connect(player.set_move_input)
	controls.run_changed.connect(player.set_running)
	controls.set_health(player.health, player.max_health)
	controls.set_stamina(player.stamina, player.max_stamina)

func _on_health_changed(value: float, maximum: float) -> void:
	if controls != null:
		controls.set_health(value, maximum)

func _on_stamina_changed(value: float, maximum: float) -> void:
	if controls != null:
		controls.set_stamina(value, maximum)
