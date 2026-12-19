extends CanvasLayer

@onready var health_kit_label: Label = $VBoxContainer/HealthKitBox/HealthKitLabel
@onready var grenade_label: Label = $VBoxContainer/GrenadeBox/GrenadeLabel
@onready var score_label: RichTextLabel = $MarginContainer/ScoreLabel
@onready var empty_sound: AudioStreamPlayer = $Empty

var active_tweens: Dictionary = {}
var last_earned_text: String = ""
var earned_clear_tween: Tween
var score_shake_tween: Tween
var score_base_pos: Vector2

func _ready() -> void:
	GameManager.stats_updated.connect(_update_ui)
	GameManager.empty_action_attempted.connect(_on_empty_action_attempted)
	_update_ui(0)

func _update_ui(earned_score: int = 0) -> void:
	health_kit_label.text = str(GameManager.health_kits)
	grenade_label.text = str(GameManager.grenades)
	
	if earned_score > 0:
		last_earned_text = " [color=#FFD700]+" + str(earned_score) + "[/color]"
		if earned_clear_tween != null and earned_clear_tween.is_valid():
			earned_clear_tween.kill()
		earned_clear_tween = create_tween()
		earned_clear_tween.tween_interval(1.5)
		earned_clear_tween.tween_callback(func():
			last_earned_text = ""
			_refresh_score_text()
		)
	elif GameManager.combo == 0:
		last_earned_text = ""
		
	_refresh_score_text()

func _refresh_score_text() -> void:
	var text_str := "Score: " + str(GameManager.score)
	if GameManager.combo > 1:
		text_str += "  [color=#FFD700](" + str(GameManager.combo) + "x)[/color]"
	text_str += last_earned_text
	score_label.text = text_str

func _on_empty_action_attempted(item_type: String) -> void:
	if empty_sound and empty_sound.stream:
		empty_sound.play()
		
	match item_type:
		"health_kit":
			flash_label_red(health_kit_label)
		"grenade":
			flash_label_red(grenade_label)
		"score":
			shake_score_red()

func flash_label_red(label: Control) -> void:
	if label == null:
		return
		
	if active_tweens.has(label) and active_tweens[label].is_valid():
		active_tweens[label].kill()
		
	label.modulate = Color(1.0, 0.2, 0.2, 1.0)
	var tween := create_tween()
	tween.tween_property(label, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.35).set_trans(Tween.TRANS_SINE)
	active_tweens[label] = tween

func shake_score_red() -> void:
	if score_label == null:
		return
		
	flash_label_red(score_label)
	
	if score_shake_tween != null and score_shake_tween.is_valid():
		score_shake_tween.kill()
		score_label.position = score_base_pos
	else:
		score_base_pos = score_label.position
		
	score_shake_tween = create_tween()
	score_shake_tween.tween_property(score_label, "position:x", score_base_pos.x + 6.0, 0.04)
	score_shake_tween.tween_property(score_label, "position:x", score_base_pos.x - 6.0, 0.05)
	score_shake_tween.tween_property(score_label, "position:x", score_base_pos.x + 4.0, 0.05)
	score_shake_tween.tween_property(score_label, "position:x", score_base_pos.x - 4.0, 0.05)
	score_shake_tween.tween_property(score_label, "position:x", score_base_pos.x, 0.04)
