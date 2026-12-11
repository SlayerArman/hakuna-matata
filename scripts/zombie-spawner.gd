extends Node2D

@export var zombie_scenes: Array[PackedScene] = []
@export var respawn_delay: float = 10.0
@export var max_alive_zombies: int = 20
@export var offscreen_buffer: float = 80.0
@export var randomize_zombie_type: bool = true

var spawn_points: Array[Dictionary] = []

func _ready() -> void:
	await get_tree().process_frame
	register_initial_zombies()

func register_initial_zombies() -> void:
	for zombie in get_tree().get_nodes_in_group("enemies"):
		var matched_scene: PackedScene = null
		for scene in zombie_scenes:
			if scene != null and scene.resource_path == zombie.scene_file_path:
				matched_scene = scene
				break
				
		if matched_scene == null and zombie_scenes.size() > 0:
			matched_scene = zombie_scenes[0]
			
		if matched_scene != null:
			var point_data := {
				"position": zombie.global_position,
				"scene": matched_scene
			}
			spawn_points.append(point_data)
			
			zombie.tree_exited.connect(_on_zombie_died.bind(point_data))

func _on_zombie_died(point_data: Dictionary) -> void:
	if not is_inside_tree():
		return
		
	await get_tree().create_timer(respawn_delay).timeout
	if not is_inside_tree():
		return
		
	while is_position_in_camera(point_data["position"]) or get_tree().get_nodes_in_group("enemies").size() >= max_alive_zombies:
		await get_tree().create_timer(1.0).timeout
		if not is_inside_tree():
			return
			
	spawn_zombie_at(point_data)

func spawn_zombie_at(point_data: Dictionary) -> void:
	var scene_to_spawn: PackedScene = point_data["scene"]
	if randomize_zombie_type and zombie_scenes.size() > 0:
		var valid_scenes = zombie_scenes.filter(func(s): return s != null)
		if valid_scenes.size() > 0:
			scene_to_spawn = valid_scenes.pick_random()
			
	var new_zombie: Node2D = scene_to_spawn.instantiate()
	new_zombie.global_position = point_data["position"]
	
	new_zombie.tree_exited.connect(_on_zombie_died.bind(point_data))
	
	get_parent().add_child(new_zombie)

func is_position_in_camera(world_pos: Vector2) -> bool:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return false
		
	var viewport_size := get_viewport_rect().size / camera.zoom
	var cam_center := camera.get_screen_center_position()
	var visible_rect := Rect2(
		cam_center - (viewport_size * 0.5) - Vector2(offscreen_buffer, offscreen_buffer),
		viewport_size + Vector2(offscreen_buffer * 2.0, offscreen_buffer * 2.0)
	)
	
	return visible_rect.has_point(world_pos)
