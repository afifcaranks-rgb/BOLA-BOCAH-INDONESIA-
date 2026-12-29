extends Node3D

const FIELD := Vector2(34.0, 22.0)
const SPEED := 8.0
var controlled: CharacterBody3D
var ball: RigidBody3D
var touch_move := Vector2.ZERO
var touch_id := -1
var touch_start := Vector2.ZERO
var kick := false
var clock := 180.0
var clock_label: Label

func _ready() -> void:
	_setup_input()
	_make_field()
	_make_teams()
	_make_ball()
	_make_camera()
	_make_ui()

func _process(delta: float) -> void:
	clock = maxf(0.0, clock - delta)
	clock_label.text = "BOLA BOCAH INDONESIA   |   %02d:%02d" % [int(clock) / 60, int(clock) % 60]

func _physics_process(delta: float) -> void:
	var move := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if move.length() < 0.05:
		move = touch_move
	controlled.velocity.x = move.x * SPEED
	controlled.velocity.z = move.y * SPEED
	controlled.velocity.y -= 20.0 * delta
	controlled.move_and_slide()
	controlled.position.x = clampf(controlled.position.x, -15.0, 15.0)
	controlled.position.z = clampf(controlled.position.z, -9.0, 9.0)
	if move.length() > 0.1:
		controlled.rotation.y = atan2(move.x, move.y)
	if kick or Input.is_action_just_pressed("kick"):
		if controlled.global_position.distance_to(ball.global_position) < 3.0:
			var dir := -controlled.global_transform.basis.z
			ball.apply_central_impulse(dir.normalized() * 9.0 + Vector3.UP * 2.0)
		kick = false

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().size.x * 0.55:
				touch_id = event.index
				touch_start = event.position
			else:
				kick = true
		elif event.index == touch_id:
			touch_id = -1
			touch_move = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == touch_id:
		touch_move = ((event.position - touch_start) / 85.0).limit_length(1.0)

func _make_field() -> void:
	_box("TanahLapangan", Vector3(34, 0.4, 22), Vector3(0, -0.25, 0), Color(0.19, 0.43, 0.19))
	for i in range(6):
		var shade := Color(0.22, 0.49, 0.21) if i % 2 == 0 else Color(0.18, 0.44, 0.18)
		_box("Rumput", Vector3(34.0 / 6.0, 0.015, 22), Vector3(-17 + (i + 0.5) * 34.0 / 6.0, -0.035, 0), shade)
	_line(Vector3(0,0.02,-11), Vector3(0,0.02,11), 0.06)
	_line(Vector3(-17,0.02,0), Vector3(17,0.02,0), 0.06)
	_line(Vector3(-17,0.02,-11), Vector3(17,0.02,-11), 0.06)
	_line(Vector3(-17,0.02,11), Vector3(17,0.02,11), 0.06)
	_line(Vector3(-17,0.02,-11), Vector3(-17,0.02,11), 0.06)
	_line(Vector3(17,0.02,-11), Vector3(17,0.02,11), 0.06)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -25, 0)
	add_child(sun)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.75, 0.78, 0.82)
	env.environment = e
	add_child(env)
	_goal(-11)
	_goal(11)

func _make_teams() -> void:
	var home := [Vector3(-7,0.8,4),Vector3(-2,0.8,6),Vector3(3,0.8,4),Vector3(7,0.8,6),Vector3(0,0.8,9)]
	var away := [Vector3(-7,0.8,-4),Vector3(-2,0.8,-6),Vector3(3,0.8,-4),Vector3(7,0.8,-6),Vector3(0,0.8,-9)]
	for i in range(5):
		var p := _player(Color(0.85,0.12,0.1), home[i])
		add_child(p)
		if i == 0:
			controlled = p
		add_child(_player(Color(0.1,0.25,0.85), away[i]))

func _player(team: Color, pos: Vector3) -> CharacterBody3D:
	var p := CharacterBody3D.new()
	p.position = pos
	var torso := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.34
	capsule.height = 1.4
	torso.mesh = capsule
	var shirt := StandardMaterial3D.new()
	shirt.albedo_color = team
	torso.material_override = shirt
	p.add_child(torso)
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.24
	sphere.height = 0.48
	head.mesh = sphere
	head.position.y = 0.82
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.65,0.43,0.29)
	head.material_override = skin
	p.add_child(head)
	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.4
	col.shape = shape
	p.add_child(col)
	return p

func _make_ball() -> void:
	ball = RigidBody3D.new()
	ball.position = Vector3(0,0.8,0)
	ball.mass = 0.45
	ball.linear_damp = 0.8
	ball.angular_damp = 0.7
	var visual := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.42
	mesh.height = 0.84
	visual.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95,0.95,0.88)
	visual.material_override = mat
	ball.add_child(visual)
	var col := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.42
	col.shape = shape
	ball.add_child(col)
	add_child(ball)

func _make_camera() -> void:
	var cam := Camera3D.new()
	cam.position = Vector3(0,16,15)
	cam.rotation_degrees = Vector3(-48,0,0)
	cam.current = true
	add_child(cam)

func _make_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	clock_label = Label.new()
	clock_label.position = Vector2(20,18)
	clock_label.add_theme_font_size_override("font_size",24)
	layer.add_child(clock_label)
	var score := Label.new()
	score.position = Vector2(20,55)
	score.text = "MERAH 0 - 0 BIRU"
	score.add_theme_font_size_override("font_size",20)
	layer.add_child(score)
	var controls := Label.new()
	controls.position = Vector2(20,90)
	controls.text = "WASD / PANAH: GERAK     SPACE: TENDANG     ANDROID: GESER KIRI / KETUK KANAN"
	controls.add_theme_font_size_override("font_size",14)
	layer.add_child(controls)

func _box(n: String, size: Vector3, pos: Vector3, color: Color) -> void:
	var m := MeshInstance3D.new()
	m.name = n
	var mesh := BoxMesh.new()
	mesh.size = size
	m.mesh = mesh
	m.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	m.material_override = mat
	add_child(m)

func _line(a: Vector3, b: Vector3, width: float) -> void:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width,0.025,a.distance_to(b))
	node.mesh = mesh
	node.position = (a+b)/2.0
	node.look_at(b, Vector3.UP)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	node.material_override = mat
	add_child(node)

func _goal(z: float) -> void:
	for x in [-3.0,3.0]:
		_box("TiangGawang",Vector3(0.15,2.2,0.15),Vector3(x,1.1,z),Color.WHITE)
	_box("MistarGawang",Vector3(6,0.15,0.15),Vector3(0,2.2,z),Color.WHITE)

func _setup_input() -> void:
	for action in ["move_left", "move_right", "move_up", "move_down", "kick"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var keys := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"kick": [KEY_SPACE]
	}
	for action in keys:
		for keycode in keys[action]:
			var key_event := InputEventKey.new()
			key_event.physical_keycode = keycode
			InputMap.action_add_event(action, key_event)
