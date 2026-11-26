extends StaticBody3D
# SHELF: Props/Safe - your safe.gd wired
@export var max_health = 200
var health = 200
@export var bag_scene: PackedScene

func _ready():
	health = max_health
	print("Safe ready - HP:", health)

func take_damage(amt):
	health -= amt
	print("Safe HP:", health)
	if health <= 0:
		open_safe()

func open_safe():
	print("Safe opened - dropping bag")
	if bag_scene:
		var bag = bag_scene.instantiate()
		bag.global_position = global_position + Vector3(0,1,0)
		get_parent().add_child(bag)
	else:
		# fallback - give cash directly
		var core = get_node_or_null("/root/Core")
		if core: core.add_cash(500)
	if get_node_or_null("/root/FlagManager"):
		get_node("/root/FlagManager").set_flag("safe_opened", true)
	queue_free()
