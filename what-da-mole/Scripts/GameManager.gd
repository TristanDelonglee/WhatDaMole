extends Node


@export_category("Game Parameters")
@export var _GAME_DURATION: float = 1800

@export_category("Game Statistiques")
@export var _TICKET_NUMBER: int = 50000
@export var _playerTickets: int

@export_category("Game References")
# @export var _GRID: Node2D
# @export var _SPAWNER: Node

var _ticketNumberCurrent: int = 500
var _gameDurationCurrent: float = 500

@export_category("Sounds")
@export var _ticketGainSound: SoundData
@export var _victorySound: SoundData
@export var _defeatSound: SoundData

# Game events
signal e_ticketUpdate
signal e_endGame

func _init() -> void:
    _playerTickets = 0

    _ticketNumberCurrent = _TICKET_NUMBER
    _gameDurationCurrent = _GAME_DURATION
    pass

func _process(delta: float) -> void:
    _gameDurationCurrent -= delta
    if (_gameDurationCurrent <= 0):
        EndGame()
    pass

func TicketGain(ticketAmount: int):
    SoundPlayerManager.PlaySound(_ticketGainSound)
    _playerTickets += ticketAmount
    _ticketNumberCurrent -= ticketAmount

    e_ticketUpdate.emit()

    if (_ticketNumberCurrent <= 0):
        EndGame()
    pass

func EndGame():
    # SoundPlayerManager.PlaySound(_victorySound)
    # SoundPlayerManager.PlaySound(_defeatSound)
    e_endGame.emit()
    pass

# Getter / Setter
func GetGlobalTickets() -> int:
    return _ticketNumberCurrent

func GetPlayerTickets() -> int:
    return _playerTickets
