extends Button

@export_file("*.tscn") var game_scene: String = "res://scenes/game.tscn"

func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(game_scene)
