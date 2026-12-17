@tool
class_name MoleCrossExplosionEffectData
extends MoleEffectData

@export_category("Explosion")
@export var _damage: int = 1
@export var _explodeOnDeath: bool = true
@export var _explodeOnEscape: bool = false
@export var _fxIndex: int = -1

func OnDeath(mole: MoleManager, context: MoleEventManager) -> void:
	if (_explodeOnDeath):
		print("Explosion")
		_Explode(mole, context)
	pass

func OnEscape(mole: MoleManager, context: MoleEventManager) -> void:
	if (_explodeOnEscape):
		_Explode(mole, context)
	pass

func _Explode(mole: MoleManager, context: MoleEventManager) -> void:
	if (mole == null or context == null):
		return

	context.DamageCross(mole.GetCell(), _damage)
	if (_fxIndex >= 0):
		context.PlayFx(_fxIndex, mole.global_position)
	pass
