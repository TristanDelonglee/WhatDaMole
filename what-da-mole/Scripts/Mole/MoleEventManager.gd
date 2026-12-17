extends Node
class_name MoleEventManager

signal e_comboBreak

@export_category("References")
@export var _grid: GridManager
@export var _fxWindow: Control

func GetAdjacentCells(cell: CellManager, includeDiagonals: bool = false) -> Array[CellManager]:
	if (_grid == null || cell == null):
		return []
	return _grid.GetAdjacentCells(cell, includeDiagonals)

# Explosive Mole
func DamageCross(centerCell: CellManager, damage: int) -> void:
	if (centerCell == null || damage <= 0):
		return

	for neighbor in GetAdjacentCells(centerCell, false):
		if (neighbor.HasMole() && neighbor.r_moleManager != null):
			neighbor.r_moleManager.TakeDamage(damage)
	pass

# Support Mole
func IsProtected(targetCell: CellManager) -> bool:
	if (_grid == null || targetCell == null):
		return false

	for cell in _grid.r_cellsTab:
		if (cell == null || !cell.HasMole()):
			continue
		var mole: MoleManager = cell.r_moleManager
		if (mole == null || mole.IsDead()):
			continue
		if (mole.ProtectsCell(targetCell)):
			return true
	return false

# Negative Mole
func BreakCombo(position: Vector2 = Vector2.ZERO) -> void:
	GameManager.PenalizeComboNegaMole()
	e_comboBreak.emit()
	if (_fxWindow != null && _fxWindow.has_method("_face_hit")):
		_fxWindow.call("_face_hit")
	pass

func ModifyTickets(amount: int) -> void:
	if (amount > 0):
		GameManager.TicketGain(amount)
	pass

func PlayFx(fxIndex: int, pos: Vector2) -> void:
	if (_fxWindow != null && _fxWindow.has_method("_playfx")):
		_fxWindow.call("_playfx", fxIndex, pos)
	pass
