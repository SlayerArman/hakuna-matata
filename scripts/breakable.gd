extends StaticBody2D

@export var max_hp: int = 2
@export var drop_chance: float = 0.8
@export var pickup_scene: PackedScene
@export var possible_drops: Array[ItemData] = []

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var current_hp: int
var is_broken: bool = false

func _ready() -> void:
	current_hp = max_hp
	if anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("idle"):
		anim_sprite.play("idle")

func take_damage(amount: int = 1) -> void:
	if is_broken:
		return
		
	current_hp -= amount
	
	anim_sprite.modulate = Color(2, 2, 2)
	await get_tree().create_timer(0.08).timeout
	if is_instance_valid(anim_sprite):
		anim_sprite.modulate = Color(1, 1, 1)
		
	if current_hp <= 0:
		break_object()

func break_object() -> void:
	is_broken = true
	
	collision_shape.set_deferred("disabled", true)
	
	var valid_drops = possible_drops.filter(func(drop): return drop != null)
	if pickup_scene != null and valid_drops.size() > 0 and randf() <= drop_chance:
		var chosen_data: ItemData = valid_drops.pick_random()
		var drop_instance = pickup_scene.instantiate()
		drop_instance.item_data = chosen_data
		drop_instance.global_position = global_position + Vector2(0, -8)
		get_parent().call_deferred("add_child", drop_instance)
	
	if anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("break"):
		anim_sprite.play("breaking")
		await anim_sprite.animation_finished
		
	queue_free()
