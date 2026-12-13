extends Node2D
class_name GridManager

@export_category("References")
@export var r_rowTab: Array[Node2D] = []
@export var r_cellsTab: Array[CellManager]
var r_enabledCellsTab: Array[CellManager]

var r_randomGenerator: RandomNumberGenerator = RandomNumberGenerator.new()

@export_category("Grid Parameters")
@export_range(3, 7, 1) var _rowsNumberCurrent: int = 3
@export_range(3, 7, 1) var _columnsNumberCurrent: int = 3
var _rowsNumberMax: int = 7
var _columnsNumberMax: int = 7

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	UpdateEnabledCells()
	pass

func IncreaseGridSize(column: bool, row: bool) -> void:
	if (column && _columnsNumberCurrent < _columnsNumberMax):
		_columnsNumberCurrent += 1
	if (row && _rowsNumberCurrent < _rowsNumberMax):
		_rowsNumberCurrent += 1

	UpdateEnabledCells()
	pass

# Return cell to be use by spawner to create Mole in it
func GetRandomEmptyCellCoord() -> CellManager:
	var enabledCellsTabSize = r_enabledCellsTab.size()
	var random: int = r_randomGenerator.randi_range(0, enabledCellsTabSize - 1)

	return r_enabledCellsTab[random]

func UpdateEnabledCells():
	var tabCpt: int = 0
	@warning_ignore("integer_division")
	var lowRowLimit: int = (_rowsNumberMax - _rowsNumberCurrent) / 2
	@warning_ignore("integer_division")
	var lowColumnLimit: int = (_columnsNumberMax - _columnsNumberCurrent) / 2
	for cell in r_cellsTab:
		@warning_ignore("integer_division")
		if ((tabCpt % _rowsNumberMax >= lowColumnLimit && tabCpt % _rowsNumberMax < lowColumnLimit + _columnsNumberCurrent) &&
			(tabCpt / _rowsNumberMax >= lowRowLimit && tabCpt / _rowsNumberMax < lowRowLimit + _rowsNumberCurrent)):
			cell.SetActive(true)
			r_enabledCellsTab.push_back(cell)
		else:
			cell.SetActive(false)
		tabCpt += 1
	pass


func _on_increase_row_button_button_down() -> void:
	IncreaseGridSize(false, true)
	print("IncreaseGridSize row")
	pass

func _on_increase_column_button_button_down() -> void:
	IncreaseGridSize(true, false)
	print("IncreaseGridSize column")
	pass
func _on_increase_all_button_button_down() -> void:
	IncreaseGridSize(true, true)
	print("IncreaseGridSize both")
	pass
