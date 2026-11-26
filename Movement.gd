extends CharacterBody3D
@export var walk: float = 4.0
@export var sprint_speed: float = 5.2
@export var jump_force: float = 2.8
@export var mouse_sens: float = 0.003

@onready var cam: Camera3D = get_node_or_null("LeanProne/Camera3D") as Camera3D
@onready var lean_prone = get_node_or_null("LeanProne")
@onready var model = get_node_or_null("Ch15_nonPBR")
@onready var orbit_pivot: Node3D = get_node_or_null("OrbitPivot") as Node3D
@onready var orbit_cam: Camera3D = get_node_or_null("OrbitPivot/SpringArm3D/TestCamera") as Camera3D

var grav = ProjectSettings.get_setting("physics/3d/default_gravity")
var pitch: float = 0.0

func _ready():
	if cam:
		pitch = cam.rotation.x
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(e):
	if not cam: return
	if orbit_cam and orbit_cam.current: return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-e.relative.x * mouse_sens)
		pitch -= e.relative.y * mouse_sens
		pitch = clamp(pitch, deg_to_rad(-85), deg_to_rad(85))
		cam.rotation.x = pitch

func _physics_process(d):
	if not is_on_floor():
		velocity.y -= grav * d
	else:
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_force
			if lean_prone and lean_prone.stance == 2:
				lean_prone._set_stance(0)
	var input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var speed = walk
	if Input.is_action_pressed("sprint"):
		speed = sprint_speed
	if lean_prone:
		if lean_prone.stance == 1: speed = 2.0
		if lean_prone.stance == 2: speed = 1.0

	var is_orbit = orbit_cam and orbit_cam.current
	var dir: Vector3 = Vector3.ZERO
	if is_orbit and orbit_pivot:
		# Move always latched to CAMERA angle
		var ob = orbit_pivot.global_transform.basis
		dir = (ob * Vector3(input.x, 0, input.y)).normalized()
		dir.y = 0
		dir = dir.normalized()
		# GTA5 LOCKED: only lock body to camera when NOT free-looking
		if not orbit_pivot.free_look:
			rotation.y = lerp_angle(rotation.y, orbit_pivot.rotation.y, 1.0 - exp(-20.0 * d))
		# If free_look = true, body stays, camera orbits to see full skeleton
	else:
		dir = (transform.basis * Vector3(input.x, 0, input.y)).normalized()

	if dir:
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	move_and_slide()
