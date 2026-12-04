extends Node

signal stats_updated
signal empty_action_attempted(item_type: String)

var score: int = 0
var health_kits: int = 0
var grenades: int = 0
var ammo: int = 30


func trigger_empty_feedback(item_type: String) -> void:
	empty_action_attempted.emit(item_type)

func add_score(amount: int) -> void:
	score += amount
	stats_updated.emit()

func add_health_kit(amount: int = 1) -> void:
	health_kits += amount
	stats_updated.emit()

func use_health_kit() -> bool:
	if health_kits > 0:
		health_kits -= 1
		stats_updated.emit()
		return true
	return false

func add_grenade(amount: int = 1) -> void:
	grenades += amount
	stats_updated.emit()

func use_grenade() -> bool:
	if grenades > 0:
		grenades -= 1
		stats_updated.emit()
		return true
	return false

func add_ammo(amount: int) -> void:
	ammo += amount
	stats_updated.emit()

func use_ammo(amount: int = 1) -> bool:
	if ammo >= amount:
		ammo -= amount
		stats_updated.emit()
		return true
	return false
