extends Node

enum TimerTypes {REMAINING, ELAPSED}

@export_category("References")
@export var r_timerLabel: Label
@export var r_globalTicketsLabel: Label
@export var r_playerPourcentageTicketsLabel: Label
@export var r_playerPourcentageTicketsProgressBar: TextureProgressBar
@export var r_endLabel: Label

@export_category("UI Parameters")
@export var _timerType: TimerTypes

func _ready() -> void:
	if (r_globalTicketsLabel):
		r_globalTicketsLabel.text = str(GameManager.GetGlobalTickets())
	if (r_playerPourcentageTicketsLabel && r_playerPourcentageTicketsProgressBar):
		r_playerPourcentageTicketsLabel.text = str(100) + "%"
		r_playerPourcentageTicketsProgressBar.value = 100
	
	GameManager.e_ticketUpdate.connect(_on_game_manager_e_ticket_update)
	GameManager.e_endGame.connect(_on_game_manager_e_end_game)
	pass

func _process(delta: float) -> void:
	ProcessTimer()
	pass

func ProcessTimer():
	if (!r_timerLabel):
		return
	if (_timerType == TimerTypes.REMAINING):
		r_timerLabel.text = str(snapped(GameManager._GAME_DURATION - GameManager._gameDurationCurrent, 0.001))
	else:
		r_timerLabel.text = str(snapped(GameManager._gameDurationCurrent, 0.001))
	pass

# events
func _on_game_manager_e_ticket_update() -> void:
	if (r_globalTicketsLabel):
		r_globalTicketsLabel.text = str(GameManager._playerTickets)
	if (r_playerPourcentageTicketsLabel):
		@warning_ignore("integer_division")
		var ticketPourcentageCompletion: float = (float((GameManager._ticketNumberCurrent) / float(GameManager._TICKET_NUMBER) * 10))
		r_playerPourcentageTicketsLabel.text = str(ticketPourcentageCompletion) + "%"
		r_playerPourcentageTicketsProgressBar.value = ticketPourcentageCompletion
	pass

func _on_game_manager_e_end_game() -> void:
	# r_timerLabel.text = "end"
	r_endLabel.visible = true
	print("End game")
	pass
