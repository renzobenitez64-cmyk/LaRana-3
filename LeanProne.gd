extends Node3D
@export var lean_shift: float = 0.45
@export var lean_angle: float = 12.0
@export var lean_time: float = 0.22
@export var stance_time: float = 0.25
@export var hold_time: float = 0.4

@onready var cam: Camera3D = get_node_or_null("Camera3D") as Camera3D
@onready var player: CharacterBody3D = get_parent() as CharacterBody3D
@onready var col: CollisionShape3D = get_parent().get_node_or_null("CollisionShape3D") as CollisionShape3D

var lean_state: int = 0
var stance: int = 0
var tween: Tween
var stance_tween: Tween
var base_cam_y: float = 1.2
var head_yaw: float = 0.0
var head_pitch: float = 0.0

var c_down: bool = false
var c_timer: float = 0.0
var c_did_prone: bool = false
var space_down: bool = false
var space_timer: float = 0.0
var space_did_stand: bool = false

func _ready():
	if cam: base_cam_y = cam.position.y

func _is_c_held() -> bool:
	return Input.is_key_pressed(KEY_C) or Input.is_joy_button_pressed(0, JOY_BUTTON_B) or Input.is_joy_button_pressed(0, JOY_BUTTON_RIGHT_STICK)

func _is_space_held() -> bool:
	return Input.is_key_pressed(KEY_SPACE) or Input.is_joy_button_pressed(0, JOY_BUTTON_A)

func _process(d):
	var c_now = _is_c_held()
	if c_now and not c_down:
		c_down = true
		c_timer = 0.0
		c_did_prone = false
	elif c_now and c_down:
		c_timer += d
		if c_timer >= hold_time and not c_did_prone:
			c_did_prone = true
			_set_stance(2)
	elif not c_now and c_down:
		if not c_did_prone and c_timer < hold_time:
			if stance == 0: _set_stance(1)
			elif stance == 1: _set_stance(0)
			elif stance == 2: _set_stance(1)
		c_down = false

	var s_now = _is_space_held()
	if s_now and stance != 0 and not space_down:
		space_down = true
		space_timer = 0.0
		space_did_stand = false
	elif s_now and space_down:
		space_timer += d
		if space_timer >= hold_time and not space_did_stand:
			space_did_stand = true
			_set_stance(0)
			# lean to get up - if you were leaning, you get up to that side, then lean clears
			lean_state = 0
			_apply_lean()
	elif not s_now and space_down:
		if not space_did_stand and space_timer < hold_time and stance != 0:
			# tap space = step up one, keep lean if you were tilted in prone
			var keep_lean = lean_state
			_set_stance(stance - 1)
			lean_state = keep_lean
			_apply_lean()
		space_down = false

func _unhandled_input(e):
	if stance == 2 and e is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		head_yaw -= e.relative.x * 0.003
		head_yaw = clamp(head_yaw, deg_to_rad(-150), deg_to_rad(150))
		head_pitch -= e.relative.y * 0.003
		head_pitch = clamp(head_pitch, deg_to_rad(-60), deg_to_rad(60))
		if cam:
			cam.rotation.y = head_yaw
			cam.rotation.x = head_pitch
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if Input.is_action_just_pressed("lean_left"): _lean(-1)
		elif Input.is_action_just_pressed("lean_right"): _lean(1)

func _lean(dir: int):
	# lean now works in prone too - tilted prone, not disabled
	if lean_state == dir: dir = 0
	lean_state = dir
	_apply_lean()

func _apply_lean():
	if tween: tween.kill()
	tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if cam:
		var shift = lean_shift * lean_state
		var angle = lean_angle * -lean_state
		# in prone, tilt is stronger, you feel the tilt on the ground
		if stance == 2:
			shift *= 1.2
			angle *= 1.5
		tween.tween_property(cam, "h_offset", shift, lean_time)
		tween.parallel().tween_property(cam, "rotation:z", deg_to_rad(angle), lean_time)

func _set_stance(new_stance: int):
	stance = new_stance
	# dont clear lean when going to prone - you can lay down while tilted
	if stance != 2:
		head_yaw = 0.0
		head_pitch = 0.0
		if cam: cam.rotation.y = 0.0
	var target_y = base_cam_y
	if stance == 1: target_y = base_cam_y - 0.4
	if stance == 2: target_y = base_cam_y - 0.85
	if stance_tween: stance_tween.kill()
	stance_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if cam:
		stance_tween.tween_property(cam, "position:y", target_y, stance_time)
	if col and col.shape is CapsuleShape3D:
		var cap = col.shape as CapsuleShape3D
		if stance == 0: cap.height = 1.8
		if stance == 1: cap.height = 1.2
		if stance == 2: cap.height = 0.6
