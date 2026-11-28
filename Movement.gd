extends CharacterBody3D

@export var walk_speed: float = 4.0
@export var sprint_speed: float = 5.2
@export var crouch_speed: float = 2.0
@export var prone_speed: float = 0.8
@export var jump_force: float = 2.8
@export var gravity: float = 9.8
@export var mouse_sens: float = 0.003
@export var friction: float = 40.0

@onready var lean_prone = get_node_or_null("LeanProne")
@onready var cam: Camera3D = get_node_or_null("LeanProne/Camera3D") as Camera3D

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta):
	if not is_on_floor():
		velocity.y -= gravity * delta
	var stance = 0
	if lean_prone: stance = lean_prone.stance
	var speed = walk_speed
	if Input.is_action_pressed("sprint") and stance == 0:
		speed = sprint_speed
	if stance == 1: speed = crouch_speed
	if stance == 2: speed = prone_speed
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if input_dir == Vector2.ZERO:
		velocity.x = move_toward(velocity.x, 0, friction * delta)
		velocity.z = move_toward(velocity.z, 0, friction * delta)
	else:
		var dir = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
	if Input.is_action_just_pressed("jump"):
		if lean_prone and lean_prone.stance != 0:
			pass # space is get-up, handled in leanprone
		elif is_on_floor():
			velocity.y = jump_force
	move_and_slide()

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if e is InputEventMouseMotion:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			return
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			return # rmb = free orbit, dont turn body here
		rotate_y(-e.relative.x * mouse_sens)
		if cam:
			cam.rotation.x = clamp(cam.rotation.x - e.relative.y * mouse_sens, deg_to_rad(-80), deg_to_rad(80))
