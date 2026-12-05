extends Node2D

const TACTICS: Array[String] = ["POWER", "SPEED", "TECHNIQUE"]

var elapsed: float = 0.0
var boss_hp: float = 100.0
var team_hp: float = 100.0
var bond: float = 0.0
var items_left: int = 2
var tactic_index: int = 0
var active_monster: int = 0
var boss_tactic_index: int = 1
var battle_over: bool = false
var escaped: bool = false
var message: String = "Naga salju menghadang! Pilih aksi."
var shake_left: float = 0.0
var damage_popups: Array[Dictionary] = []
var tactic_button: Button
var items_button: Button

func _ready() -> void:
	_build_ui()
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	if shake_left > 0.0:
		shake_left = maxf(0.0, shake_left - delta)
		var strength: float = shake_left / 0.18
		position = Vector2(randf_range(-5.0, 5.0), randf_range(-3.0, 3.0)) * strength
	else:
		position = Vector2.ZERO
	for i in range(damage_popups.size() - 1, -1, -1):
		var popup: Dictionary = damage_popups[i]
		popup["life"] = float(popup["life"]) - delta
		popup["pos"] = Vector2(popup["pos"]) + Vector2(0.0, -38.0 * delta)
		damage_popups[i] = popup
		if float(popup["life"]) <= 0.0:
			damage_popups.remove_at(i)
	queue_redraw()

func _draw() -> void:
	_draw_background()
	_draw_boss()
	_draw_monster(Vector2(245.0, 520.0), Color(0.24, 0.78, 0.86), 0)
	_draw_monster(Vector2(410.0, 535.0), Color(0.91, 0.64, 0.31), 1)
	_draw_hud()
	_draw_popups()

func _draw_background() -> void:
	draw_rect(Rect2(0.0, 0.0, 1280.0, 720.0), Color(0.40, 0.69, 0.82))
	draw_rect(Rect2(0.0, 260.0, 1280.0, 460.0), Color(0.77, 0.87, 0.88))
	draw_polygon(PackedVector2Array([
		Vector2(-40.0, 395.0), Vector2(145.0, 195.0), Vector2(310.0, 390.0),
		Vector2(480.0, 180.0), Vector2(670.0, 405.0), Vector2(835.0, 210.0),
		Vector2(1050.0, 410.0), Vector2(1240.0, 230.0), Vector2(1330.0, 400.0)
	]), Color(0.72, 0.83, 0.87))
	draw_polygon(PackedVector2Array([
		Vector2(-50.0, 445.0), Vector2(160.0, 300.0), Vector2(340.0, 450.0),
		Vector2(580.0, 275.0), Vector2(790.0, 455.0), Vector2(1010.0, 305.0),
		Vector2(1290.0, 460.0)
	]), Color(0.86, 0.92, 0.91))
	draw_polygon(PackedVector2Array([
		Vector2(0.0, 560.0), Vector2(210.0, 490.0), Vector2(460.0, 565.0),
		Vector2(730.0, 475.0), Vector2(970.0, 560.0), Vector2(1280.0, 480.0),
		Vector2(1280.0, 720.0), Vector2(0.0, 720.0)
	]), Color(0.91, 0.95, 0.93))
	for i in range(24):
		var x: float = fposmod(float(i) * 113.0 + elapsed * (12.0 + float(i % 3) * 5.0), 1320.0) - 20.0
		var y: float = 80.0 + float((i * 71) % 450) + sin(elapsed + float(i)) * 8.0
		draw_circle(Vector2(x, y), 2.0 + float(i % 2), Color(0.96, 0.99, 1.0, 0.75))
	draw_line(Vector2(0.0, 588.0), Vector2(1280.0, 588.0), Color(0.71, 0.83, 0.84), 3.0)

