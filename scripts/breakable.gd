extends StaticBody2D

@export var max_hp: int = 2
@export var drop_chance: float = 0.8
@export var possible_drops: Array[PackedScene] = []

var current_hp: int

func _ready() -> void:
	current_hp = max_hp

func take_damage(amount: int = 1) -> void:
	current_hp -= amount
	if current_hp <= 0:
		break_object()

func break_object() -> void:
	if possible_drops.size() > 0 and randf() <= drop_chance:
		var chosen_scene: PackedScene = possible_drops.pick_random()
		var drop_instance: Node2D = chosen_scene.instantiate()
		drop_instance.global_position = global_position + Vector2(0, -8)
		
		get_parent().call_deferred("add_child", drop_instance)
		
	queue_free()
