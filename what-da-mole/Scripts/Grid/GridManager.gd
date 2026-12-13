extends Node2D
class_name GridManager

@export_category("References")
@export var r_rowTab: Array[Node2D] = []
@export var r_cellsTab: Array[CellManager]

var r_randomGenerator : RandomNumberGenerator = RandomNumberGenerator.new()

@export_category("Grid Parameters")
@export_range(3, 9, 1) var _rowsNumberCurrent: int = 3
@export_range(3, 9, 1) var _columnsNumberCurrent: int = 3
var _rowsNumberMax: int = 7
var _columnsNumberMax: int = 7

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# r_cellsTab.resize(_rowsNumberMax * _columnsNumberMax)
	# var tabCpt : int = 0

	# var lowRowLimit : int = (_rowsNumberMax - _rowsNumberCurrent) / 2
	# var lowColumnLimit : int = (_columnsNumberMax - _columnsNumberCurrent) / 2

	# for row in r_rowTab :
	# 	var rowChildren = row.get_children()
	
	# 	# for all child of a row add him to cell tab
	# 	for child in rowChildren :
	# 		r_cellsTab[tabCpt] = child
	# 		tabCpt += 1
	# 		child.SetActive(true)
			# child.SetActive(
			# 	(tabCpt % _rowsNumberMax >= lowColumnLimit && tabCpt % _rowsNumberMax < lowColumnLimit + _columnsNumberCurrent) && 
			# 	(tabCpt / _rowsNumberMax >= lowRowLimit && tabCpt / _rowsNumberMax < lowRowLimit + _rowsNumberCurrent)
			# )

	# for i in r_rowTab.size():
	# 	r_cellsTab[i] = r_rowTab[i].CellManager # TODO : need to be delete
	for cell in r_cellsTab :
		cell.SetActive(true)
	pass

func IncreaseGridSize(column: bool, row : bool) -> void:
	if(column):
		_columnsNumberCurrent += 1
	if(row):
		_rowsNumberCurrent += 1
	pass

# Return cell to be use by spawner to create Mole in it
func GetRandomEmptyCellCoord() -> CellManager:
	var randomX: int = r_randomGenerator.randi_range(0, _rowsNumberCurrent - 1)
	var randomY: int = r_randomGenerator.randi_range(0, _columnsNumberCurrent - 1)

	return r_cellsTab[(randomY * _columnsNumberCurrent) + randomX]
