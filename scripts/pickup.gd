extends Area2D

enum ItemType { HEALTH_KIT, GRENADE, AMMO }

@export var type: ItemType = ItemType.HEALTH_KIT
@export var amount: int = 1
@export var texture: Texture2D

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	if texture:
		sprite.texture = texture
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
		
	match type:
		ItemType.HEALTH_KIT:
			GameManager.add_health_kit(amount)
		ItemType.GRENADE:
			GameManager.add_grenade(amount)
		ItemType.AMMO:
			GameManager.add_ammo(amount)
			
	queue_free()
