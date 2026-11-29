extends CanvasLayer

@onready var health_kit_label: Label = $MarginContainer/HBoxContainer/HealthKitBox/HealthKitLabel
@onready var grenade_label: Label = $MarginContainer/HBoxContainer/GrenadeBox/GrenadeLabel
@onready var score_label: Label = $MarginContainer/HBoxContainer/ScoreLabel

func _ready() -> void:
	GameManager.stats_updated.connect(_update_ui)
	_update_ui()

func _update_ui() -> void:
	health_kit_label.text = str(GameManager.health_kits)
	grenade_label.text = str(GameManager.grenades)
	score_label.text = "Score: " + str(GameManager.score)
