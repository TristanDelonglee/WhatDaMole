@tool
extends Node2D
class_name CellManager

signal e_moleRemoved(cell: CellManager)

var r_moleManager: MoleManager = null

@export_category("Grid Parameters")
@export var _enabled: bool = false

func SetActive(enabled: bool) -> void:
	_enabled = enabled
	visible = enabled
	if (enabled):
		modulate = Color.WHITE
	else:
		modulate = Color.BLACK

func HasMole() -> bool:
	return r_moleManager != null

func SetMole(mole: Node2D) -> void:
	if r_moleManager != null:
		push_warning("CellManager: tentative d'ajout d'une taupe sur une cellule déjà occupée")
		mole.queue_free()
		return

	add_child(mole)
	r_moleManager = mole as MoleManager
	r_moleManager.tree_exiting.connect(_on_mole_tree_exiting)
	r_moleManager.StartCooldown()

func _on_mole_tree_exiting() -> void:
	r_moleManager = null
	if _enabled:
		e_moleRemoved.emit(self)
