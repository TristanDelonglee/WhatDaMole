@tool
class_name MoleComboBreakEffectData
extends MoleEffectData

@export_category("Combo Break")
@export var _breakOnHit: bool = true
@export var _breakOnEscape: bool = false

func OnHit(mole: MoleManager, _damage: int, context: MoleEventManager) -> void:
	if (_breakOnHit && context):
		context.BreakCombo(mole.global_position if mole else Vector2.ZERO)
	pass

func OnEscape(mole: MoleManager, context: MoleEventManager) -> void:
	if (_breakOnEscape && context):
		context.BreakCombo(mole.global_position if mole else Vector2.ZERO)
	pass
