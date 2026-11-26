extends Node
# SHELF: Game/FlagManager - your flag_manager.gd wired
var flags = {}
signal flag_changed(key, value)

func _ready():
	print("FlagManager ready")

func set_flag(key: String, value):
	flags[key] = value
	flag_changed.emit(key, value)
	print("Flag:", key, "=", value)

func get_flag(key: String, default = false):
	return flags.get(key, default)

func has_flag(key: String) -> bool:
	return flags.has(key)
