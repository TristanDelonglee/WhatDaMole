@tool
class_name StatEffectData
extends ShopEffectData

enum StatType {
	HAMMER_DAMAGE,
	HAMMER_SIZE,
	HAMMER_ATTACK_SPEED,
	HAMMER_MOVEMENT_SPEED,
	HAMMER_COMBO_MULTI_MAX,
	SPAWN_RATE,
	SPAWN_MOLE_DURATION,
	SPAWN_MOLE_TICKET_GAIN
}

@export_category("Stat Upgrade")
@export var _stat: StatType = StatType.HAMMER_DAMAGE
@export var _value: float = 1.0

func Apply(eventManager: ShopEventManager) -> void:
	if (eventManager == null):
		push_warning("StatEffectData: eventManager null")
		return

	eventManager.ApplyStatUpgrade(_stat, _value)
	pass
