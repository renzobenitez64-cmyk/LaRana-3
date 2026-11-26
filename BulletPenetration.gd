extends Node
# SHELF: Combat/BulletPenetration - your bullet_penetration.gd wired
@export var max_pen = 2
@export var pen_loss = 0.5
func check_pen(ray: RayCast3D, dmg: int) -> Dictionary:
	var result = {"hit": ray.get_collider(), "damage": dmg, "penetrated": false}
	if not ray.is_colliding():
		return result
	var hit = ray.get_collider()
	if hit and not hit.has_method("take_damage"):
		# wall - try penetrate
		if max_pen > 0:
			result["penetrated"] = true
			result["damage"] = int(dmg * pen_loss)
			print("Penetrated wall - dmg reduced to ", result["damage"])
	return result
