@tool
class_name GridEffectData
extends ShopEffectData

@export_category("Grid Upgrade")
@export var _growColumn: bool = false
@export var _growRow: bool = false

func Apply(eventManager: ShopEventManager) -> void:
	if (eventManager == null):
		push_warning("GridEffectData: eventManager null")
		return

	eventManager.ApplyGridUpgrade(_growColumn, _growRow)
	pass
