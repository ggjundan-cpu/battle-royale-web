extends Node2D

const MAP_SIZE := Vector2(2100.0, 1320.0)

func _ready() -> void:
	name = "HutanHarlow"
	z_index = -10
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, MAP_SIZE), Color(0.16, 0.25, 0.19))
	for x in range(0, 2100, 84):
		for y in range(0, 1320, 84):
			var shade := 0.025 if ((x / 84 + y / 84) % 2 == 0) else 0.0
			draw_rect(Rect2(x, y, 84, 84), Color(0.20 + shade, 0.30 + shade, 0.22 + shade, 0.52))
	for index in range(34):
		var px := float((index * 317 + 91) % 1980 + 60)
		var py := float((index * 197 + 143) % 1190 + 60)
		if absf(py - 680.0) < 105.0:
			continue
		_draw_fern(Vector2(px, py), index)
	var trail := PackedVector2Array([
		Vector2(-20, 690), Vector2(270, 660), Vector2(580, 706),
		Vector2(900, 676), Vector2(1220, 710), Vector2(1570, 674),
		Vector2(1850, 704), Vector2(2120, 680)
	])
	draw_polyline(trail, Color(0.12, 0.17, 0.14), 112.0, true)
	draw_polyline(trail, Color(0.39, 0.34, 0.25), 90.0, true)
	draw_polyline(trail, Color(0.49, 0.42, 0.30, 0.48), 3.0, true)
	for index in range(24):
		var px := float((index * 271 + 47) % 2040 + 30)
		var py := float((index * 383 + 29) % 1260 + 30)
		if absf(py - 680.0) < 118.0 or absf(px - 1060.0) < 95.0:
			continue
		_draw_tree(Vector2(px, py), index)
	draw_rect(Rect2(Vector2.ZERO, MAP_SIZE), Color(0.08, 0.12, 0.09, 0.72), false, 14.0)
	draw_line(Vector2(0, 0), Vector2(MAP_SIZE.x, 0), Color(0.64, 0.57, 0.39, 0.55), 3.0)
	draw_line(Vector2(0, MAP_SIZE.y), MAP_SIZE, Color(0.64, 0.57, 0.39, 0.55), 3.0)

func _draw_tree(point: Vector2, variant: int) -> void:
	var size := 25.0 + float(variant % 4) * 4.0
	draw_ellipse(point + Vector2(8, 15), Vector2(size * 1.25, size * 0.68), Color(0.06, 0.11, 0.08, 0.48))
	draw_rect(Rect2(point.x - 5, point.y - 8, 10, 25), Color(0.30, 0.21, 0.14))
	var leaf := Color(0.13, 0.26, 0.17) if variant % 2 == 0 else Color(0.18, 0.31, 0.19)
	draw_circle(point, size, leaf)
	draw_circle(point + Vector2(-size * 0.34, -size * 0.23), size * 0.58, leaf.lightened(0.12))
	draw_circle(point + Vector2(size * 0.30, size * 0.18), size * 0.48, leaf.darkened(0.08))

func _draw_fern(point: Vector2, variant: int) -> void:
	var color := Color(0.28, 0.39, 0.24, 0.42)
	for frond in range(3):
		var start := point + Vector2(float(frond - 1) * 7.0, 5.0)
		var finish := start + Vector2(float(frond - 1) * 17.0, -18.0 - float(variant % 4) * 2.0)
		draw_line(start, finish, color, 2.0)
		for leaf in range(3):
			var t := float(leaf + 1) / 4.0
			var stem := start.lerp(finish, t)
			draw_line(stem, stem + Vector2(-8.0, -4.0), color, 2.0)
			draw_line(stem, stem + Vector2(8.0, -5.0), color, 2.0)

func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for step in range(25):
		var angle := TAU * float(step) / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)
