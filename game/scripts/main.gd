extends Node2D

var world: CityWorld
var player: Player
var joy: TouchJoystick

func _ready() -> void:
	world = CityWorld.new()
	add_child(world)
	player = Player.new()
	player.position = world.world_size() * 0.5 + Vector2(0, 45)
	add_child(player)
	var cam := Camera2D.new()
	cam.zoom = Vector2(0.85, 0.85)
	player.add_child(cam)
	joy = TouchJoystick.new()
	joy.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joy.position = Vector2(10, 720 - 240)
	add_child(joy)

func _process(_delta: float) -> void:
	player.set_input(joy.output)
