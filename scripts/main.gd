extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")

var player: CharacterBody3D
var status_label: Label
var key_taken := false
var game_over := false
var exit_door: Node3D

func _ready() -> void:
	_build_world()
	_build_player()
	_build_enemy()
	_build_ui()

func _mat(color: Color, roughness := 0.9, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m

func _box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, material: Material, collision := true) -> MeshInstance3D:
	var body: Node3D = StaticBody3D.new() if collision else Node3D.new()
	body.name = node_name
	body.position = pos
	parent.add_child(body)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = material
	body.add_child(mesh)
	if collision:
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.add_child(shape)
	return mesh

func _light(parent: Node3D, pos: Vector3, energy := 1.0, color := Color(0.72, 0.82, 1.0)) -> void:
	var lamp := OmniLight3D.new()
	lamp.position = pos
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = 11.0
	lamp.shadow_enabled = true
	parent.add_child(lamp)

func _build_world() -> void:
	var floor_mat := _mat(Color(0.20, 0.22, 0.23))
	var wall_mat := _mat(Color(0.31, 0.34, 0.34))
	var dark_mat := _mat(Color(0.055, 0.065, 0.07), 0.8, 0.25)
	var rust_mat := _mat(Color(0.30, 0.12, 0.075), 0.75, 0.35)
	_box(self, "Floor", Vector3(0, -0.25, 0), Vector3(34, 0.5, 46), floor_mat)
	_box(self, "Left perimeter", Vector3(-17, 2, 0), Vector3(0.6, 4, 46), wall_mat)
	_box(self, "Right perimeter", Vector3(17, 2, 0), Vector3(0.6, 4, 46), wall_mat)
	_box(self, "Back wall", Vector3(0, 2, -23), Vector3(34, 4, 0.6), wall_mat)
	_box(self, "Front wall", Vector3(0, 2, 23), Vector3(34, 4, 0.6), wall_mat)

	for z in [-15, -7, 1, 9, 17]:
		_box(self, "Left cell divider", Vector3(-11, 2, z), Vector3(12, 4, 0.35), wall_mat)
		_box(self, "Right cell divider", Vector3(11, 2, z), Vector3(12, 4, 0.35), wall_mat)

	for x in [-15, -7, 7, 15]:
		_box(self, "Ceiling beam", Vector3(x, 3.85, 0), Vector3(0.18, 0.25, 45), dark_mat, false)

	for side in [-1, 1]:
		for z in [-18, -10, -2, 6, 14]:
			var x := side * 11.0
			for i in range(7):
				_box(self, "Iron bar", Vector3(x, 1.35, z - 1.0 + i * 0.33), Vector3(0.12, 2.7, 0.07), rust_mat, false)
			_box(self, "Cell bunk", Vector3(side * 13.4, 0.65, z + 2), Vector3(3.2, 0.25, 1.1), dark_mat)
			_box(self, "Mattress", Vector3(side * 13.4, 0.84, z + 2), Vector3(3.0, 0.16, 0.95), _mat(Color(0.24, 0.20, 0.18)))
			_box(self, "Table", Vector3(side * 13.2, 0.9, z - 2), Vector3(1.7, 0.16, 0.9), rust_mat)

	_box(self, "Ceiling", Vector3(0, 4.2, 0), Vector3(34, 0.35, 46), _mat(Color(0.16, 0.18, 0.18)), false)
	for z in [-18, -10, -2, 6, 14, 20]:
		_light(self, Vector3(0, 3.45, z), 0.72, Color(0.63, 0.75, 0.9))
		_box(self, "Fluorescent lamp", Vector3(0, 3.83, z), Vector3(2.2, 0.08, 0.35), _mat(Color(0.75, 0.82, 0.82)), false)
	_light(self, Vector3(0, 2.8, -20), 1.4, Color(1.0, 0.08, 0.025))

	exit_door = Node3D.new()
	exit_door.name = "ExitGate"
	exit_door.position = Vector3(0, 0, -21.5)
	add_child(exit_door)
	_box(exit_door, "Gate panel", Vector3(0, 1.5, 0), Vector3(4.0, 3.0, 0.25), dark_mat)
	for i in range(13):
		_box(exit_door, "Gate bar", Vector3(-1.85 + i * 0.31, 1.5, 0.18), Vector3(0.08, 3.0, 0.08), rust_mat, false)

	for side in [-1, 1]:
		var pipe := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.12
		cylinder.bottom_radius = 0.12
		cylinder.height = 43
		pipe.mesh = cylinder
		pipe.position = Vector3(side * 16.1, 3.1, 0)
		pipe.material_override = rust_mat
		add_child(pipe)

	_box(self, "Key pedestal", Vector3(0, 0.5, 15), Vector3(1.0, 1.0, 1.0), rust_mat)
	var key := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.12
	torus.outer_radius = 0.22
	key.mesh = torus
	key.position = Vector3(0, 1.25, 15)
	key.rotation.x = PI / 2
	key.material_override = _mat(Color(1.0, 0.72, 0.12), 0.25, 0.8)
	key.name = "Key"
	add_child(key)

	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.012, 0.016, 0.02)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.20, 0.24, 0.30)
	environment.ambient_light_energy = 0.42
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.12, 0.15, 0.19)
	environment.fog_density = 0.018
	world_env.environment = environment
	add_child(world_env)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 0.15, 19)
	add_child(player)

func _build_enemy() -> void:
	var enemy := CharacterBody3D.new()
	enemy.name = "The Warden"
	enemy.set_script(ENEMY_SCRIPT)
	enemy.position = Vector3(0, 0.1, -4)
	add_child(enemy)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := ColorRect.new()
	panel.color = Color(0.015, 0.02, 0.025, 0.78)
	panel.position = Vector2(18, 18)
	panel.size = Vector2(520, 72)
	layer.add_child(panel)
	status_label = Label.new()
	status_label.position = Vector2(14, 20)
	status_label.add_theme_font_size_override("font_size", 22)
	status_label.text = "OBJECTIVE: Find the key. Escape the prison."
	panel.add_child(status_label)
	var hint := Label.new()
	hint.text = "MOVE: bottom-left   LOOK: drag right side   LIGHT: flashlight"
	hint.position = Vector2(18, get_viewport().get_visible_rect().size.y - 42)
	hint.add_theme_font_size_override("font_size", 16)
	layer.add_child(hint)

func _process(_delta: float) -> void:
	if game_over or not is_instance_valid(player):
		return
	var key_node := get_node_or_null("Key")
	if key_node and player.global_position.distance_to(key_node.global_position) < 1.7:
		key_taken = true
		key_node.queue_free()
		status_label.text = "KEY FOUND! Reach the red EXIT gate."
	if player.global_position.distance_to(Vector3(0, 0, -21.5)) < 2.4:
		if key_taken:
			game_over = true
			status_label.text = "ESCAPED! YOU SURVIVED."
		else:
			status_label.text = "LOCKED! Find the key first."
	if player.global_position.y < -3:
		player.global_position = Vector3(0, 0.2, 19)
