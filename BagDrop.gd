extends RigidBody3D
# SHELF: Props/BagDrop - your bag_drop.gd wired
@export var cash_value = 100

func _ready():
	print(name, " dropped $", cash_value)
	add_to_group("interactable")

func interact(player):
	if player.has_node("Stats/Currency"):
		player.get_node("Stats/Currency").add_cash(cash_value)
	elif get_node_or_null("/root/Core"):
		get_node("/root/Core").add_cash(cash_value)
	print("Bag collected $", cash_value)
	queue_free()

func take_damage(_amt):
	# bags can be shot to collect faster
	interact(get_tree().get_first_node_in_group("player"))
