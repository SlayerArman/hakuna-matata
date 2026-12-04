extends CanvasLayer

@onready var health_kit_label: Label = $VBoxContainer/HealthKitBox/HealthKitLabel
@onready var grenade_label: Label = $VBoxContainer/GrenadeBox/GrenadeLabel
@onready var score_label: Label = $MarginContainer/ScoreLabel
@onready var empty_sound: AudioStreamPlayer = $Empty


var active_tweens: Dictionary = {}

func _ready() -> void:
	GameManager.stats_updated.connect(_update_ui)
	GameManager.empty_action_attempted.connect(_on_empty_action_attempted)
	_update_ui()

func _update_ui() -> void:
	health_kit_label.text = str(GameManager.health_kits)
	grenade_label.text = str(GameManager.grenades)
	score_label.text = "Score: " + str(GameManager.score)

func _on_empty_action_attempted(item_type: String) -> void:
	if empty_sound and empty_sound.stream:
		empty_sound.play()
		
	match item_type:
		"health_kit":
			flash_label_red(health_kit_label)
		"grenade":
			flash_label_red(grenade_label)

func flash_label_red(label: Label) -> void:
	if label == null:
		return
		
	if active_tweens.has(label) and active_tweens[label].is_valid():
		active_tweens[label].kill()
		
	label.modulate = Color(1.0, 0.2, 0.2, 1.0)
	var tween := create_tween()
	tween.tween_property(label, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.35).set_trans(Tween.TRANS_SINE)
	active_tweens[label] = tween
