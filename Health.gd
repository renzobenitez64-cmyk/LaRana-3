extends Node
# SHELF: Stats/Health
@export var max_health = 100
var health = 100
signal died
signal damaged(amt)
func _ready():
	health = max_health
func take_damage(amt):
	health -= amt
	damaged.emit(amt)
	print(get_parent().get_parent().name, " HP:", health)
	if health <= 0:
		die()
func heal(amt):
	health = min(health + amt, max_health)
func die():
	died.emit()
	print(get_parent().get_parent().name, " died")
	var tracker = get_parent().get_node_or_null("Tracker")
	if tracker: tracker.on_death()
