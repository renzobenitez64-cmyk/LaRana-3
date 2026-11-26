extends Node
# SHELF: Combat/LifecardWeapon - your lifecard_weapon.gd wired
@export var base_damage = 25
@export var fire_rate = 0.2
var can_shoot = true
@onready var ray = get_parent().get_parent().get_node_or_null("Camera3D/Combat/RaycastShoot")

func try_shoot():
	if not can_shoot: return
	can_shoot = false
	if ray:
		ray.shoot()
	await get_tree().create_timer(fire_rate).timeout
	can_shoot = true
