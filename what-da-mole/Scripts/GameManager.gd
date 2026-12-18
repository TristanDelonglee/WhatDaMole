extends Node


@export_category("Game Parameters")
@export var _GAME_DURATION: float = 1800
var mouse_sensitivity: float = 1.0

@export_category("Game Statistiques")
@export var _TICKET_NUMBER: int
@export var _playerTickets: int

@export_category("Game References")
# @export var _GRID: Node2D
# @export var _SPAWNER: Node

@export_category("Combo Parameters")
@export var _comboNbMax: int = 10
@export var _comboGap: float = 30.0
@export var _comboGainPerMole: float = 12.0
@export var _comboDecayPerSecond: float = 4.0
@export var _comboPenaltyEscape: float = 15.0
@export var _comboPenaltyMiss: float = 20.0
@export var _comboPenaltyNegaMole: float = 50.0

var _ticketNumberCurrent: int = 500
var _gameDurationCurrent: float = 500
var _comboCurrent: float = 0.0
var _isEnd: bool = false

@export_category("Sounds")
@export var _ticketGainSound: SoundData
@export var _victorySound: SoundData
@export var _defeatSound: SoundData

# Game events
signal e_ticketUpdate
signal e_endGame
signal e_comboUpdate


func _ready() -> void:
	_isEnd = false
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), false)
	AudioServer.set_bus_mute(AudioServer.get_bus_index("UI"), false)
	AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), false)
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Ambiance"), false)

	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	_playerTickets = 0
	_comboCurrent = 0.0

	_ticketNumberCurrent = _TICKET_NUMBER
	_gameDurationCurrent = _GAME_DURATION


func _process(delta: float) -> void:
	if (_gameDurationCurrent <= 0 && !_isEnd):
		EndGame()
	else:
		_gameDurationCurrent -= delta

	# Baisse de la barre de combo chaque seconde
	if _comboCurrent > 0.0 and _comboDecayPerSecond > 0.0:
		_modify_combo(-_comboDecayPerSecond * delta)


func TicketGain(ticketAmount: int):
	if (_ticketGainSound != null):
		SoundPlayerManager.PlaySound(_ticketGainSound)
	if(_ticketNumberCurrent - ticketAmount < 0):
		_playerTickets += _ticketNumberCurrent
		_ticketNumberCurrent = 0
	else:
		_playerTickets += ticketAmount
		_ticketNumberCurrent -= ticketAmount

	e_ticketUpdate.emit()

	if (_ticketNumberCurrent <= 0 && !_isEnd):
		EndGame()
		_isEnd = true


func CanAfford(ticketAmount: int) -> bool:
	return ticketAmount >= 0 && _playerTickets >= ticketAmount


func TrySpendTickets(ticketAmount: int) -> bool:
	if (!CanAfford(ticketAmount)):
		return false

	_playerTickets -= ticketAmount
	e_ticketUpdate.emit()
	return true


func EndGame():
	if (_ticketNumberCurrent <= 0):
		if (_victorySound != null):
			SoundPlayerManager.PlaySound(_victorySound)
	else:
		if (_defeatSound != null):
			SoundPlayerManager.PlaySound(_defeatSound)
	e_endGame.emit()


func AddCombo(amount: float = -1.0) -> void:
	var gain := _comboGainPerMole if amount < 0.0 else amount
	_modify_combo(gain)


func PenalizeComboEscape() -> void:
	_modify_combo(-_comboPenaltyEscape)


func PenalizeComboMiss() -> void:
	_modify_combo(-_comboPenaltyMiss)


func PenalizeComboNegaMole() -> void:
	_modify_combo(-_comboCurrent)


func _modify_combo(delta_value: float) -> void:
	var previous := _comboCurrent
	_comboCurrent = clampf(_comboCurrent + delta_value, 0.0, _comboNbMax * _comboGap)
	if not is_equal_approx(previous, _comboCurrent):
		e_comboUpdate.emit()
		#Pi mettre code feedback combo ici je dirai

func GetTimer()-> float:
	return _gameDurationCurrent

func GetComboMultiplier() -> int:
	return int(_comboCurrent / _comboGap) + 1


func GetComboCurrent() -> float:
	return _comboCurrent


func GetComboMax() -> float:
	return _comboGap * _comboNbMax


# Getter / Setter
func GetGlobalTickets() -> int:
	return _ticketNumberCurrent


func GetPlayerTickets() -> int:
	return _playerTickets

func Reset():
	_isEnd = false
	_playerTickets = 0
	_comboCurrent = 0.0
	_ticketNumberCurrent = _TICKET_NUMBER
	_gameDurationCurrent = _GAME_DURATION