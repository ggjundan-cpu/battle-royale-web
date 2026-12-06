extends Node3D

func _ready() -> void:
	_build_ground()
	_build_roads()
	_build_buildings()
	_build_shore()
	_build_trees()

func _build_ground() -> void:
	var ground := StaticBody3D.new()
	ground.name = "Ground"
	var shape := BoxShape3D.new()
	shape.size = Vector3(250.0, 1.0, 250.0)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = -0.5
	ground.add_child(collision)
	add_child(ground)
	_add_box_mesh(ground, Vector3(0.0, -0.56, 0.0), Vector3(250.0, 0.12, 250.0), _mat(Color(0.27, 0.34, 0.28)))

func _build_roads() -> void:
	_add_plane(Vector3.ZERO, Vector2(230.0, 18.0), Color(0.105, 0.12, 0.13))
	for x in [-60.0, 0.0, 60.0]:
		_add_plane(Vector3(x, 0.01, 0.0), Vector2(13.0, 205.0), Color(0.105, 0.12, 0.13))
	for z in [-55.0, 55.0]:
		_add_plane(Vector3(0.0, 0.012, z), Vector2(230.0, 12.0), Color(0.105, 0.12, 0.13))
	for x in range(-10, 11):
		_add_box_mesh(self, Vector3(float(x) * 10.0, 0.035, 0.0), Vector3(4.0, 0.025, 0.18), _mat(Color(0.86, 0.78, 0.52)))
	for z in [-55.0, 55.0]:
		for x in range(-10, 11):
			_add_box_mesh(self, Vector3(float(x) * 10.0, 0.035, z), Vector3(4.0, 0.025, 0.16), _mat(Color(0.82, 0.76, 0.57)))

func _build_buildings() -> void:
	var positions: Array[Vector3] = [
		Vector3(-87.0, 0.0, -82.0), Vector3(-31.0, 0.0, -82.0), Vector3(31.0, 0.0, -82.0), Vector3(87.0, 0.0, -82.0),
		Vector3(-87.0, 0.0, -30.0), Vector3(-31.0, 0.0, -30.0), Vector3(31.0, 0.0, -30.0), Vector3(87.0, 0.0, -30.0),
		Vector3(-87.0, 0.0, 30.0), Vector3(-31.0, 0.0, 30.0), Vector3(31.0, 0.0, 30.0), Vector3(87.0, 0.0, 30.0),
		Vector3(-87.0, 0.0, 82.0), Vector3(-31.0, 0.0, 82.0), Vector3(31.0, 0.0, 82.0), Vector3(87.0, 0.0, 82.0)
	]
	var colors: Array[Color] = [
		Color(0.68, 0.57, 0.45), Color(0.39, 0.48, 0.54), Color(0.72, 0.69, 0.57), Color(0.48, 0.40, 0.39)
	]
	for index in range(positions.size()):
		var height := 9.0 + float((index * 7) % 4) * 3.5
		var footprint := Vector3(24.0 + float(index % 3) * 3.0, height, 25.0)
		_add_building(positions[index], footprint, colors[index % colors.size()])

func _add_building(center: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = Vector3(center.x, size.y * 0.5, center.z)
	body.collision_layer = 1
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	add_child(body)
	_add_box_mesh(body, Vector3.ZERO, size, _mat(color))
	_add_box_mesh(body, Vector3(0.0, size.y * 0.5 + 0.16, 0.0), Vector3(size.x + 0.7, 0.32, size.z + 0.7), _mat(color.darkened(0.28)))
	var window_mat := _mat(Color(0.18, 0.36, 0.42))
	for floor_index in range(1, int(size.y / 3.5)):
		for side_index in [-1.0, 1.0]:
			_add_box_mesh(body, Vector3(side_index * size.x * 0.22, -size.y * 0.5 + float(floor_index) * 3.3, size.z * 0.5 + 0.035), Vector3(2.6, 1.5, 0.08), window_mat)

func _build_shore() -> void:
	_add_plane(Vector3(0.0, 0.015, 99.0), Vector2(245.0, 17.0), Color(0.72, 0.62, 0.43))
	_add_plane(Vector3(0.0, 0.02, 145.0), Vector2(260.0, 100.0), Color(0.08, 0.34, 0.43))
	var water := _mat(Color(0.08, 0.34, 0.43), 0.22)
	_add_plane_mesh(Vector3(0.0, 0.018, 145.0), Vector2(260.0, 100.0), water)

func _build_trees() -> void:
	var tree_positions: Array[Vector3] = [
		Vector3(-110.0, 0.0, -30.0), Vector3(-110.0, 0.0, 30.0), Vector3(110.0, 0.0, -30.0),
		Vector3(110.0, 0.0, 30.0), Vector3(-15.0, 0.0, 77.0), Vector3(15.0, 0.0, 77.0),
		Vector3(-107.0, 0.0, 72.0), Vector3(107.0, 0.0, 72.0), Vector3(-105.0, 0.0, -78.0), Vector3(105.0, 0.0, -78.0)
	]
	for point in tree_positions:
		_add_box_mesh(self, point + Vector3(0.0, 1.5, 0.0), Vector3(0.55, 3.0, 0.55), _mat(Color(0.30, 0.20, 0.13)))
		var crown := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 2.0
		sphere.height = 4.0
		crown.mesh = sphere
		crown.position = point + Vector3(0.0, 4.1, 0.0)
		crown.material_override = _mat(Color(0.16, 0.34, 0.22))
		add_child(crown)

func _add_plane(center: Vector3, size: Vector2, color: Color) -> void:
	_add_plane_mesh(center, size, _mat(color))

func _add_plane_mesh(center: Vector3, size: Vector2, material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = center
	add_child(instance)

func _add_box_mesh(parent: Node3D, at: Vector3, size: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)

func _mat(color: Color, roughness: float = 0.86) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
