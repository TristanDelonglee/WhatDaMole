@tool
class_name UnlockMoleEffectData
extends ShopEffectData

@export_category("Mole Unlock")
@export var _molePrefab: PackedScene = preload("res://Prefabs/mole.tscn")
@export var _moleData: MoleData
@export var _spawnWeight: float = 0.25

func Apply(eventManager: ShopEventManager) -> void:
	if (eventManager == null):
		push_warning("UnlockMoleEffectData: eventManager null")
		return

	eventManager.ApplyUnlockMole(_molePrefab, _spawnWeight, _moleData)
	pass
