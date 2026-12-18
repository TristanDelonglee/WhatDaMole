extends Node

enum TimerTypes {REMAINING, ELAPSED}

@export_category("References")
@export var r_timerLabel: Label
@export var r_playerTicketsLabel: Label
@export var r_playerPourcentageTicketsLabel: Label
@export var r_playerPourcentageTicketsProgressBar: TextureProgressBar
@export var r_endLabel: Label
@export var tasticket: Sprite2D
@export var spawner: Node
@export var r_comboProgressBar: Range
@export var r_comboMultiplierLabel: Label
@export var a :Sprite2D
@export var label_combos : Array[Label]

var ticketPourcentageCompletion: int = ((GameManager._playerTickets) / float(GameManager._TICKET_NUMBER) * 100)
@export_category("UI Parameters")
@export var _timerType: TimerTypes
var state: String = "game"

var ticket_remaining_dettached


func _ready() -> void:
	spawner.wavenature.connect(_updatestate)
	if (r_playerTicketsLabel):
		r_playerTicketsLabel.text = str(ticketPourcentageCompletion) + "%"
	if (r_playerPourcentageTicketsLabel && r_playerPourcentageTicketsProgressBar):
		r_playerPourcentageTicketsLabel.text = str(GameManager._playerTickets) + " tickets"
		r_playerPourcentageTicketsProgressBar.value = 100

	_setup_fallback_combo_ui()
	_on_game_manager_e_combo_update()

	GameManager.e_ticketUpdate.connect(_on_game_manager_e_ticket_update)
	GameManager.e_endGame.connect(EndGame)
	GameManager.e_comboUpdate.connect(_on_game_manager_e_combo_update)


func _updatestate(a):
	state = a
	if a == "game":
		_on_game_manager_e_ticket_update()
	if a == "shop" :
		r_playerPourcentageTicketsLabel.text = "BREAK TIME"
		pass
	pass

@warning_ignore("UNUSED_PARAMETER")
func _process(delta: float) -> void:
	ProcessTimer()


func ProcessTimer():
	if (!r_timerLabel):
		return
	if (_timerType == TimerTypes.REMAINING):
		r_timerLabel.text = str(snapped(GameManager._GAME_DURATION - GameManager._gameDurationCurrent, 0.001))
	else:
		r_timerLabel.text = str(snapped(GameManager._gameDurationCurrent, 0.001))


func EndGame() -> void:
	# r_timerLabel.text = "end"
	#r_endLabel.visible = true
	print("End game")


# Crée une barre et un label temporaires si aucun nœud n'est assigné dans l'inspecteur
func _setup_fallback_combo_ui() -> void:
	if r_comboProgressBar != null and r_comboMultiplierLabel != null:
		return

	var canvas := CanvasLayer.new()
	canvas.layer = 10
	add_child(canvas)

	var container := HBoxContainer.new()
	container.position = Vector2(24.0, 24.0)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(container)

	if r_comboProgressBar == null:
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(220.0, 24.0)
		bar.show_percentage = false
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		container.add_child(bar)
		r_comboProgressBar = bar

	if r_comboMultiplierLabel == null:
		var label := Label.new()
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		container.add_child(label)
		r_comboMultiplierLabel = label


