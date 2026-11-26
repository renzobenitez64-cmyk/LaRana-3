extends Node
# SHELF: Network/NetworkManager - your network_manager.gd wired
var is_host = false
signal player_joined(id)
signal player_left(id)

func _ready():
	print("NetworkManager ready - offline mode")

func host_game():
	is_host = true
	print("Hosting - wired for later")

func join_game(ip: String):
	print("Joining", ip)
