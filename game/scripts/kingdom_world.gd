extends Node2D

const MAP_SIZE := Vector2(2200.0, 1400.0)

func _ready() -> void:
	name = "HutanKerajaan"
	z_index = -10
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, MAP_SIZE), Color(0.16, 0.27, 0.20))
	for x in range(0, 2200, 90):
		for y in range(0, 1400, 90):
			var tint := 0.025 if ((x / 90 + y / 90) % 2 == 0) else 0.0
			draw_rect(Rect2(x, y, 90, 90), Color(0.19 + tint, 0.31 + tint, 0.22 + tint, 0.62))
	_draw_road()
	_draw_castle()
	_draw_trees()
	draw_rect(Rect2(Vector2.ZERO, MAP_SIZE), Color(0.08, 0.12, 0.09, 0.45), false, 12.0)

func _draw_road() -> void:
	var road := PackedVector2Array([
		Vector2(-20, 755), Vector2(350, 725), Vector2(710, 760),
		Vector2(1080, 715), Vector2(1450, 750), Vector2(1840, 710), Vector2(2220, 740)
	])
	draw_polyline(road, Color(0.13, 0.17, 0.13), 132.0, true)
	draw_polyline(road, Color(0.46, 0.39, 0.28), 104.0, true)
	draw_polyline(road, Color(0.59, 0.49, 0.34, 0.42), 4.0, true)
	for x in range(75, 2200, 180):
		draw_circle(Vector2(x, 744), 3.0, Color(0.76, 0.67, 0.49, 0.45))

func _draw_castle() -> void:
	draw_rect(Rect2(165, 165, 360, 250), Color(0.12, 0.16, 0.15, 0.55))
	draw_rect(Rect2(190, 225, 310, 190), Color(0.53, 0.52, 0.44))
	draw_rect(Rect2(242, 180, 90, 235), Color(0.62, 0.59, 0.48))
	draw_rect(Rect2(360, 165, 88, 250), Color(0.62, 0.59, 0.48))
	draw_colored_polygon(PackedVector2Array([
		Vector2(232, 183), Vector2(287, 115), Vector2(342, 183)
	]), Color(0.46, 0.17, 0.15))
	draw_colored_polygon(PackedVector2Array([
		Vector2(350, 169), Vector2(404, 96), Vector2(458, 169)
	]), Color(0.46, 0.17, 0.15))
	draw_rect(Rect2(310, 315, 75, 100), Color(0.23, 0.20, 0.16))
	draw_circle(Vector2(349, 277), 24.0, Color(0.89, 0.73, 0.39))
	draw_line(Vector2(349, 252), Vector2(349, 302), Color(0.45, 0.30, 0.13), 3.0)

func _draw_trees() -> void:
	for index in range(52):
		var x := float((index * 317 + 79) % 2100 + 45)
		var y := float((index * 197 + 31) % 1320 + 40)
		if absf(y - 742.0) < 112.0 or Rect2(140, 70, 430, 390).has_point(Vector2(x, y)):
			continue
		var size := 20.0 + float(index % 5) * 4.0
		draw_circle(Vector2(x + 6, y + 15), size * 1.15, Color(0.07, 0.12, 0.08, 0.5))
		draw_rect(Rect2(x - 5, y - 2, 10, 28), Color(0.30, 0.21, 0.13))
		var leaf := Color(0.12, 0.27, 0.16) if index % 2 == 0 else Color(0.18, 0.34, 0.19)
		draw_circle(Vector2(x, y), size, leaf)
		draw_circle(Vector2(x - size * 0.3, y - size * 0.25), size * 0.58, leaf.lightened(0.12))
		draw_circle(Vector2(x + size * 0.31, y + size * 0.14), size * 0.46, leaf.darkened(0.08))