# events
func _on_game_manager_e_combo_update() -> void:
	if r_comboProgressBar:
		r_comboProgressBar.min_value = 0.0
		r_comboProgressBar.max_value = GameManager.GetComboMax()
		r_comboProgressBar.value = GameManager.GetComboCurrent()
	# var combo_percentage = (r_comboProgressBar.value/r_comboProgressBar.max_value)*100
	
	print("r_comboProgressBar.value : " + str(r_comboProgressBar.value))
	if(r_comboProgressBar.value >= 60):
		a.texture = load("res://Assets/Sprite_enviro/combo_jauge/3.png")
		%Fenetre_fx._playfx(5)
		%Fenetre_fx._playfx(6)
		%Fenetre_fx._playfx(7)
	elif (r_comboProgressBar.value >= 40):
		a.texture = load("res://Assets/Sprite_enviro/combo_jauge/2.png")
		%Fenetre_fx._playfx(5)
		%Fenetre_fx._playfx(6)
	elif (r_comboProgressBar.value >= 20):
		a.texture = load("res://Assets/Sprite_enviro/combo_jauge/1.png")
		%Fenetre_fx._playfx(5)
	elif (r_comboProgressBar.value >= 0):
		a.texture = null


	# if 0 < combo_percentage and combo_percentage < 25:
	# 	a.texture = load("res://Assets/Sprite_enviro/combo_jauge/1.png")
	# 	pass
		
	# if 25< combo_percentage and combo_percentage < 50:
	# 	a.texture = load("res://Assets/Sprite_enviro/combo_jauge/2.png")
	# 	pass
		
	# if 50 < combo_percentage and combo_percentage < 75 :
	# 	a.texture = load("res://Assets/Sprite_enviro/combo_jauge/3.png")
	# 	pass
		
	# if 75 < combo_percentage and combo_percentage < 90 :
	# 	a.texture = load("res://Assets/Sprite_enviro/combo_jauge/4.png")
	# 	pass
		
	# if 50 < combo_percentage and combo_percentage < 62.5 :
	# 	a.texture = load("res://Assets/Sprite_enviro/combo_jauge/5.png")
	# 	pass
		
	# if 62.5 < combo_percentage and combo_percentage < 75 :
	# 	a.texture = load("res://Assets/Sprite_enviro/combo_jauge/6.png")
	# 	pass
		
	# if 75 < combo_percentage and combo_percentage < 87.5 :
	# 	a.texture = load("res://Assets/Sprite_enviro/combo_jauge/7.png")
	# 	pass
		
	# if 87.5 < combo_percentage and combo_percentage < 100 :
	# 	a.texture = load("res://Assets/Sprite_enviro/combo_jauge/8.png")
	# 	pass
		
		
	if r_comboMultiplierLabel:
		r_comboMultiplierLabel.text = "x" + str(GameManager.GetComboMultiplier())
		
		for n in label_combos :
			var oldvalue = n.text
			if oldvalue !=  "x" + str(GameManager.GetComboMultiplier()) :
				if "x" + str(GameManager.GetComboMultiplier()) ==  "x1":
					var tween = get_tree().create_tween()
					tween.tween_property(n, 'scale', Vector2(0.6,0.6), 0.1)
					tween.tween_property(n, 'scale', Vector2(1.1,1.1), 0.1)
					tween.tween_property(n, 'scale', Vector2(1.0,1.0), 0.3)
				pass
				if "x" + str(GameManager.GetComboMultiplier()) ==  "x2":
					var tween = get_tree().create_tween()
					tween.tween_property(n, 'scale', Vector2(1.2,1.2), 0.1)
					tween.tween_property(n, 'scale', Vector2(0.8,0.8), 0.1)
					tween.tween_property(n, 'scale', Vector2(1.0,1.0), 0.3)
				pass
				if "x" + str(GameManager.GetComboMultiplier()) ==  "x3":
					var tween = get_tree().create_tween()
					tween.tween_property(n, 'scale', Vector2(1.4,1.4), 0.1)
					tween.tween_property(n, 'scale', Vector2(0.8,0.8), 0.1)
					tween.tween_property(n, 'scale', Vector2(1.0,1.0), 0.3)
				pass
				if "x" + str(GameManager.GetComboMultiplier()) ==  "x4":
					var tween = get_tree().create_tween()
					tween.tween_property(n, 'scale', Vector2(1.6,1.6), 0.1)
					tween.tween_property(n, 'scale', Vector2(0.8,0.8), 0.1)
					tween.tween_property(n, 'scale', Vector2(1.0,1.0), 0.3)
				pass
				if "x" + str(GameManager.GetComboMultiplier()) ==  "x5":
					var tween = get_tree().create_tween()
					tween.tween_property(n, 'scale', Vector2(1.8,1.8), 0.1)
					tween.tween_property(n, 'scale', Vector2(0.8,0.8), 0.1)
					tween.tween_property(n, 'scale', Vector2(1.0,1.0), 0.3)
				pass
				if "x" + str(GameManager.GetComboMultiplier()) ==  "x6":
					var tween = get_tree().create_tween()
					tween.tween_property(n, 'scale', Vector2(2.0,2.0), 0.1)
					tween.tween_property(n, 'scale', Vector2(0.8,0.8), 0.1)
					tween.tween_property(n, 'scale', Vector2(1.0,1.0), 0.3)
				pass
				if "x" + str(GameManager.GetComboMultiplier()) ==  "x7":
					var tween = get_tree().create_tween()
					tween.tween_property(n, 'scale', Vector2(2.2,2.2), 0.1)
					tween.tween_property(n, 'scale', Vector2(0.8,0.8), 0.1)
					tween.tween_property(n, 'scale', Vector2(1.0,1.0), 0.3)
				pass
				if "x" + str(GameManager.GetComboMultiplier()) ==  "x8":
					var tween = get_tree().create_tween()
					tween.tween_property(n, 'scale', Vector2(2.4,2.4), 0.1)
					tween.tween_property(n, 'scale', Vector2(0.8,0.8), 0.1)
					tween.tween_property(n, 'scale', Vector2(1.0,1.0), 0.3)
				pass
				if "x" + str(GameManager.GetComboMultiplier()) ==  "x9":
					var tween = get_tree().create_tween()
					tween.tween_property(n, 'scale', Vector2(2.4,2.4), 0.1)
					tween.tween_property(n, 'scale', Vector2(0.8,0.8), 0.1)
					tween.tween_property(n, 'scale', Vector2(1.0,1.0), 0.3)
				pass
				if "x" + str(GameManager.GetComboMultiplier()) ==  "x10":
					var tween = get_tree().create_tween()
					tween.tween_property(n, 'scale', Vector2(2.4,2.4), 0.1)
					tween.tween_property(n, 'scale', Vector2(0.8,0.8), 0.1)
					tween.tween_property(n, 'scale', Vector2(1.0,1.0), 0.3)
				pass
			n.text = "x" + str(GameManager.GetComboMultiplier())
			pass


