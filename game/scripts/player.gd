class_name Player
extends CharacterBody2D

const SPEED := 260.0
var input_dir := Vector2.ZERO
var body_color := Color("e8b26a")

func _ready() -> void:
	z_index = 10
	collision_layer = 1
	collision_mask = 0  # dunia digambar, tabrakan ke bangunan pakai cek manual dunia

func set_input(d: Vector2) -> void:
	input_dir = d

func _physics_process(_delta: float) -> void:
	if input_dir.length() > 0.2:
		velocity = input_dir.normalized() * SPEED
		rotation = input_dir.angle() + PI / 2.0
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	queue_redraw()

func _draw() -> void:
	# Bayangan
	draw_circle(Vector2(0, 4), 16.0, Color(0, 0, 0, 0.35))
	# Kaki animasi sederhana
	var t := Time.get_ticks_msec() / 120.0
	var off := sin(t) * 6.0 if velocity.length() > 10.0 else 0.0
	draw_rect(Rect2(-8, 2 + off, 7, 14), Color("2a2d33"))
	draw_rect(Rect2(1, 2 - off, 7, 14), Color("2a2d33"))
	# Tubuh
	draw_circle(Vector2(0, -2), 13.0, body_color)
	# Kepala
	draw_circle(Vector2(0, -14), 9.0, Color("f0c896"))
	# Tangan
	draw_circle(Vector2(-12, -4 + off * 0.5), 4.5, Color("f0c896"))
	draw_circle(Vector2(12, -4 - off * 0.5), 4.5, Color("f0c896"))
