extends Area2D

@export var end_overlay: CanvasLayer
@export var main_menu_scene: String = "res://scenes/main_menu.tscn"
@export var required_score: int = 50000

var player_in_range: CharacterBody2D = null
var has_triggered: bool = false


func _ready() -> void:
	if end_overlay == null:
		end_overlay = get_node_or_null("../CanvasLayer") as CanvasLayer

	if end_overlay != null:
		end_overlay.visible = false
		end_overlay.process_mode = Node.PROCESS_MODE_ALWAYS

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(_delta: float) -> void:
	if has_triggered or player_in_range == null or not is_instance_valid(player_in_range):
		return

	if Input.is_action_just_pressed("crouch"):
		if "is_meleeing" in player_in_range and player_in_range.is_meleeing:
			return
		_check_ending_condition()


func _check_ending_condition() -> void:
	if GameManager.score >= required_score:
		trigger_game_end()
	else:
		GameManager.empty_action_attempted.emit("score")


func trigger_game_end() -> void:
	has_triggered = true

	if end_overlay != null:
		end_overlay.visible = true

	get_tree().paused = true


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body.is_in_group("player"):
		player_in_range = body as CharacterBody2D


func _on_body_exited(body: Node2D) -> void:
	if body == player_in_range:
		player_in_range = null


func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	if ResourceLoader.exists(main_menu_scene):
		get_tree().change_scene_to_file(main_menu_scene)
