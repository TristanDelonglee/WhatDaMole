@tool
class_name ShopItemData
extends Resource

@warning_ignore_start("UNUSED_PRIVATE_CLASS_VARIABLE")

@export_category("Informations")
@export var _displayName: String = ""
@export_multiline var _description: String = ""
@export var _icon: Texture2D

@export_category("Shop Parameters")
@export var _price: int = 10
@export var _effects: Array[ShopEffectData] = []

@warning_ignore_restore("UNUSED_PRIVATE_CLASS_VARIABLE")

func Apply(eventManager: ShopEventManager) -> void:
	if (eventManager == null):
		push_warning("ShopItemData: eventManager null")
		return

	for effect in _effects:
		if (effect != null):
			effect.Apply(eventManager)
	pass
