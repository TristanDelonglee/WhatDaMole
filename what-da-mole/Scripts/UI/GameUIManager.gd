extends Node

enum TimerTypes {REMAINING, ELAPSED}

@export_category("References")
@export var r_timerLabel: Label
@export var r_playerTicketsLabel: Label
@export var r_playerPourcentageTicketsLabel: Label
@export var r_playerPourcentageTicketsProgressBar: TextureProgressBar
@export var r_endLabel: Label
@export var tasticket: Sprite2D
@export var spawner : Node

@export_category("UI Parameters")
@export var _timerType: TimerTypes
var state : String = "game"

func _ready() -> void:
	spawner.wavenature.connect(_updatestate)
	if (r_playerTicketsLabel):
		r_playerTicketsLabel.text = str(GameManager._playerTickets)
	if (r_playerPourcentageTicketsLabel && r_playerPourcentageTicketsProgressBar):
		r_playerPourcentageTicketsLabel.text = str(100) + "%"
		r_playerPourcentageTicketsProgressBar.value = 100
	
	GameManager.e_ticketUpdate.connect(_on_game_manager_e_ticket_update)
	GameManager.e_endGame.connect(EndGame)
	pass

func _updatestate(a):
	print("OUAI")

	state = a
	print(a)
	if a == "game" :
		_on_game_manager_e_ticket_update()
	if a == "shop" :
		r_playerPourcentageTicketsLabel.text = "SHOPPING TIME"
		pass
	pass

@warning_ignore("UNUSED_PARAMETER")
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

func EndGame() -> void:
	# r_timerLabel.text = "end"
	#r_endLabel.visible = true
	print("End game")
	pass

# events
func _on_game_manager_e_ticket_update() -> void:
	if (r_playerTicketsLabel):
		r_playerTicketsLabel.text = str(GameManager._playerTickets)
	if (r_playerPourcentageTicketsLabel):
		@warning_ignore("NARROWING_CONVERSION")
		var ticketPourcentageCompletion: int = ((GameManager._ticketNumberCurrent) / float(GameManager._TICKET_NUMBER) * 10)
		if state == "game" :
			r_playerPourcentageTicketsLabel.text = str(ticketPourcentageCompletion) + "%"
			r_playerPourcentageTicketsProgressBar.value = ticketPourcentageCompletion
		if tasticket.position.y >= 0.9 :
			var tween = get_tree().create_tween()
			tween.tween_property(tasticket, 'position', Vector2(6.0, tasticket.position.y - (GameManager._playerTickets * 0.1)), 0.5)
		#tasticket.position.y = tasticket.position.y - (GameManager._playerTickets * 0.5)
	#print(tasticket.position.y)
	pass
