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
	_make_village()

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
	# Chibi cartoon proportions: large head, compact body, bright kit.
	var shirt := _material(team)
	var skin := _material(Color(0.72, 0.48, 0.34))
	var shorts := _material(Color(0.08, 0.10, 0.16))
	var hair := _material(Color(0.10, 0.065, 0.035))
	var shoe := _material(Color(0.035, 0.035, 0.04))
	_add_capsule(p, Vector3(0, 0.12, 0), 0.29, 0.62, shorts)
	_add_capsule(p, Vector3(0, 0.57, 0), 0.34, 0.72, shirt)
	_add_sphere(p, Vector3(0, 1.16, 0), 0.34, skin)
	_add_sphere(p, Vector3(0, 1.37, -0.015), 0.29, hair)
	# Eyes face the front (-Z).
	_add_sphere(p, Vector3(-0.12, 1.19, -0.30), 0.045, _material(Color.WHITE))
	_add_sphere(p, Vector3(0.12, 1.19, -0.30), 0.045, _material(Color.WHITE))
	_add_sphere(p, Vector3(-0.12, 1.19, -0.338), 0.022, _material(Color(0.03,0.03,0.03)))
	_add_sphere(p, Vector3(0.12, 1.19, -0.338), 0.022, _material(Color(0.03,0.03,0.03)))
	_add_capsule(p, Vector3(-0.39, 0.57, 0), 0.12, 0.56, shirt)
	_add_capsule(p, Vector3(0.39, 0.57, 0), 0.12, 0.56, shirt)
	_add_capsule(p, Vector3(-0.16, -0.20, 0), 0.105, 0.48, skin)
	_add_capsule(p, Vector3(0.16, -0.20, 0), 0.105, 0.48, skin)
	_add_capsule(p, Vector3(-0.16, -0.43, -0.07), 0.12, 0.20, shoe)
	_add_capsule(p, Vector3(0.16, -0.43, -0.07), 0.12, 0.20, shoe)
	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.55
	col.shape = shape
	col.position.y = 0.45
	p.add_child(col)
	return p

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	return mat

func _add_sphere(parent: Node3D, pos: Vector3, radius: float, mat: Material) -> void:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	node.mesh = mesh
	node.position = pos
	node.material_override = mat
	parent.add_child(node)

func _add_capsule(parent: Node3D, pos: Vector3, radius: float, height: float, mat: Material) -> void:
	var node := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	node.mesh = mesh
	node.position = pos
	node.material_override = mat
	parent.add_child(node)

func _make_village() -> void:
	# Irrigated rice paddies and green hills surrounding the village pitch.
	for side in [-1.0, 1.0]:
		for row in range(3):
			var z := side * (14.0 + row * 5.0)
			_box("PetakSawah", Vector3(44, 0.12, 3.8), Vector3(0, -0.12, z), Color(0.35, 0.58, 0.20))
			_box("AirIrigasi", Vector3(44, 0.035, 0.32), Vector3(0, -0.045, z - side * 1.75), Color(0.22, 0.55, 0.68))
			for x in range(-20, 21, 2):
				_add_rice_clump(Vector3(float(x), 0.0, z))
		for x in [-23.0, 23.0]:
			_make_tree(Vector3(x, 0, side * 18.0))
	_make_house(Vector3(-21, 0, -20), Color(0.78,0.39,0.20))
	_make_house(Vector3(21, 0, 20), Color(0.72,0.22,0.18))
	_make_hill(Vector3(-28,-1,-30), Vector3(22,10,18), Color(0.28,0.52,0.30))
	_make_hill(Vector3(28,-1,30), Vector3(25,12,20), Color(0.34,0.58,0.31))

func _add_rice_clump(pos: Vector3) -> void:
	for i in range(3):
		var stalk := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.018
		mesh.bottom_radius = 0.035
		mesh.height = 0.55
		stalk.mesh = mesh
		stalk.position = pos + Vector3((i-1)*0.12,0.27,0)
		stalk.rotation.z = float(i-1)*0.18
		stalk.material_override = _material(Color(0.25,0.48,0.12))
		add_child(stalk)

func _make_tree(pos: Vector3) -> void:
	_box("BatangPohon",Vector3(0.55,3.0,0.55),pos+Vector3(0,1.5,0),Color(0.32,0.19,0.09))
	_add_sphere(self,pos+Vector3(0,3.4,0),1.8,_material(Color(0.16,0.43,0.16)))
	_add_sphere(self,pos+Vector3(0.9,3.0,0.2),1.1,_material(Color(0.22,0.52,0.18)))

func _make_house(pos: Vector3, roof_color: Color) -> void:
	_box("RumahKampung",Vector3(5.5,3.2,4.5),pos+Vector3(0,1.6,0),Color(0.88,0.76,0.56))
	_box("AtapRumah",Vector3(6.2,0.55,5.2),pos+Vector3(0,3.45,0),roof_color)
	_box("PintuRumah",Vector3(0.9,1.8,0.08),pos+Vector3(0,0.9,-2.3),Color(0.28,0.15,0.08))

func _make_hill(pos: Vector3, scale: Vector3, color: Color) -> void:
	var hill := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	hill.mesh = mesh
	hill.position = pos
	hill.scale = scale
	hill.material_override = _material(color)
	add_child(hill)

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
