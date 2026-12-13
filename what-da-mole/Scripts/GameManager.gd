extends Node

@export_category("Game Parameters")
@export var _GAME_DURATION : float = 1800

@export_category("Game Statistiques")
@export var _TICKET_NUMBER : int = 50000
@export var _playerTickets : int = 0

@export_category("Game References")
@export var _GRID : Node2D
@export var _SPAWNER : Node


var _ticketNumberCurrent : int = 500
var _gameDurationCurrent : float = 500

func _init() -> void:
    _ticketNumberCurrent = _TICKET_NUMBER
    _gameDurationCurrent = _GAME_DURATION
    pass

func _process(delta: float) -> void:
    _gameDurationCurrent -= delta
    if(_gameDurationCurrent <= 0):
        EndGame()
    pass

func TicketGain(ticketAmount: int):
    _playerTickets += ticketAmount
    _ticketNumberCurrent -= ticketAmount

    if(_ticketNumberCurrent <= 0):
        EndGame()
    pass

func EndGame():
    pass

