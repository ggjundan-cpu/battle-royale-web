extends Node3D

func _ready() -> void:
	name = "ViceCoastalDistrict"
	_build_ground()
	_build_roads()
	_build_coast()
	_build_buildings()
	_build_lamps()
	_build_boundaries()

func _build_ground() -> void:
	var ground := StaticBody3D.new()
	ground.name = "GroundCollision"
	ground.position.y = -0.55
	var shape := BoxShape3D.new()
	shape.size = Vector3(128.0, 1.0, 128.0)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	ground.add_child(collider)
	add_child(ground)
	_box(self, Vector3(0.0, -0.08, 0.0), Vector3(128.0, 0.12, 128.0), _mat(Color(0.29, 0.34, 0.29), 0.95))

func _build_roads() -> void:
	var asphalt := _mat(Color(0.105, 0.13, 0.15), 0.88)
	var sidewalk := _mat(Color(0.51, 0.52, 0.49), 0.9)
	var marking := _mat(Color(0.90, 0.77, 0.43), 0.62)
	_box(self, Vector3(0.0, 0.012, 0.0), Vector3(12.0, 0.05, 128.0), asphalt)
	_box(self, Vector3(-4.2, 0.045, 0.0), Vector3(1.15, 0.08, 128.0), sidewalk)
	_box(self, Vector3(4.2, 0.045, 0.0), Vector3(1.15, 0.08, 128.0), sidewalk)
	_box(self, Vector3(-13.0, 0.012, -22.0), Vector3(92.0, 0.05, 10.0), asphalt)
	_box(self, Vector3(-13.0, 0.045, -27.7), Vector3(92.0, 0.08, 1.3), sidewalk)
	_box(self, Vector3(-13.0, 0.045, -16.3), Vector3(92.0, 0.08, 1.3), sidewalk)
	for index in range(19):
		var z := 58.0 - float(index) * 6.3
		_box(self, Vector3(0.0, 0.045, z), Vector3(0.16, 0.025, 2.6), marking)

func _build_coast() -> void:
	var sand := _mat(Color(0.72, 0.63, 0.45), 0.95)
	var seawall := _mat(Color(0.48, 0.53, 0.52), 0.82)
	var water := _mat(Color(0.035, 0.27, 0.34), 0.28)
	_box(self, Vector3(44.0, -0.015, 0.0), Vector3(23.0, 0.08, 128.0), sand)
	var wall := StaticBody3D.new()
	wall.position = Vector3(56.0, 0.48, 0.0)
	var wall_shape := BoxShape3D.new()
	wall_shape.size = Vector3(0.9, 1.2, 128.0)
	var wall_collision := CollisionShape3D.new()
	wall_collision.shape = wall_shape
	wall.add_child(wall_collision)
	add_child(wall)
	_box(wall, Vector3.ZERO, wall_shape.size, seawall)
	var ocean := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(100.0, 128.0)
	ocean.mesh = plane
	ocean.position = Vector3(108.0, -0.09, 0.0)
	ocean.material_override = water
	add_child(ocean)

func _build_buildings() -> void:
	_building(Vector3(-24.0, 0.0, -39.0), Vector3(15.0, 17.0, 17.0), Color(0.62, 0.45, 0.32))
	_building(Vector3(-25.0, 0.0, -5.0), Vector3(16.0, 12.0, 18.0), Color(0.42, 0.52, 0.54))
	_building(Vector3(-25.0, 0.0, 31.0), Vector3(16.0, 15.0, 20.0), Color(0.66, 0.57, 0.39))
	_building(Vector3(22.0, 0.0, -39.0), Vector3(17.0, 20.0, 16.0), Color(0.50, 0.53, 0.56))
	_building(Vector3(22.0, 0.0, -7.0), Vector3(17.0, 13.0, 18.0), Color(0.66, 0.43, 0.34))
	_building(Vector3(22.0, 0.0, 31.0), Vector3(16.0, 16.0, 20.0), Color(0.55, 0.58, 0.48))

func _building(origin: Vector3, size: Vector3, color: Color) -> void:
	var building := StaticBody3D.new()
	building.position = origin
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = size.y * 0.5
	building.add_child(collider)
	var facade := _mat(color, 0.82)
	var glass := _mat(Color(0.12, 0.28, 0.34), 0.3)
	var trim := _mat(Color(0.78, 0.68, 0.48), 0.55)
	_box(building, Vector3(0.0, size.y * 0.5, 0.0), size, facade)
	_box(building, Vector3(0.0, size.y + 0.12, 0.0), Vector3(size.x + 0.7, 0.24, size.z + 0.7), trim)
	for floor_index in range(maxi(1, int(size.y / 4.0))):
		var window_y := 2.2 + float(floor_index) * 3.2
		for side in [-1.0, 1.0]:
			_box(building, Vector3(side * size.x * 0.25, window_y, size.z * 0.5 + 0.045), Vector3(1.45, 1.55, 0.09), glass)
	_box(building, Vector3(0.0, 1.05, size.z * 0.5 + 0.06), Vector3(1.5, 2.1, 0.12), trim)
	add_child(building)

func _build_lamps() -> void:
	var metal := _mat(Color(0.18, 0.22, 0.23), 0.46)
	var glow := _mat(Color(1.0, 0.77, 0.39), 0.28)
	for index in range(7):
		var z := 48.0 - float(index) * 16.0
		for side in [-1.0, 1.0]:
			var x: float = float(side) * 6.0
			_box(self, Vector3(x, 2.2, z), Vector3(0.16, 4.4, 0.16), metal)
			_box(self, Vector3(x + side * 0.52, 4.35, z), Vector3(1.1, 0.13, 0.18), metal)
			_box(self, Vector3(x + side * 0.92, 4.24, z), Vector3(0.32, 0.18, 0.38), glow)

func _build_boundaries() -> void:
	var boundary := _mat(Color(0.31, 0.35, 0.34), 0.9)
	for side in [-1.0, 1.0]:
		_static_box(Vector3(side * 63.0, 1.0, 0.0), Vector3(1.0, 2.0, 128.0), boundary)
		_static_box(Vector3(0.0, 1.0, side * 63.0), Vector3(128.0, 2.0, 1.0), boundary)

func _static_box(at: Vector3, size: Vector3, material: Material) -> void:
	var body := StaticBody3D.new()
	body.position = at
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	_box(body, Vector3.ZERO, size, material)
	add_child(body)

func _box(parent: Node3D, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance

func _mat(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
