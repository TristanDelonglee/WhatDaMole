@tool
class_name MoleEffectData
extends Resource

func OnSpawn(_mole: MoleManager, _context: MoleEventManager) -> void:
	pass

func OnHit(_mole: MoleManager, _damage: int, _context: MoleEventManager) -> void:
	pass

func OnDeath(_mole: MoleManager, _context: MoleEventManager) -> void:
	pass

func OnEscape(_mole: MoleManager, _context: MoleEventManager) -> void:
	pass
