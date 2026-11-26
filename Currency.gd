extends Node
# SHELF: Stats/Currency - leaderboard var
var cash = 0
var bank = 0
signal cash_changed(v)
func add_cash(amt):
	cash += amt
	cash_changed.emit(cash)
	print("Cash:", cash)
func spend(amt) -> bool:
	if cash >= amt:
		cash -= amt
		cash_changed.emit(cash)
		return true
	return false