func _draw_boss() -> void:
	var flap: float = sin(elapsed * 3.1) * 0.22
	draw_set_transform(Vector2(860.0, 224.0), flap - 0.30, Vector2.ONE)
	draw_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(-62.0, -86.0), Vector2(-194.0, -149.0),
		Vector2(-164.0, -64.0), Vector2(-240.0, -104.0), Vector2(-178.0, 6.0),
		Vector2(-86.0, 58.0)
	]), Color(0.20, 0.37, 0.54))
	draw_line(Vector2(-5.0, 0.0), Vector2(-175.0, -82.0), Color(0.54, 0.72, 0.78), 5.0)
	draw_set_transform(Vector2(1015.0, 210.0), -flap - 0.16, Vector2.ONE)
	draw_polygon(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(60.0, -85.0), Vector2(198.0, -147.0),
		Vector2(164.0, -60.0), Vector2(245.0, -96.0), Vector2(178.0, 18.0),
		Vector2(83.0, 64.0)
	]), Color(0.24, 0.42, 0.58))
	draw_line(Vector2(4.0, 0.0), Vector2(178.0, -78.0), Color(0.58, 0.75, 0.80), 5.0)
	draw_set_transform(Vector2(920.0, 260.0), 0.0, Vector2.ONE)
	draw_polygon(PackedVector2Array([
		Vector2(-65.0, 28.0), Vector2(-212.0, 76.0), Vector2(-270.0, 128.0),
		Vector2(-170.0, 112.0), Vector2(-82.0, 86.0)
	]), Color(0.20, 0.36, 0.52))
	draw_circle(Vector2(0.0, 55.0 + sin(elapsed * 2.2) * 3.0), 112.0, Color(0.25, 0.43, 0.59))
	draw_polygon(PackedVector2Array([
		Vector2(22.0, 4.0), Vector2(105.0, -82.0), Vector2(194.0, -107.0),
		Vector2(177.0, -51.0), Vector2(131.0, -19.0), Vector2(74.0, 83.0)
	]), Color(0.27, 0.46, 0.62))
	draw_circle(Vector2(171.0, -93.0), 53.0, Color(0.29, 0.49, 0.64))
	draw_polygon(PackedVector2Array([
		Vector2(185.0, -68.0), Vector2(254.0, -40.0), Vector2(205.0, -25.0)
	]), Color(0.18, 0.32, 0.47))
	draw_polygon(PackedVector2Array([
		Vector2(143.0, -128.0), Vector2(124.0, -178.0), Vector2(169.0, -137.0),
		Vector2(187.0, -177.0), Vector2(191.0, -126.0)
	]), Color(0.20, 0.34, 0.49))
	draw_circle(Vector2(190.0, -103.0), 8.0, Color(1.0, 0.76, 0.25))
	draw_circle(Vector2(193.0, -103.0), 3.5, Color(0.11, 0.16, 0.22))
	for i in range(5):
		var sx: float = -72.0 + float(i) * 33.0
		var sy: float = -20.0 - float(i % 2) * 11.0
		draw_polygon(PackedVector2Array([
			Vector2(sx - 10.0, sy + 15.0), Vector2(sx, sy - 25.0),
			Vector2(sx + 14.0, sy + 13.0)
		]), Color(0.72, 0.87, 0.88))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
func _build_ui() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var root: Control = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	fight_button = _make_button("FIGHT", Vector2(-160.0, -150.0), Vector2(145.0, 72.0), Color(0.76, 0.27, 0.24))
	fight_button.add_theme_font_size_override("font_size", 23)
	fight_button.pressed.connect(_on_fight_pressed)

	items_button = _make_button("ITEMS  2", Vector2(-275.0, -180.0), Vector2(105.0, 54.0), Color(0.19, 0.46, 0.61))
	items_button.pressed.connect(_on_items_pressed)

	var switch_button: Button = _make_button("SWITCH", Vector2(-275.0, -112.0), Vector2(105.0, 54.0), Color(0.31, 0.45, 0.58))
	switch_button.pressed.connect(_on_switch_pressed)

	var flee_button: Button = _make_button("FLEE", Vector2(-158.0, -220.0), Vector2(105.0, 48.0), Color(0.34, 0.39, 0.48))
	flee_button.pressed.connect(_on_flee_pressed)

	tactic_button = _make_button("TACTIC: POWER", Vector2(-275.0, -270.0), Vector2(220.0, 40.0), Color(0.22, 0.36, 0.48))
	tactic_button.add_theme_font_size_override("font_size", 16)
	tactic_button.pressed.connect(_on_tactic_pressed)

