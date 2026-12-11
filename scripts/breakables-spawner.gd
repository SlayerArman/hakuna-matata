extends Node

@export var breakable_scenes: Array[PackedScene] = []
@export var respawn_delay: float = 15.0
@export var offscreen_buffer: float = 80.0
@export var randomize_container_type: bool = true

var spawn_points: Array[Dictionary] = []
var is_quitting: bool = false

func _exit_tree() -> void:
	is_quitting = true

func _ready() -> void:
	register_initial_breakables()

func register_initial_breakables() -> void:
	var valid_scenes: Array[PackedScene] = []
	for s in breakable_scenes:
		if s != null and s.can_instantiate():
			valid_scenes.append(s)
	breakable_scenes = valid_scenes

	if breakable_scenes.is_empty():
		push_warning("BreakableSpawner: No valid breakable_scenes assigned in Inspector!")
		return

	for item in get_tree().get_nodes_in_group("breakables"):
		if not (item is Node2D):
			continue
			
		var matched_scene: PackedScene = null
		for scene in breakable_scenes:
			if scene.resource_path != "" and scene.resource_path == item.scene_file_path:
				matched_scene = scene
				break
				
		if matched_scene == null:
			matched_scene = breakable_scenes[0]
			
		var point_data := {
			"position": item.global_position,
			"scene": matched_scene
		}
		spawn_points.append(point_data)
		
		item.tree_exited.connect(_on_breakable_destroyed.bind(point_data), CONNECT_ONE_SHOT)

func _on_breakable_destroyed(point_data: Dictionary) -> void:
	if is_quitting or not is_inside_tree():
		return
		
	var tree := get_tree()
	if tree == null:
		return
		
	await tree.create_timer(respawn_delay).timeout
	if is_quitting or not is_inside_tree():
		return
		
	while is_position_in_camera(point_data["position"]):
		await tree.create_timer(1.0).timeout
		if is_quitting or not is_inside_tree():
			return
			
	spawn_breakable_at(point_data)

func spawn_breakable_at(point_data: Dictionary) -> void:
	if is_quitting or not is_inside_tree():
		return
		
	var scene_to_spawn: PackedScene = point_data["scene"]
	if randomize_container_type and breakable_scenes.size() > 0:
		scene_to_spawn = breakable_scenes.pick_random()
		
	if scene_to_spawn == null or not scene_to_spawn.can_instantiate():
		return
		
	var new_item: Node2D = scene_to_spawn.instantiate()
	new_item.global_position = point_data["position"]
	new_item.tree_exited.connect(_on_breakable_destroyed.bind(point_data), CONNECT_ONE_SHOT)
	
	call_deferred("add_child", new_item)

func is_position_in_camera(world_pos: Vector2) -> bool:
	var viewport := get_viewport()
	if viewport == null:
		return false
		
	var camera := viewport.get_camera_2d()
	if camera == null:
		return false
		
	var viewport_size := viewport.get_visible_rect().size / camera.zoom
	var cam_center := camera.get_screen_center_position()
	var visible_rect := Rect2(
		cam_center - (viewport_size * 0.5) - Vector2(offscreen_buffer, offscreen_buffer),
		viewport_size + Vector2(offscreen_buffer * 2.0, offscreen_buffer * 2.0)
	)
	
	return visible_rect.has_point(world_pos)
