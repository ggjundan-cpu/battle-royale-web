extends Node2D

const MAP_SIZE := Vector2(2200.0, 1400.0)

var safe_center := MAP_SIZE * 0.5
var safe_radius: float = 650.0
var building_rects: Array[Rect2] = [
	Rect2(230, 210, 220, 145), Rect2(610, 195, 180, 130),
	Rect2(1250, 220, 230, 150), Rect2(1770, 220, 210, 165),
	Rect2(350, 500, 190, 145), Rect2(840, 470, 220, 160),
	Rect2(1450, 500, 210, 160), Rect2(220, 930, 230, 155),
	Rect2(720, 1000, 190, 145), Rect2(1280, 950, 240, 150),
	Rect2(1770, 1000, 200, 150)
]

func _ready() -> void:
	name = "BattleMap"
	z_index = -10
	for rect in building_rects:
		var body := StaticBody2D.new()
		body.position = rect.position + rect.size * 0.5
		body.collision_layer = 1
		body.collision_mask = 0
		var collider := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		collider.shape = shape
		body.add_child(collider)
		add_child(body)

func set_zone(center: Vector2, radius: float) -> void:
	safe_center = center
	safe_radius = radius
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, MAP_SIZE), Color(0.20, 0.30, 0.23))
	for x in range(0, 2200, 100):
		for y in range(0, 1400, 100):
			if ((x / 100) + (y / 100)) % 2 == 0:
				draw_rect(Rect2(x, y, 100, 100), Color(0.22, 0.32, 0.24, 0.28))
	draw_rect(Rect2(0, 625, 2200, 150), Color(0.25, 0.27, 0.25))
	draw_rect(Rect2(1025, 0, 150, 1400), Color(0.25, 0.27, 0.25))
	for x in range(40, 2200, 90):
		draw_rect(Rect2(x, 697, 48, 5), Color(0.77, 0.71, 0.51, 0.75))
	for y in range(35, 1400, 90):
		draw_rect(Rect2(1097, y, 5, 48), Color(0.77, 0.71, 0.51, 0.75))
	_draw_buildings()
	_draw_cover()
	draw_circle(safe_center, safe_radius, Color(0.20, 0.65, 0.88, 0.055))
	draw_arc(safe_center, safe_radius, 0.0, TAU, 128, Color(0.35, 0.83, 1.0, 0.88), 5.0, true)
	draw_rect(Rect2(Vector2.ZERO, MAP_SIZE), Color(0.08, 0.13, 0.11, 0.25), false, 8.0)

func _draw_buildings() -> void:
	for index in range(building_rects.size()):
		var rect := building_rects[index]
		draw_rect(rect.grow(9.0), Color(0.10, 0.14, 0.12, 0.7))
		draw_rect(rect, Color(0.37, 0.39, 0.36))
		draw_rect(Rect2(rect.position + Vector2(11, 11), rect.size - Vector2(22, 22)), Color(0.29, 0.32, 0.30))
		draw_rect(Rect2(rect.position + Vector2(18, 18), Vector2(rect.size.x - 36, 10)), Color(0.52, 0.49, 0.39))
		for window_x in range(32, int(rect.size.x) - 25, 52):
			draw_rect(Rect2(rect.position + Vector2(window_x, rect.size.y - 26), Vector2(20, 10)), Color(0.13, 0.21, 0.23))

func _draw_cover() -> void:
	for index in range(24):
		var x := float((index * 173 + 71) % 2160 + 20)
		var y := float((index * 257 + 93) % 1360 + 20)
		if _near_building(Vector2(x, y)):
			continue
		draw_circle(Vector2(x + 5, y + 7), 24.0, Color(0.10, 0.17, 0.12, 0.55))
		draw_circle(Vector2(x, y), 22.0, Color(0.18, 0.34, 0.21))
		draw_circle(Vector2(x - 5, y - 5), 10.0, Color(0.25, 0.42, 0.27))

func _near_building(point: Vector2) -> bool:
	for rect in building_rects:
		if rect.grow(35.0).has_point(point):
			return true
	return false