func _draw_monster(origin: Vector2, fur: Color, index: int) -> void:
	var bob: float = sin(elapsed * 3.0 + float(index)) * 5.0
	var flap: float = sin(elapsed * 5.0 + float(index)) * 0.30
	draw_set_transform(origin + Vector2(0.0, bob), 0.0, Vector2.ONE)
	draw_polygon(PackedVector2Array([
		Vector2(-35.0, 20.0), Vector2(-105.0, 45.0), Vector2(-147.0, 28.0),
		Vector2(-105.0, 12.0), Vector2(-56.0, -8.0)
	]), fur.darkened(0.15))
	draw_set_transform(origin + Vector2(-23.0, -3.0), flap, Vector2.ONE)
	draw_polygon(PackedVector2Array([
		Vector2(0.0, 4.0), Vector2(-48.0, -75.0), Vector2(-82.0, -92.0),
		Vector2(-68.0, -30.0), Vector2(-99.0, -55.0), Vector2(-60.0, 21.0)
	]), fur.lightened(0.13))
	draw_set_transform(origin + Vector2(21.0, -4.0), -flap, Vector2.ONE)
	draw_polygon(PackedVector2Array([
		Vector2(0.0, 3.0), Vector2(44.0, -72.0), Vector2(80.0, -87.0),
		Vector2(67.0, -28.0), Vector2(96.0, -50.0), Vector2(58.0, 22.0)
	]), fur.darkened(0.08))
	draw_set_transform(origin + Vector2(0.0, bob), 0.0, Vector2.ONE)
	draw_circle(Vector2(0.0, 28.0), 51.0, fur)
	draw_set_transform(origin + Vector2(12.0, 43.0 + bob), 0.0, Vector2(27.0, 31.0))
	draw_circle(Vector2.ZERO, 1.0, fur.lightened(0.20))
	draw_set_transform(origin + Vector2(0.0, bob), 0.0, Vector2.ONE)
	draw_circle(Vector2(36.0, -19.0), 34.0, fur.lightened(0.08))
	draw_polygon(PackedVector2Array([
		Vector2(53.0, -1.0), Vector2(84.0, 9.0), Vector2(55.0, 17.0)
	]), fur.darkened(0.12))
	draw_polygon(PackedVector2Array([
		Vector2(16.0, -43.0), Vector2(8.0, -71.0), Vector2(35.0, -46.0),
		Vector2(47.0, -68.0), Vector2(51.0, -39.0)
	]), fur.darkened(0.12))
	draw_circle(Vector2(48.0, -25.0), 7.0, Color(1.0, 0.94, 0.68))
	draw_circle(Vector2(50.0, -25.0), 3.0, Color(0.12, 0.18, 0.22))
	for i in range(4):
		var sx: float = -28.0 + float(i) * 19.0
		draw_polygon(PackedVector2Array([
			Vector2(sx - 8.0, -7.0), Vector2(sx, -29.0),
			Vector2(sx + 10.0, -7.0)
		]), fur.lightened(0.30))
	draw_line(Vector2(-18.0, 72.0), Vector2(-20.0, 87.0), fur.darkened(0.35), 5.0)
	draw_line(Vector2(26.0, 72.0), Vector2(25.0, 87.0), fur.darkened(0.35), 5.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_hud() -> void:
	var font: Font = ThemeDB.fallback_font
	draw_rect(Rect2(386.0, 24.0, 508.0, 78.0), Color(0.07, 0.14, 0.22, 0.82), true, 12.0)
	draw_string(font, Vector2(410.0, 51.0), "GLACIER WYRM  ·  BOSS", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.91, 0.96, 1.0))
	draw_rect(Rect2(410.0, 63.0, 460.0, 18.0), Color(0.10, 0.16, 0.21), true, 7.0)
	draw_rect(Rect2(410.0, 63.0, 460.0 * clampf(boss_hp / 100.0, 0.0, 1.0), 18.0), Color(0.91, 0.34, 0.39), true, 7.0)
	draw_string(font, Vector2(28.0, 44.0), "POWER > SPEED > TECHNIQUE > POWER", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.12, 0.25, 0.35))
	draw_rect(Rect2(24.0, 610.0, 354.0, 84.0), Color(0.07, 0.14, 0.22, 0.84), true, 12.0)
	draw_string(font, Vector2(42.0, 637.0), "TIM  ·  2 TERIKAT", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.91, 0.96, 1.0))
	draw_rect(Rect2(42.0, 650.0, 220.0, 14.0), Color(0.10, 0.16, 0.21), true, 6.0)
	draw_rect(Rect2(42.0, 650.0, 220.0 * clampf(team_hp / 100.0, 0.0, 1.0), 14.0), Color(0.28, 0.82, 0.59), true, 6.0)
	draw_string(font, Vector2(278.0, 664.0), "BOND  " + str(int(bond)) + "%", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.69, 0.91, 1.0))
	draw_string(font, Vector2(460.0, 634.0), message, HORIZONTAL_ALIGNMENT_CENTER, 500.0, 20, Color(0.12, 0.25, 0.35))

