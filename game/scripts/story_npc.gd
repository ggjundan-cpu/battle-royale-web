extends Node3D

func _ready() -> void:
	name = "Captain Elowen"
	_build_person()

func _build_person() -> void:
	var cloak := _mat(Color(0.43, 0.18, 0.13))
	var armor := _mat(Color(0.59, 0.53, 0.36), 0.42)
	var skin := _mat(Color(0.72, 0.53, 0.38))
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.34
	body_mesh.height = 1.35
	body.mesh = body_mesh
	body.position.y = 0.88
	body.material_override = cloak
	add_child(body)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.22
	head_mesh.height = 0.44
	head.mesh = head_mesh
	head.position.y = 1.72
	head.material_override = skin
	add_child(head)

	var shoulder := MeshInstance3D.new()
	var shoulder_mesh := BoxMesh.new()
	shoulder_mesh.size = Vector3(0.9, 0.18, 0.38)
	shoulder.mesh = shoulder_mesh
	shoulder.position.y = 1.28
	shoulder.material_override = armor
	add_child(shoulder)

	var marker := MeshInstance3D.new()
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.11
	marker_mesh.height = 0.22
	marker.mesh = marker_mesh
	marker.position = Vector3(0.0, 2.35, 0.0)
	marker.material_override = _mat(Color(0.95, 0.72, 0.20))
	add_child(marker)

func _mat(color: Color, roughness: float = 0.76) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
