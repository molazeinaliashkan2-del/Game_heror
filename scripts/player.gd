extends CharacterBody3D

var speed := 4.2
var look_sensitivity := 0.0032
var yaw := 0.0
var pitch := 0.0
var camera: Camera3D
var flashlight: SpotLight3D
var keys := {"forward": false, "back": false, "left": false, "right": false}

func _ready() -> void:
	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.65
	col.shape = shape
	col.position.y = 0.82
	add_child(col)

	camera = Camera3D.new()
	camera.position = Vector3(0, 1.48, 0)
	camera.fov = 78
	camera.current = true
	add_child(camera)

	flashlight = SpotLight3D.new()
	flashlight.position = Vector3(0, -0.08, -0.1)
	flashlight.rotation.x = -0.08
	flashlight.light_energy = 3.2
	flashlight.spot_range = 18
	flashlight.spot_angle = 34
	flashlight.shadow_enabled = true
	camera.add_child(flashlight)
	_make_mobile_controls()

func _make_mobile_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TouchControls"
	add_child(layer)
	var forward := _button(layer, "▲", Vector2(98, -205), Vector2(70, 65))
	forward.button_down.connect(func(): keys.forward = true)
	forward.button_up.connect(func(): keys.forward = false)
	var back := _button(layer, "▼", Vector2(98, -75), Vector2(70, 65))
	back.button_down.connect(func(): keys.back = true)
	back.button_up.connect(func(): keys.back = false)
	var left := _button(layer, "◀", Vector2(25, -140), Vector2(65, 65))
	left.button_down.connect(func(): keys.left = true)
	left.button_up.connect(func(): keys.left = false)
	var right := _button(layer, "▶", Vector2(175, -140), Vector2(65, 65))
	right.button_down.connect(func(): keys.right = true)
	right.button_up.connect(func(): keys.right = false)
	var light_button := _button(layer, "LIGHT", Vector2(-130, -95), Vector2(105, 58))
	light_button.pressed.connect(func(): flashlight.visible = not flashlight.visible)

	for child in layer.get_children():
		if child is Button:
			if child.text == "LIGHT":
				child.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
				child.position = Vector2(-130, -95)
			else:
				child.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
				child.position.y += 15

func _button(parent: Control, label: String, pos: Vector2, button_size: Vector2) -> Button:
	var button := Button.new()
	button.text = label
	button.position = pos
	button.size = button_size
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _style(Color(0.08, 0.10, 0.13, 0.82)))
	button.add_theme_stylebox_override("pressed", _style(Color(0.35, 0.08, 0.06, 0.92)))
	parent.add_child(button)
	return button

func _style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_left = 14
	style.corner_radius_bottom_right = 14
	return style

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_look(event.relative)
	elif event is InputEventScreenDrag:
		if event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
			_look(event.relative)
	elif event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
		get_tree().quit()

func _look(delta: Vector2) -> void:
	yaw -= delta.x * look_sensitivity
	pitch = clamp(pitch - delta.y * look_sensitivity, -1.15, 1.15)
	rotation.y = yaw
	camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
	var input_dir := Vector2.ZERO
	if keys.forward or Input.is_key_pressed(KEY_W): input_dir.y -= 1
	if keys.back or Input.is_key_pressed(KEY_S): input_dir.y += 1
	if keys.left or Input.is_key_pressed(KEY_A): input_dir.x -= 1
	if keys.right or Input.is_key_pressed(KEY_D): input_dir.x += 1
	input_dir = input_dir.normalized()
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0
	move_and_slide()
