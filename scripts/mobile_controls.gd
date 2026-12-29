extends CanvasLayer

@export var force_show_on_desktop: bool = true
@export_file("*.tscn") var game_scene_path: String = "res://scenes/game.tscn"

func _ready() -> void:
	_update_visibility()

func _process(_delta: float) -> void:
	_update_visibility()

func _update_visibility() -> void:
	var current_scene := get_tree().current_scene
	if current_scene == null:
		visible = false
		return

	var is_game_scene: bool = (current_scene.scene_file_path == game_scene_path)
	var should_show_controls: bool = force_show_on_desktop or DisplayServer.is_touchscreen_available()
	visible = is_game_scene and should_show_controls
