extends Node
var bodycam: Camera3D
var orbitcam: Camera3D
var orbit_pivot

func _ready():
	bodycam = get_node_or_null("../LeanProne/Camera3D") as Camera3D
	if bodycam == null:
		bodycam = get_parent().find_child("Camera3D", true, false) as Camera3D
	orbitcam = get_parent().find_child("TestCamera", true, false) as Camera3D
	orbit_pivot = get_node_or_null("../OrbitPivot")
	if bodycam: bodycam.current = true
	if orbitcam: orbitcam.current = false

func _unhandled_input(e):
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_T:
		if bodycam and orbitcam:
			var to_orbit = bodycam.current
			bodycam.current = !to_orbit
			orbitcam.current = to_orbit
			if to_orbit and orbit_pivot and orbit_pivot.has_method("sync_to_player"):
				orbit_pivot.sync_to_player()
