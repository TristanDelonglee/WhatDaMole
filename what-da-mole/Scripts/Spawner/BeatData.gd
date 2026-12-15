class_name BeatData
extends Resource

enum MoleRateType {RANDOM_RANGE, POURCENTAGE}

@export_category("Parameters")
@export var _wavesNumber: int = 2
@export var _delayBetweenWaves: float = 2
@export var _moleTime: float = 2
@export var _healthMole: int = 1
@export var _moleComposition: Array[MoleRateData]

@export_category("Mole rate Parameters")
@export var _moleNumberRateType: MoleRateType
@export var _moleNumberMin: int = 1
@export var _moleNumberMax: int = 1

@export var _moleNumberRate: Array[MoleNumberRateData]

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