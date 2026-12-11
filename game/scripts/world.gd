class_name CityWorld
extends Node2D

# Kota prosedural: grid jalan, blok bangunan, trotoar.
const TILE := 160.0
const ROAD_W := 90.0
const GRID := 14  # 14x14 blok -> dunia 2240px persegi

var rng := RandomNumberGenerator.new()
var buildings: Array = []  # {rect, color, windows}

func _ready() -> void:
	rng.seed = 12345
	generate_city()

func world_size() -> float:
	return GRID * TILE

func generate_city() -> void:
	buildings.clear()
	for gx in GRID:
		for gy in GRID:
			var origin := Vector2(gx * TILE, gy * TILE)
			# Blok dalam (sisakan jalan di tepi)
			var pad := ROAD_W * 0.5 + 8.0
			var inner := Rect2(origin.x + pad, origin.y + pad, TILE - pad * 2.0, TILE - pad * 2.0)
			if inner.size.x < 20.0:
				continue
			# Bangunan besar 1x atau pecah jadi 2
			if rng.randf() < 0.4:
				_add_building(inner)
			else:
				var split_v := rng.randf() < 0.5
				var f := rng.randf_range(0.35, 0.65)
				if split_v:
					var a := Rect2(inner.position, Vector2(inner.size.x * f - 4, inner.size.y))
					var b := Rect2(inner.position.x + inner.size.x * f + 4, inner.position.y, inner.size.x * (1.0 - f) - 4, inner.size.y)
					_add_building(a)
					_add_building(b)
				else:
					var a2 := Rect2(inner.position, Vector2(inner.size.x, inner.size.y * f - 4))
					var b2 := Rect2(inner.position.x, inner.position.y + inner.size.y * f + 4, inner.size.x, inner.size.y * (1.0 - f) - 4)
					_add_building(a2)
					_add_building(b2)

func _add_building(r: Rect2) -> void:
	var palette := [Color("3a3f4b"), Color("4a3832"), Color("324a3e"), Color("413448"), Color("494138")]
	var col: Color = palette[rng.randi() % palette.size()]
	var wins: Array = []
	var step := 26.0
	var y := r.position.y + 10.0
	while y + 12.0 < r.end.y - 6.0:
		var x := r.position.x + 10.0
		while x + 12.0 < r.end.x - 6.0:
			if rng.randf() < 0.7:
				wins.append(Vector2(x, y))
			x += step
		y += step
	buildings.append({"rect": r, "color": col, "windows": wins})

func _draw() -> void:
	# Tanah
	draw_rect(Rect2(0, 0, world_size(), world_size()), Color("2b2f36"))
	# Jalan
	for i in GRID + 1:
		var p := i * TILE - ROAD_W * 0.5
		draw_rect(Rect2(0, p, world_size(), ROAD_W), Color("26262b"))
		draw_rect(Rect2(p, 0, ROAD_W, world_size()), Color("26262b"))
	# Garis tengah jalan (putus-putus kuning)
	var dash := 30.0
	var gap := 26.0
	for i in GRID + 1:
		var c := i * TILE
		var d := 0.0
		while d < world_size():
			draw_rect(Rect2(c - 2.0, d, 4.0, dash), Color("c9a13b"))
			draw_rect(Rect2(d, c - 2.0, dash, 4.0), Color("c9a13b"))
			d += dash + gap
	# Trotoar (garis terang di tepi blok)
	for gx in GRID:
		for gy in GRID:
			var o := Vector2(gx * TILE, gy * TILE)
			var pad := ROAD_W * 0.5
			draw_rect(Rect2(o.x + pad, o.y + pad, TILE - ROAD_W, TILE - ROAD_W), Color("4c5158"), false, 3.0)
	# Bangunan + jendela
	for b in buildings:
		var r: Rect2 = b["rect"]
		draw_rect(r.grow(3.0), Color("1a1d22"))
		draw_rect(r, b["color"])
		for w in b["windows"]:
			var lit := Color("f2d98a") if rng.randf() < 0.35 else Color("1e2229")
			draw_rect(Rect2(w.x, w.y, 12.0, 12.0), lit)

func is_on_road(pos: Vector2) -> bool:
	var fx := fposmod(pos.x, TILE)
	var fy := fposmod(pos.y, TILE)
	var half := ROAD_W * 0.5
	return fx < half or fx > TILE - half or fy < half or fy > TILE - half
