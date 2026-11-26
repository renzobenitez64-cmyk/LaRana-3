extends Node3D
@export var mouse_sens: float = 0.003
@export var stick_sens: float = 2.5
@export var eye_height: float = 1.4
var yaw: float = 0.0
var pitch: float = 0.0
var free_look: bool = false
@onready var player = get_parent() as CharacterBody3D

func _ready():
	top_level = true
	if player:
		yaw = player.rotation.y
		rotation.y = yaw
		global_position = player.global_position + Vector3(0, eye_height, 0)

func _process(d):
	if player:
		global_position = player.global_position + Vector3(0, eye_height, 0)
	# CONTROLLER: Right Stick = Free orbit
	var rx = Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	var ry = Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	if abs(rx) > 0.15 or abs(ry) > 0.15:
		free_look = true
		yaw -= rx * stick_sens * d
		pitch -= ry * stick_sens * d
		pitch = clamp(pitch, deg_to_rad(-50), deg_to_rad(50))
		rotation.y = yaw
		rotation.x = pitch
	elif not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		free_look = false

func sync_to_player():
	if player:
		yaw = player.rotation.y
		pitch = 0.0
		free_look = false
		rotation.y = yaw
		rotation.x = 0.0
		global_position = player.global_position + Vector3(0, eye_height, 0)

func _unhandled_input(e):
	var testcam = get_node_or_null("SpringArm3D/TestCamera") as Camera3D
	if testcam == null or not testcam.current: return
	# PHONE: drag on screen = Free orbit
	if e is InputEventScreenDrag:
		free_look = true
		yaw -= e.relative.x * mouse_sens
		pitch -= e.relative.y * mouse_sens
		pitch = clamp(pitch, deg_to_rad(-50), deg_to_rad(50))
		rotation.y = yaw
		rotation.x = pitch
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# PC: RMB held = Free, no RMB = Locked, both move camera
		free_look = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
		yaw -= e.relative.x * mouse_sens
		pitch -= e.relative.y * mouse_sens
		pitch = clamp(pitch, deg_to_rad(-50), deg_to_rad(50))
		rotation.y = yaw
		rotation.x = pitch
