extends StaticBody3D
# SHELF: Props/TargetBean - damage detectable in Output
@export var max_health = 100
var health = 100
func _ready():
	health = max_health
	print(name, " ready - HP:", health)
func take_damage(amt):
	health -= amt
	print(">>> ", name, " took", amt, "dmg - HP:", health, "/", max_health)
	if health <= 0:
		die()
func die():
	print(">>> ", name, " DESTROYED - respawning")
	health = max_health
	var t = create_tween()
	t.tween_property(self, "scale", Vector3(0.8,0.8,0.8), 0.1)
	t.tween_property(self, "scale", Vector3(1,1,1), 0.1)
	# give rewards
	var core = get_node_or_null("/root/Core")
	if core:
		core.add_cash(50)
		core.add_kill()
