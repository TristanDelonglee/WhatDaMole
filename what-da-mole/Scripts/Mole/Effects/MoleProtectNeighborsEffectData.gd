@tool
class_name MoleProtectNeighborsEffectData
extends MoleEffectData

@export_category("Protection")
@export var _includeDiagonals: bool = false

func Protects(context: MoleEventManager, protector: MoleManager, target: CellManager) -> bool:
	if (context == null || protector == null || target == null):
		return false

	var protectorCell := protector.GetCell()
	if (protectorCell == null || protectorCell == target):
		return false

	return context.GetAdjacentCells(protectorCell, _includeDiagonals).has(target)
