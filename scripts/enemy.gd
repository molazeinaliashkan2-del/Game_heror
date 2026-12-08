extends CharacterBody3D

var speed := 2.15
var player: Node3D
var arm_l: MeshInstance3D
var arm_r: MeshInstance3D
var time := 0.0
var alert_light: OmniLight3D

func _ready() -> void:
	player = get_parent().get_node("Player")
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 2.1
	shape.shape = capsule
	shape.position.y = 1.05
	add_child(shape)
	var skin := _material(Color(0.40, 0.34, 0.29))
	_mesh(CapsuleMesh.new(), Vector3(0, 1.05, 0), Vector3(0.82, 1.15, 0.55), skin)
	_mesh(SphereMesh.new(), Vector3(0, 2.05, -0.02), Vector3(0.62, 0.68, 0.58), skin)
	arm_l = _mesh(CapsuleMesh.new(), Vector3(-0.58, 1.15, 0), Vector3(0.25, 0.85, 0.25), skin)
	arm_r = _mesh(CapsuleMesh.new(), Vector3(0.58, 1.15, 0), Vector3(0.25, 0.85, 0.25), skin)
	_mesh(CapsuleMesh.new(), Vector3(0, 0.98, 0.02), Vector3(0.9, 1.0, 0.62), _material(Color(0.12, 0.13, 0.14)))
	var eye_mat := _material(Color(0.95, 0.035, 0.015), 0.25)
	_mesh(SphereMesh.new(), Vector3(-0.16, 2.12, -0.29), Vector3(0.10, 0.10, 0.06), eye_mat)
	_mesh(SphereMesh.new(), Vector3(0.16, 2.12, -0.29), Vector3(0.10, 0.10, 0.06), eye_mat)
	alert_light = OmniLight3D.new()
	alert_light.position = Vector3(0, 2.1, 0)
	alert_light.light_color = Color(1, 0.015, 0.005)
	alert_light.light_energy = 0.25
	alert_light.omni_range = 3.0
	add_child(alert_light)

func _material(color: Color, roughness := 0.9) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _mesh(mesh_resource: Mesh, pos: Vector3, scale_v: Vector3, material: Material) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = mesh_resource
	mesh_instance.position = pos
	mesh_instance.scale = scale_v
	mesh_instance.material_override = material
	add_child(mesh_instance)
	return mesh_instance

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	time += delta
	var to_player := player.global_position - global_position
	var distance := to_player.length()
	if distance < 17.0:
		var direction := to_player.normalized()
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
		alert_light.light_energy = 0.8 if distance < 8.0 else 0.35
		if distance < 1.15:
			player.global_position = Vector3(0, 0.15, 19)
			global_position = Vector3(0, 0.1, -4)
	else:
		velocity.x = sin(time * 0.55) * 0.45
		velocity.z = cos(time * 0.4) * 0.25
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0
	move_and_slide()
	arm_l.rotation.z = sin(time * 5.0) * 0.28
	arm_r.rotation.z = -sin(time * 5.0) * 0.28
