extends Node2D
class_name CellManager

var r_moleManager # : MoleManager

@export_category("Grid Parameters")
@export var _enabled: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _SetActive(enabled: bool) -> void:
	_enabled = enabled
	pass

func _SetMole() -> void:
	pass