extends Node3D

func _ready() -> void:
	name = "EldoriaWorld"
	_build_ground()
	_build_paths()
	_build_capital_gate()
	_build_village()
	_build_forest_edge()
	_build_ruins()

func _build_ground() -> void:
	var floor_body := StaticBody3D.new()
	floor_body.name = "WalkableGround"
	floor_body.position.y = -0.5
	var shape := BoxShape3D.new()
	shape.size = Vector3(150.0, 1.0, 150.0)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	floor_body.add_child(collision)
	add_child(floor_body)
	_box_mesh(self, Vector3(0.0, -0.08, 0.0), Vector3(150.0, 0.12, 150.0), _mat(Color(0.25, 0.31, 0.22)))

func _build_paths() -> void:
	_box_mesh(self, Vector3(0.0, 0.015, 0.0), Vector3(5.0, 0.05, 78.0), _mat(Color(0.47, 0.40, 0.30)))
	_box_mesh(self, Vector3(0.0, 0.02, -28.0), Vector3(32.0, 0.06, 5.0), _mat(Color(0.47, 0.40, 0.30)))
	for index in range(13):
		var z := 22.0 - float(index) * 4.0
		_box_mesh(self, Vector3(0.0, 0.055, z), Vector3(0.16, 0.025, 1.35), _mat(Color(0.71, 0.62, 0.44)))

func _build_capital_gate() -> void:
	var stone := _mat(Color(0.49, 0.48, 0.43))
	var dark_stone := _mat(Color(0.34, 0.34, 0.32))
	_obstacle(Vector3(-13.0, 4.0, -34.0), Vector3(2.0, 8.0, 20.0), stone)
	_obstacle(Vector3(13.0, 4.0, -34.0), Vector3(2.0, 8.0, 20.0), stone)
	_obstacle(Vector3(-4.4, 3.8, -31.0), Vector3(2.2, 7.6, 2.4), stone)
	_obstacle(Vector3(4.4, 3.8, -31.0), Vector3(2.2, 7.6, 2.4), stone)
	_obstacle(Vector3(0.0, 7.8, -31.0), Vector3(10.8, 1.5, 2.8), dark_stone)
	_obstacle(Vector3(0.0, 7.0, -53.0), Vector3(27.0, 14.0, 2.0), stone)
	for side in [-1.0, 1.0]:
		_obstacle(Vector3(side * 13.0, 11.0, -52.0), Vector3(5.0, 22.0, 5.0), dark_stone)
		_obstacle(Vector3(side * 13.0, 23.0, -52.0), Vector3(7.0, 2.0, 7.0), stone)
	_box_mesh(self, Vector3(0.0, 0.8, -29.45), Vector3(6.7, 0.08, 0.08), _mat(Color(0.72, 0.58, 0.30)))

func _build_village() -> void:
	var house_colors: Array[Color] = [
		Color(0.53, 0.39, 0.29), Color(0.44, 0.47, 0.45), Color(0.58, 0.48, 0.34)
	]
	var positions: Array[Vector3] = [
		Vector3(-16.0, 0.0, 7.0), Vector3(18.0, 0.0, 8.0),
		Vector3(-19.0, 0.0, -15.0), Vector3(20.0, 0.0, -15.0)
	]
	for index in range(positions.size()):
		var p := positions[index]
		var color := house_colors[index % house_colors.size()]
		_obstacle(p + Vector3(0.0, 2.2, 0.0), Vector3(8.0, 4.4, 7.5), _mat(color))
		_obstacle(p + Vector3(0.0, 4.8, 0.0), Vector3(9.0, 1.0, 8.4), _mat(color.darkened(0.38)))
		_box_mesh(self, p + Vector3(0.0, 1.2, 3.78), Vector3(1.15, 2.4, 0.08), _mat(Color(0.23, 0.16, 0.11)))

func _build_forest_edge() -> void:
	for index in range(18):
		var side := -1.0 if index % 2 == 0 else 1.0
		var row := float(index / 2)
		var point := Vector3(side * (27.0 + float(index % 3) * 3.0), 0.0, 27.0 - row * 7.5)
		_make_tree(point, index % 3)

func _build_ruins() -> void:
	var old_stone := _mat(Color(0.38, 0.40, 0.37))
	_obstacle(Vector3(-8.0, 2.0, -19.0), Vector3(1.0, 4.0, 1.0), old_stone)
	_obstacle(Vector3(8.0, 2.0, -19.0), Vector3(1.0, 4.0, 1.0), old_stone)
	_obstacle(Vector3(0.0, 4.0, -19.0), Vector3(17.0, 0.8, 1.0), old_stone)
	_box_mesh(self, Vector3(-3.2, 0.06, -22.0), Vector3(1.2, 0.08, 0.8), _mat(Color(0.36, 0.36, 0.32)))
	_box_mesh(self, Vector3(4.0, 0.07, -23.0), Vector3(1.5, 0.1, 0.7), _mat(Color(0.32, 0.33, 0.30)))

func _make_tree(point: Vector3, variant: int) -> void:
	var trunk := StaticBody3D.new()
	trunk.position = point + Vector3(0.0, 1.5, 0.0)
	var shape := CylinderShape3D.new()
	shape.radius = 0.38
	shape.height = 3.0
	var collider := CollisionShape3D.new()
	collider.shape = shape
	trunk.add_child(collider)
	add_child(trunk)
	var trunk_mesh := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.28
	cylinder.bottom_radius = 0.42
	cylinder.height = 3.0
	trunk_mesh.mesh = cylinder
	trunk_mesh.material_override = _mat(Color(0.29, 0.20, 0.13))
	trunk.add_child(trunk_mesh)
	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 2.0 if variant == 0 else 1.7
	sphere.height = sphere.radius * 2.0
	crown.mesh = sphere
	crown.position = Vector3(0.0, 2.8, 0.0)
	crown.material_override = _mat(Color(0.14, 0.27 + float(variant) * 0.025, 0.17))
	trunk.add_child(crown)

func _obstacle(center: Vector3, size: Vector3, material: Material) -> void:
	var body := StaticBody3D.new()
	body.position = center
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	add_child(body)

func _box_mesh(parent: Node3D, at: Vector3, size: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material
