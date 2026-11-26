extends Node
# SHELF: Stats/Tracker - kill rating
var kills = 0
var deaths = 0
var streak = 0
func on_kill():
	kills += 1
	streak += 1
	print("KILL - K/D:", get_kd(), " Rating:", get_rating())
func on_death():
	deaths += 1
	streak = 0
	print("DEATH - K/D:", get_kd())
func get_kd() -> float:
	if deaths == 0: return float(kills)
	return float(kills) / float(deaths)
func get_rating() -> float:
	return kills * 100.0 - deaths * 25.0 + streak * 10.0
