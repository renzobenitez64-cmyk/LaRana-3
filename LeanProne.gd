extends Node3D
@export var lean_shift: float = 0.45
@export var lean_angle: float = 12.0
@export var lean_time: float = 0.22
@export var stance_time: float = 0.25

@onready var cam: Camera3D = get_node_or_null("Camera3D") as Camera3D
@onready var player: CharacterBody3D = get_parent() as CharacterBody3D
@onready var col: CollisionShape3D = get_parent().get_node_or_null("CollisionShape3D") as CollisionShape3D

var lean_state: int = 0
var stance: int = 0
var tween: Tween
var stance_tween: Tween
var base_cam_y: float = 1.2

func _ready():
	if cam:
		base_cam_y = cam.position.y

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if Input.is_action_just_pressed("lean_left"):
			_lean(-1)
		elif Input.is_action_just_pressed("lean_right"):
			_lean(1)
		elif e.keycode == KEY_C:
			# BLOCK crouch in air
			if player and not player.is_on_floor(): return
			_set_stance(0 if stance == 1 else 1)
		elif e.keycode == KEY_Z:
			if player and not player.is_on_floor(): return
			_set_stance(0 if stance == 2 else 2)

func _lean(dir: int):
	if stance == 2: dir = 0
	if lean_state == dir: dir = 0
	lean_state = dir
	if tween: tween.kill()
	tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if cam:
		tween.tween_property(cam, "h_offset", lean_shift * dir, lean_time)
		tween.parallel().tween_property(cam, "rotation:z", deg_to_rad(lean_angle * -dir), lean_time)

func _set_stance(new_stance: int):
	stance = new_stance
	if stance == 2 and lean_state != 0:
		lean_state = 0
		if cam:
			cam.h_offset = 0
			cam.rotation.z = 0
	# Now we move CAMERA y, not LeanProne - no more jumping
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
