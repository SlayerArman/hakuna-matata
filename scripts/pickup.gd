extends Area2D

@export var item_data: ItemData

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	if item_data and item_data.icon:
		sprite.texture = item_data.icon
		
		var tex_size: Vector2 = item_data.icon.get_size()
		var max_dim: float = max(tex_size.x, tex_size.y)
		if max_dim > 0:
			var scale_factor: float = item_data.target_size / max_dim
			sprite.scale = Vector2(scale_factor, scale_factor)
			
	body_entered.connect(_on_body_entered)
	
	var tween = create_tween().set_loops()
	tween.tween_property(sprite, "position:y", -3.0, 0.6).set_trans(Tween.TRANS_SINE)
	tween.tween_property(sprite, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_SINE)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player") or item_data == null:
		return
		
	match item_data.type:
		ItemData.ItemType.HEALTH_KIT:
			GameManager.add_health_kit(item_data.amount)
		ItemData.ItemType.GRENADE:
			GameManager.add_grenade(item_data.amount)
		ItemData.ItemType.PISTOL_AMMO:
			if body.has_method("add_ammo"):
				body.add_ammo(item_data.amount)
		ItemData.ItemType.ARMOR:
			if body.has_method("refill_armor"):
				body.refill_armor()
			
	queue_free()