func _on_game_manager_e_ticket_update() -> void:
	ticketPourcentageCompletion = ((GameManager._playerTickets) / float(GameManager._TICKET_NUMBER) * 100)
	if (r_playerTicketsLabel):
		#r_playerTicketsLabel.text = str((GameManager._playerTickets/ GameManager._TICKET_NUMBER)*100)+ "%"
		r_playerTicketsLabel.text = str(ticketPourcentageCompletion)+ "%"
		if tasticket.position.y >= 9.0:
			var tween = get_tree().create_tween()
			#var a = tasticket.position.y - GameManager._playerTickets * 0.1
			#print(a)
			tween.tween_property(tasticket, 'position', Vector2(6.0, 285.0 - (GameManager._playerTickets * 0.05)), 0.5)
			#print(285.0 - (GameManager._playerTickets * 0.5))
			pass
	
	if (r_playerPourcentageTicketsLabel):
		@warning_ignore("NARROWING_CONVERSION")
		
		if state == "game" :
			r_playerPourcentageTicketsLabel.text = str(GameManager._playerTickets) + " tickets"
			#r_playerPourcentageTicketsLabel.text = str(GameManager._ticketNumberCurrent) + " /" + str(GameManager._TICKET_NUMBER) +" tickets left"
			#r_playerPourcentageTicketsProgressBar.value = ticketPourcentageCompletion
		#tasticket.position.y = tasticket.position.y - (GameManager._playerTickets * 0.5)
	pass
