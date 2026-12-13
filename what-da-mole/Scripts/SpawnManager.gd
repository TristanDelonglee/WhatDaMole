extends Node
class_name SpawnManager

# cooldown, spawn number, 

@export_category("References")
@export var _GRID: GridManager
@export var _MOLE = preload("res://Prefabs/mole.tscn")

@export_category("Parameters")
@export var _spawnCooldown: float
@export var _spawnNumber: int = 1
@export var _spawnEnabled: bool = false

var _cooldownCurrent: float

func _init() -> void:
	_cooldownCurrent = _spawnCooldown
	pass

func _process(delta: float) -> void:
	if (_spawnEnabled):
		ProcessSpawn(delta)

	pass

# Spawn a Mole and setupping it
func ProcessSpawn(delta: float):
	_cooldownCurrent -= delta
	if (_cooldownCurrent > 0):
		return

	var cellToSpawn: CellManager = null
	for n in _spawnNumber:
		cellToSpawn = _GRID.GetRandomEmptyCellCoord()
		
		var mole = _MOLE.instantiate()
		mole.get_script().SetZIndex(cellToSpawn.z_index + 0.5) # Mole zindex setup during instantiation
		cellToSpawn.SetMole(mole)

	ResetCooldown()
	pass

func ResetCooldown():
	_cooldownCurrent = _spawnCooldown
	pass
