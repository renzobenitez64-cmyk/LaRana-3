extends Node
# SHELF: Stats/StatsManager - your stats_manager.gd wired - master
var total_kills = 0
var total_cash = 0
var total_deaths = 0

func _ready():
	print("StatsManager ready - master leaderboard")

func add_kill():
	total_kills += 1
	print("StatsManager - total kills:", total_kills)

func add_death():
	total_deaths += 1

func add_cash(amt):
	total_cash += amt
	print("StatsManager - total cash:", total_cash)

func get_rating() -> float:
	if total_deaths == 0: return float(total_kills * 100)
	return float(total_kills) / float(total_deaths) * 100.0
