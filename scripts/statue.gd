extends Area2D

@export var end_overlay: Node
@export var main_menu_scene: String = "res://scenes/main_menu.tscn"
@export var required_score: int = 50000
@export var crouch_duration: float = 3.0
@export var warning_duration: float = 2.0

@onready var area: Area2D = self if self is Area2D else find_child("Area2D", true, false)
@onready var message_label: Label = find_child("MessageLabel", true, false)

var player_in_range: CharacterBody2D = null
var has_triggered: bool = false
var crouch_timer: float = 0.0
var warning_active: bool = false


func _ready():
	if end_overlay == null:
		end_overlay = find_child("CanvasLayer", true, false)

	if end_overlay != null:
		end_overlay.visible = false
		end_overlay.process_mode = Node.PROCESS_MODE_WHEN_PAUSED

	if message_label != null:
		message_label.visible = false

	if area != null:
		area.body_entered.connect(_on_area_body_entered)
		area.body_exited.connect(_on_area_body_exited)
	else:
		push_warning("No Area2D found in the Statue scene!")


func _physics_process(delta: float):
	if has_triggered or player_in_range == null or not is_instance_valid(player_in_range):
		return

	var is_player_crouching: bool = Input.is_action_pressed("crouch") and player_in_range.is_on_floor()
	if "is_meleeing" in player_in_range and player_in_range.is_meleeing:
		is_player_crouching = false

	if is_player_crouching:
		crouch_timer += delta
		if crouch_timer >= crouch_duration:
			crouch_timer = 0.0
			_check_ending_condition()
	else:
		crouch_timer = 0.0


func _check_ending_condition():
	var current_score: int = _get_current_score()
	if current_score >= required_score:
		trigger_game_end()
	else:
		show_get_more_score_warning()


func _get_current_score() -> int:
	if has_node("/root/Global") and "score" in get_node("/root/Global"):
		return get_node("/root/Global").score
	if has_node("/root/GameManager") and "score" in get_node("/root/GameManager"):
		return get_node("/root/GameManager").score

	var hud := get_tree().current_scene.get_node_or_null("Hud")
	if hud != null:
		if "score" in hud:
			return hud.score
		if "current_score" in hud:
			return hud.current_score
		if hud.has_method("get_score"):
			return hud.get_score()

	return 0


func show_get_more_score_warning():
	if warning_active or message_label == null:
		return

	warning_active = true
	message_label.text = "Get More Score"
	message_label.visible = true

	await get_tree().create_timer(warning_duration).timeout

	if is_instance_valid(message_label):
		message_label.visible = false
	warning_active = false


func trigger_game_end():
	has_triggered = true

	if end_overlay != null:
		end_overlay.visible = true

	get_tree().paused = true


func _on_area_body_entered(body: Node2D):
	if body.name == "Player" or body.is_in_group("player"):
		player_in_range = body as CharacterBody2D


func _on_area_body_exited(body: Node2D):
	if body == player_in_range:
		player_in_range = null
		crouch_timer = 0.0


func _on_restart_button_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_main_menu_button_pressed():
	get_tree().paused = false
	if ResourceLoader.exists(main_menu_scene):
		get_tree().change_scene_to_file(main_menu_scene)
