@tool
extends Node2D
class_name GridManager

@export_category("Nodes")
@export var MainGameScene : Node2D


@export_category("References")
@export var r_rowTab: Array[Node2D] = []
@export var r_cellsTab: Array[CellManager]
var r_enabledCellsTab: Array[CellManager]

var r_randomGenerator: RandomNumberGenerator = RandomNumberGenerator.new()

@export_category("Grid Parameters")
@export var _rowsNumberMax: int = 7
@export var _columnsNumberMax: int = 7
@export var _rowsNumberCurrent: int = 3
@export var _columnsNumberCurrent: int = 3

@export_category("Grid Generation")
@export var _cellScene: PackedScene = preload("res://Prefabs/Cell.tscn")
@export var _cellFootprint := Vector2(100.0, 60.0)
@export var _cellGap := Vector2.ZERO
@export var _gridOffset := Vector2.ZERO
@export var _centerGrid := true
@export var _baseZIndex := 0
@export var _rowZIndexStep := 10

@export_tool_button("Generate Grid", "Callable")
@warning_ignore("UNUSED_PRIVATE_CLASS_VARIABLE")
var _generateGridButton = GenerateGrid

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not Engine.is_editor_hint():
		for cell in r_cellsTab:
			if not cell.e_moleRemoved.is_connected(_on_cell_mole_removed):
				cell.e_moleRemoved.connect(_on_cell_mole_removed)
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
	if r_enabledCellsTab.is_empty():
		return null

	var random: int = r_randomGenerator.randi_range(0, r_enabledCellsTab.size() - 1)
	var spawnCell: CellManager = r_enabledCellsTab[random]
	r_enabledCellsTab.remove_at(random)
	return spawnCell

func UpdateEnabledCells() -> void:
	r_enabledCellsTab.clear()
	var activeRows: int = clampi(
		_rowsNumberCurrent, 1, _rowsNumberMax
	)
	var activeColumns: int = clampi(
		_columnsNumberCurrent, 1, _columnsNumberMax
	)

	@warning_ignore("integer_division")
	var firstRow: int = (_rowsNumberMax - activeRows) / 2
	@warning_ignore("integer_division")
	var firstColumn: int = (_columnsNumberMax - activeColumns) / 2

	for index in range(r_cellsTab.size()):
		@warning_ignore("integer_division")
		var row: int = index / _columnsNumberMax
		var column: int = index % _columnsNumberMax

		var isActive := (
			row >= firstRow
			and row < firstRow + activeRows
			and column >= firstColumn
			and column < firstColumn + activeColumns
		)

		var cell := r_cellsTab[index]
		cell.SetActive(isActive)

		if isActive and not cell.HasMole():
			r_enabledCellsTab.append(cell)
	pass

# Retourne les coordonnées (x = colonne, y = ligne) d'une cellule, ou (-1, -1) si introuvable
func GetCellCoords(cell: CellManager) -> Vector2i:
	var index := r_cellsTab.find(cell)
	if (index < 0 or _columnsNumberMax <= 0):
		return Vector2i(-1, -1)
	@warning_ignore("integer_division")
	return Vector2i(index % _columnsNumberMax, index / _columnsNumberMax)

# Retourne la cellule active à (row, column), ou null si hors limites / inactive
func GetCellAt(row: int, column: int) -> CellManager:
	if (row < 0 or row >= _rowsNumberMax or column < 0 or column >= _columnsNumberMax):
		return null
	var index := row * _columnsNumberMax + column
	if (index < 0 or index >= r_cellsTab.size()):
		return null
	var cell := r_cellsTab[index]
	if (cell == null or not cell._enabled):
		return null
	return cell

# Retourne les cellules actives adjacentes (en croix par défaut, ou avec les diagonales)
func GetAdjacentCells(cell: CellManager, includeDiagonals: bool = false) -> Array[CellManager]:
	var result: Array[CellManager] = []
	var coords := GetCellCoords(cell)
	if (coords.x < 0):
		return result

	var directions: Array[Vector2i] = [
		Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT
	]
	if (includeDiagonals):
		directions.append_array([
			Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)
		])

	for dir in directions:
		var neighbor := GetCellAt(coords.y + dir.y, coords.x + dir.x)
		if (neighbor != null):
			result.append(neighbor)
	return result

# Generation grid tool
func GenerateGrid() -> void:
	if not Engine.is_editor_hint():
		return

	if _cellScene == null:
		push_error("GridManager: _cellScene null")
		return

	var cellsRoot := get_node_or_null(^"Cells") as Node2D
	if cellsRoot == null:
		cellsRoot = Node2D.new()
		cellsRoot.name = "Cells"
		add_child(cellsRoot)
		cellsRoot.owner = get_tree().edited_scene_root
	else:
		for child in cellsRoot.get_children():
			cellsRoot.remove_child(child)
			child.free()

	r_rowTab.clear()
	r_cellsTab.clear()
	r_enabledCellsTab.clear()

	var stride := _cellFootprint + _cellGap
	var halfGridSpan := Vector2.ZERO

	if _centerGrid:
		halfGridSpan = Vector2(
			(_columnsNumberMax - 1) * stride.x,
			(_rowsNumberMax - 1) * stride.y
		) * 0.5

	for rowIndex in range(_rowsNumberMax):
		var row := Node2D.new()
		row.name = "Row%d" % (rowIndex + 1)
		row.position = _gridOffset + Vector2(
			0.0,
			rowIndex * stride.y - halfGridSpan.y
		)
		row.z_index = _baseZIndex + rowIndex * _rowZIndexStep

		cellsRoot.add_child(row)
		row.owner = get_tree().edited_scene_root
		r_rowTab.append(row)

		for columnIndex in range(_columnsNumberMax):
			var cell := _cellScene.instantiate() as CellManager
			if cell == null:
				push_error("GridManager: _cellScene root isn't CellManager")
				return

			cell.name = "Cell_%d_%d" % [rowIndex + 1, columnIndex + 1]
			cell.position = Vector2(
				columnIndex * stride.x - halfGridSpan.x,
				0.0
			)

			row.add_child(cell)
			cell.owner = get_tree().edited_scene_root
			r_cellsTab.append(cell)

	notify_property_list_changed()
	pass

# events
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

func _on_cell_mole_removed(cell: CellManager) -> void:
	if not r_enabledCellsTab.has(cell):
		r_enabledCellsTab.append(cell)
