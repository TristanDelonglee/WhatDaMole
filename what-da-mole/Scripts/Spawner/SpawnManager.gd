extends Node
class_name SpawnManager

# cooldown, spawn number, 

@export_category("References")
@export var _grid: GridManager
@export var _moleEventManager: MoleEventManager
@export var _beatList: Array[BeatData]

@export_category("Parameters")
@export var _spawnEnabled: bool = false
@export var _moleZindex: int = 3
@export var _startDelay: float = 8.0

var _cooldownCurrent: float
var _remainWave: int
var _beatIndexCurrent: int

# Shop modificators
var _unlockedMoles: Array[MoleRateData] = []
var _delayBetweenWavesShopIncrease: float = 0.0
var _ticketMoleShopIncrease: int = 0
var _moleTimeShopIncrease: float = 0.0

signal wavenature(a)

func _ready() -> void:
	_beatIndexCurrent = 0
	_cooldownCurrent = _beatList[_beatIndexCurrent]._delayBetweenWaves + _delayBetweenWavesShopIncrease
	_remainWave = _beatList[_beatIndexCurrent]._wavesNumber
	GameManager.e_endGame.connect(LockSpawn)
	pass

func _process(delta: float) -> void:
	if(!_spawnEnabled): return

	ProcessStartDelay(delta)
	if (_startDelay <= 0):
		ProcessSpawn(delta)
	pass

func ProcessStartDelay(delta: float):
	_startDelay -= delta
	pass

# Spawn a Mole and setupping it
func ProcessSpawn(delta: float):
	if (_cooldownCurrent > 0):
		_cooldownCurrent -= delta
		return
	
	if (_beatIndexCurrent >= _beatList.size()):
		GameManager.EndGame()
		return

	ProcessWave()
	pass

func ProcessWave():
	wavenature.emit("game")
	var cellToSpawn: CellManager = null
	var moleNumber: int = _beatList[_beatIndexCurrent].GetMoleNumber()
	print("SpawnManager(ProcessWave): " + str(moleNumber))
	for n in moleNumber:
		cellToSpawn = _grid.GetRandomEmptyCellCoord()
		if (cellToSpawn == null):
			push_error("SpawnManager: cellToSpawn is null")
			break
		
		var moleRateData: MoleRateData = GetRandomMole()
		if (moleRateData == null or moleRateData._molePrefab == null):
			push_error("SpawnManager: moleRateData is null")
			break

		var mole := moleRateData._molePrefab.instantiate() as MoleManager
		mole.SetZIndex(cellToSpawn.z_index + _moleZindex) # Mole zindex setup during instantiation
		
		mole.Setup(
			moleRateData._moleData,
			_beatList[_beatIndexCurrent]._moleTime + _moleTimeShopIncrease,
			_beatList[_beatIndexCurrent]._healthMole,
			_ticketMoleShopIncrease,
			_moleEventManager
		)
		cellToSpawn.SetMole(mole)
		pass
	pass

	print("beat index" + str(_beatIndexCurrent))
	_remainWave -= 1
	if (_remainWave <= 0):
		_beatIndexCurrent += 1

		# if more than last beat then endgame (win)
		if (_beatIndexCurrent >= _beatList.size() || GameManager._ticketNumberCurrent <= 0):
			_spawnEnabled = false
			return
		else:
			if _beatList[_beatIndexCurrent]._moleNumberMax == 0:
				wavenature.emit("shop")
				pass
				
			match _beatList[_beatIndexCurrent - 1]._beatGridGrowingType:
				SpawnEnums.BeatGridGrowingType.COLUMN:
					_grid.IncreaseGridSize(true, false)
				SpawnEnums.BeatGridGrowingType.ROW:
					_grid.IncreaseGridSize(false, true)
				SpawnEnums.BeatGridGrowingType.BOTH:
					_grid.IncreaseGridSize(true, true)
				SpawnEnums.BeatGridGrowingType.NONE:
					pass

			_remainWave = _beatList[_beatIndexCurrent]._wavesNumber
			
	ResetCooldown()
	pass

func GetRandomMole() -> MoleRateData:
	var beat: BeatData = _beatList[_beatIndexCurrent]
	var beatRate: float = beat.GetMoleCompositionTotalRate()
	var unlockedRate: float = 0.0
	for moleData in _unlockedMoles:
		unlockedRate += moleData._spawnRate

	var randomRate: float = randf_range(0.0, beatRate + unlockedRate)
	if (randomRate <= beatRate):
		return beat.GetMoleByRate(randomRate)

	var currentRate: float = beatRate
	for moleData in _unlockedMoles:
		currentRate += moleData._spawnRate
		if (randomRate <= currentRate):
			return moleData
	return null

func ResetCooldown():
	_cooldownCurrent = _beatList[_beatIndexCurrent]._delayBetweenWaves + _delayBetweenWavesShopIncrease
	pass

func LockSpawn():
	_spawnEnabled = false
	pass


# Shop
func IncreaseSpawnDelay(delay: float) -> void:
	_delayBetweenWavesShopIncrease += delay
	pass

func IncreaseMoleDuration(moleTime: float):
	_moleTimeShopIncrease += moleTime
	pass

func IncreaseTicketGain(ticketIncrease: int):
	_ticketMoleShopIncrease += ticketIncrease
	pass

func UnlockMole(molePrefab: PackedScene, spawnWeight: float, moleData: MoleData = null) -> void:
	if molePrefab == null or spawnWeight <= 0.0:
		return

	for rateData in _unlockedMoles:
		if (rateData._molePrefab == molePrefab && rateData._moleData == moleData):
			rateData._spawnRate += spawnWeight
			return

	var newMole := MoleRateData.new()
	newMole._molePrefab = molePrefab
	newMole._moleData = moleData
	newMole._spawnRate = spawnWeight
	_unlockedMoles.append(newMole)
	pass
