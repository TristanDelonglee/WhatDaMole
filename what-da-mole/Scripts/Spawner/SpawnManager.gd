extends Node
class_name SpawnManager

# cooldown, spawn number, 

@export_category("References")
@export var _grid: GridManager
@export var _beatList: Array[BeatData]

@export_category("Parameters")
@export var _spawnEnabled: bool = false
@export var _moleZindex: int = 3

var _cooldownCurrent: float
var _remainWave: int
var _beatIndexCurrent: int

func _ready() -> void:
	_beatIndexCurrent = 0
	_cooldownCurrent = _beatList[_beatIndexCurrent]._delayBetweenWaves
	_remainWave = _beatList[_beatIndexCurrent]._wavesNumber
	pass

func _process(delta: float) -> void:
	if (_spawnEnabled):
		ProcessSpawn(delta)
	pass

# Spawn a Mole and setupping it
func ProcessSpawn(delta: float):
	if (_cooldownCurrent > 0):
		_cooldownCurrent -= delta
		return
	
	if(_beatIndexCurrent >= _beatList.size()):
		_spawnEnabled = false
		GameManager.EndGame()
		return

	ProcessWave()
	pass

func ProcessWave():
	var cellToSpawn: CellManager = null
	var moleNumber: int = _beatList[_beatIndexCurrent].GetMoleNumber()
	for n in moleNumber:
		print("spawn mole")
		cellToSpawn = _grid.GetRandomEmptyCellCoord()
		if cellToSpawn == null:
			push_error("SpawnManager: cellToSpawn == null")
			break
		
		var mole = GetRandomMole().instantiate()
		mole.SetZIndex(cellToSpawn.z_index + _moleZindex) # Mole zindex setup during instantiation
		mole.SetupStats(_beatList[_beatIndexCurrent]._moleTime, _beatList[_beatIndexCurrent]._healthMole)
		cellToSpawn.SetMole(mole)

	print("beat index" + str(_beatIndexCurrent))
	_remainWave -= 1
	if (_remainWave <= 0):
		_beatIndexCurrent += 1
		# if more than last beat then endgame (win)
		if (_beatIndexCurrent >= _beatList.size()):
			return
		else:
			match _beatList[_beatIndexCurrent-1]._beatGridGrowingType:
				SpawnEnums.BeatGridGrowingType.COLUMN:
					print("COLUMN")
					_grid.IncreaseGridSize(true, false)
				SpawnEnums.BeatGridGrowingType.ROW:
					print("ROW")
					_grid.IncreaseGridSize(false, true)
				SpawnEnums.BeatGridGrowingType.BOTH:
					print("BOTH")
					_grid.IncreaseGridSize(true, true)
				SpawnEnums.BeatGridGrowingType.NONE:
					print("NONE")
					pass

			_remainWave = _beatList[_beatIndexCurrent]._wavesNumber
		
	ResetCooldown()
	pass

func GetRandomMole() -> Resource:
	var randomRate = randf_range(0, _beatList[_beatIndexCurrent].GetMoleCompositionTotalRate())
	var mole: Resource = _beatList[_beatIndexCurrent].GetMoleByRate(randomRate)
	return mole

func ResetCooldown():
	_cooldownCurrent = _beatList[_beatIndexCurrent]._delayBetweenWaves
	pass
