extends Node2D

@export_category("References")
@export var r_cellsTab: Array[CellManager]

@export_category("Grid Parameters")
@export_range(3, 9) var _rowsNumberCurrent: int = 3
@export_range(3, 9) var _columnsNumberCurrent: int = 3
var _rowsNumberMax: int = 9
var _columnsNumberMax: int = 9

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
