@tool
class_name BeatData
extends Resource

@warning_ignore_start("UNUSED_PRIVATE_CLASS_VARIABLE")

@export_category("Parameters")
@export var _wavesNumber: int = 2
@export var _delayBetweenWaves: float = 2
@export var _moleTime: float = 2
@export var _healthMole: int = 1
@export var _moleComposition: Array[MoleRateData]

@export_category("Mole rate Parameters")
@export var _moleNumberRateType: SpawnEnums.MoleRateType:
	set(value):
		_moleNumberRateType = value
		notify_property_list_changed()

@export var _moleNumberMin: int = 1
@export var _moleNumberMax: int = 1
@export var _moleNumberRate: Array[MoleNumberRateData]

@export var _beatGridGrowingType: SpawnEnums.BeatGridGrowingType = SpawnEnums.BeatGridGrowingType.NONE

@warning_ignore_restore("UNUSED_PRIVATE_CLASS_VARIABLE")

func _validate_property(property: Dictionary) -> void:
	if _moleNumberRateType == SpawnEnums.MoleRateType.RANDOM_RANGE:
		if property.name == "_moleNumberRate":
			property.usage &= ~PROPERTY_USAGE_EDITOR
	elif _moleNumberRateType == SpawnEnums.MoleRateType.POURCENTAGE:
		if property.name == "_moleNumberMin" or property.name == "_moleNumberMax":
			property.usage &= ~PROPERTY_USAGE_EDITOR

func GetMoleNumberTotalRate() -> float:
	var totalRate: float = 0
	for n in _moleNumberRate:
		totalRate += n._rate
	return totalRate

func GetMoleNumberByRate(rate: float) -> int:
	var currentRate: float = 0
	for n in _moleNumberRate:
		currentRate += n._rate
		if (rate <= currentRate):
			return n._moleNumber
	return 0

func GetMoleNumber() -> int:
	if (_moleNumberRateType == SpawnEnums.MoleRateType.RANDOM_RANGE):
		return randi_range(_moleNumberMin, _moleNumberMax)
	else:
		return GetMoleNumberByRate(randf_range(0, GetMoleNumberTotalRate()))

func GetMoleCompositionTotalRate() -> float:
	var totalRate: float = 0
	for n in _moleComposition:
		totalRate += n._spawnRate
	return totalRate

func GetMoleByRate(rate: float) -> Resource:
	var currentRate: float = 0
	for n in _moleComposition:
		currentRate += n._spawnRate
		if (rate <= currentRate):
			return n._molePrefab
	return null
