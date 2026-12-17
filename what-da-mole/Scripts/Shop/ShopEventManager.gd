extends Node
class_name ShopEventManager

@export_category("References")
@export var _hammer: HammerManager
@export var _grid: GridManager
@export var _spawner: SpawnManager

func ApplyStatUpgrade(stat: StatEffectData.StatType, value: float) -> void:
	match stat:
		StatEffectData.StatType.HAMMER_DAMAGE:
			if (_hammer != null):
				_hammer.IncreaseDamage(int(round(value)))

		StatEffectData.StatType.HAMMER_SIZE:
			if (_hammer != null):
				_hammer.IncreaseHammerSize(value)

		StatEffectData.StatType.HAMMER_ATTACK_SPEED:
			if (_hammer != null):
				_hammer.IncreaseReturnDuration(value)

		StatEffectData.StatType.HAMMER_MOVEMENT_SPEED:
			if (_hammer != null):
				push_warning("ShopEventManager: HAMMER_MOVEMENT_SPEED not implemented")

		StatEffectData.StatType.HAMMER_COMBO_MULTI_MAX:
			if (_hammer != null):
				push_warning("ShopEventManager: HAMMER_COMBO_MULTI_MAX not implemented")

		StatEffectData.StatType.SPAWN_RATE:
			if (_spawner != null):
				_spawner.IncreaseSpawnDelay(value)

		StatEffectData.StatType.SPAWN_MOLE_DURATION:
			if (_spawner != null):
				_spawner.IncreaseMoleDuration(value)

		StatEffectData.StatType.SPAWN_MOLE_TICKET_GAIN:
			if (_spawner != null):
				_spawner.IncreaseTicketGain(int(value))

		_:
			push_warning("ShopEventManager: StatType inconnu")
	pass

func ApplyGridUpgrade(growColumn: bool, growRow: bool) -> void:
	if (_grid == null):
		push_warning("ShopEventManager: _grid null")
		return

	_grid.IncreaseGridSize(growColumn, growRow)
	pass

func ApplyUnlockMole(molePrefab: PackedScene, spawnWeight: float, moleData: MoleData = null) -> void:
	if (_spawner == null):
		push_warning("ShopEventManager: _spawner null")
		return

	_spawner.UnlockMole(molePrefab, spawnWeight, moleData)
	pass