func _draw_popups() -> void:
	var font: Font = ThemeDB.fallback_font
	for popup in damage_popups:
		var alpha: float = clampf(float(popup["life"]) / 0.9, 0.0, 1.0)
		draw_string(font, popup["pos"], str(popup["text"]), HORIZONTAL_ALIGNMENT_CENTER, -1, 28, Color(1.0, 0.88, 0.48, alpha))
func _make_button(label: String, offset: Vector2, button_size: Vector2, tint: Color) -> Button:
	var button: Button = Button.new()
	button.text = label
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_top = offset.y
	button.offset_right = offset.x + button_size.x
	button.offset_bottom = offset.y + button_size.y
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = tint
	style.set_corner_radius_all(16)
	style.set_border_width_all(2)
	style.border_color = Color(0.83, 0.93, 1.0, 0.75)
	button.add_theme_stylebox_override("normal", style)
	var pressed_style: StyleBoxFlat = style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = tint.darkened(0.22)
	button.add_theme_stylebox_override("pressed", pressed_style)
	return button

func _on_tactic_pressed() -> void:
	if battle_over:
		return
	tactic_index = (tactic_index + 1) % TACTICS.size()
	tactic_button.text = "TACTIC: " + TACTICS[tactic_index]
	message = "Taktik tim: " + TACTICS[tactic_index]
	queue_redraw()

func _on_fight_pressed() -> void:
	if battle_over:
		return
	var has_advantage: bool = (tactic_index + 1) % TACTICS.size() == boss_tactic_index
	var is_disadvantage: bool = (boss_tactic_index + 1) % TACTICS.size() == tactic_index
	var damage: float = 18.0
	if has_advantage:
		damage += 12.0
	elif is_disadvantage:
		damage -= 5.0
	boss_hp = maxf(0.0, boss_hp - damage)
	bond = minf(100.0, bond + 12.0)
	_add_popup("-" + str(int(damage)), Vector2(1070.0, 300.0))
	if boss_hp <= 0.0:
		battle_over = true
		message = "Naga kalah! Ikatan kalian menang."
		queue_redraw()
		return
	var counter_damage: float = 8.0 if has_advantage else 12.0
	team_hp = maxf(0.0, team_hp - counter_damage)
	_add_popup("-" + str(int(counter_damage)), Vector2(282.0, 486.0))
	if team_hp <= 0.0:
		battle_over = true
		message = "Tim tumbang. Pertarungan selesai."
	else:
		message = TACTICS[tactic_index] + " menyerang! Boss membalas."
	boss_tactic_index = (boss_tactic_index + 1) % TACTICS.size()
	queue_redraw()

func _on_items_pressed() -> void:
	if battle_over:
		return
	if items_left <= 0:
		message = "Item pemulih habis."
		queue_redraw()
		return
	items_left -= 1
	team_hp = minf(100.0, team_hp + 28.0)
	items_button.text = "ITEMS  " + str(items_left)
	bond = minf(100.0, bond + 5.0)
	message = "Tim pulih dengan ramuan salju."
	queue_redraw()

func _on_switch_pressed() -> void:
	if battle_over:
		return
	active_monster = 1 - active_monster
	message = "Monster aktif berganti: " + ("Frostling" if active_monster == 0 else "Cindercub")
	queue_redraw()

func _on_flee_pressed() -> void:
	if battle_over:
		return
	battle_over = true
	escaped = true
	message = "Tim mundur dengan selamat."
	queue_redraw()

func _add_popup(label: String, at: Vector2) -> void:
	damage_popups.append({"text": label, "pos": at, "life": 0.9})
