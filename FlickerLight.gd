extends OmniLight3D
# FIXED: no infinite spam, only runs if in scene, low cpu
@export var flicker_speed = 0.15
@export var intensity_min = 0.5
@export var intensity_max = 1.8
var flickering = true
func _ready():
	if not is_inside_tree():
		return
	_flicker_loop()
func _flicker_loop():
	while flickering and is_inside_tree():
		light_energy = randf_range(intensity_min, intensity_max)
		await get_tree().create_timer(randf_range(0.08, flicker_speed)).timeout
func _exit_tree():
	flickering = false
