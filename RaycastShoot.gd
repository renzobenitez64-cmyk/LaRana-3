extends RayCast3D
# FIXED: no spam, checks action exists
@export var damage = 25
@export var range = 100.0
func _ready():
	enabled = true
	target_position = Vector3(0,0,-range)
func _unhandled_input(e):
	if InputMap.has_action("shoot") and e.is_action_pressed("shoot"):
		shoot()
func shoot():
	force_raycast_update()
	var hit = get_collider()
	if hit:
		if hit.has_method("take_damage"):
			var pen = get_node_or_null("../../CombatLogic/BulletPenetration")
			var dmg = damage
			if pen and pen.has_method("check_pen"):
				var res = pen.check_pen(self, damage)
				dmg = res["damage"]
			hit.take_damage(dmg)
