extends Node

enum TimerTypes {REMAINING, ELAPSED}

@export_category("References")
@export var r_timerLabel: Label
@export var r_globalTicketsLabel: Label
@export var r_playerTicketsLabel: Label

@export_category("UI Parameters")
@export var _timerType: TimerTypes

func _ready() -> void:
	r_globalTicketsLabel.text = str(GameManager.GetGlobalTickets())
	r_playerTicketsLabel.text = str(GameManager.GetPlayerTickets())
	
	GameManager.e_ticketUpdate.connect(_on_game_manager_e_ticket_update)
	GameManager.e_endGame.connect(_on_game_manager_e_end_game)
	pass

func _process(delta: float) -> void:
	ProcessTimer()
	pass

func ProcessTimer():
	if (_timerType == TimerTypes.REMAINING):
		r_timerLabel.text = str(snapped(GameManager._GAME_DURATION - GameManager._gameDurationCurrent, 0.001))
	else:
		r_timerLabel.text = str(snapped(GameManager._gameDurationCurrent, 0.001))
	pass

# events
func _on_game_manager_e_ticket_update() -> void:
	r_globalTicketsLabel.text = str(GameManager.GetGlobalTickets())
	r_playerTicketsLabel.text = str(GameManager.GetPlayerTickets())
	pass

func _on_game_manager_e_end_game() -> void:
	r_timerLabel.text = "end"
	pass
