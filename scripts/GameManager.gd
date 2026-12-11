extends Node

signal stats_updated(earned_score: int)
signal empty_action_attempted(item_type: String)

var score: int = 0
var health_kits: int = 0
var grenades: int = 0
var ammo: int = 30

var combo: int = 0
var combo_timer: Timer

func _ready() -> void:
	combo_timer = Timer.new()
	combo_timer.wait_time = 10.0
	combo_timer.one_shot = true
	combo_timer.timeout.connect(reset_combo)
	add_child(combo_timer)

func register_zombie_kill(kill_type: String = "bullet") -> int:
	combo += 1
	combo_timer.start(10.0)
	
	var base_score: int = 0
	match kill_type:
		"melee":
			base_score = randi_range(300, 800)
		"grenade":
			base_score = randi_range(400, 900)
		_:
			base_score = randi_range(500, 1000)
		
	var total_earned: int = base_score * combo
	score += total_earned
	
	stats_updated.emit(total_earned)
	return total_earned

func reset_combo() -> void:
	if combo > 0:
		combo = 0
		combo_timer.stop()
		stats_updated.emit(0)

func add_score(amount: int) -> void:
	score += amount
	stats_updated.emit(amount)

func add_health_kit(amount: int = 1) -> void:
	health_kits += amount
	stats_updated.emit(0)

func use_health_kit() -> bool:
	if health_kits > 0:
		health_kits -= 1
		stats_updated.emit(0)
		return true
	return false

func add_grenade(amount: int = 1) -> void:
	grenades += amount
	stats_updated.emit(0)

func use_grenade() -> bool:
	if grenades > 0:
		grenades -= 1
		stats_updated.emit(0)
		return true
	return false

func add_ammo(amount: int) -> void:
	ammo += amount
	stats_updated.emit(0)

func trigger_empty_feedback(item_type: String) -> void:
	empty_action_attempted.emit(item_type)
