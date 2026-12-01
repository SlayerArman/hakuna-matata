extends Resource
class_name ItemData

enum ItemType { HEALTH_KIT, GRENADE, PISTOL_AMMO, ARMOR }

@export var item_name: String = "Health Kit"
@export var type: ItemType = ItemType.HEALTH_KIT
@export var amount: int = 1
@export var icon: Texture2D
@export var target_size: float = 16.0
