class_name DialogueEventManager
extends Node

const MIN_DISPLAY_DURATION: float = 0.1

@export_category("References")
@export var _bubbleManager: DialogueBubbleManager
@export var _shopManager: ShopManager

@export_category("Dialogues Tuto")
@export var _tutoStart: Array[DialogueData]
@export var _tutoCombo: Array[DialogueData]
@export var _tutoShop: Array[DialogueData]
@export var _tutoMoleNegative: Array[DialogueData]
@export var _tutoMoleSupport: Array[DialogueData]
@export var _tutoMoleTank: Array[DialogueData]

@export_category("Dialogues Interruption")
@export var _interruption1: Array[DialogueData]
@export var _interruption2: Array[DialogueData]
@export var _interruption3: Array[DialogueData]
@export var _interruption4: Array[DialogueData]
@export var _interruption5: Array[DialogueData]
@export var _closeSoon: Array[DialogueData]

@export_category("Dialogues Victory/Defeat")
@export var _victory: Array[DialogueData]
@export var _defeat: Array[DialogueData]

signal e_tutoStart
signal e_tutoCombo
signal e_tutoShop
signal e_tutoMoleNegative
signal e_tutoMoleSupport
signal e_tutoMoleTank

signal e_interruption1
signal e_interruption2
signal e_interruption3
signal e_interruption4
signal e_interruption5
signal e_closeSoon

signal e_victory
signal e_defeat

var _dialogueQueue: Array = []
var _currentDialogues: Array[DialogueData] = []
var _currentIndex: int = 0
var _cooldownCurrent: float = 0.0
var _isPlaying: bool = false
var _tutoShopTriggered: bool = false
var _gameEnded: bool = false

func _ready() -> void:
	e_tutoStart.connect(e_tutoStart_trigger)
	e_tutoCombo.connect(e_tutoCombo_trigger)
	e_tutoShop.connect(e_tutoShop_trigger)
	e_tutoMoleNegative.connect(e_tutoMoleNegative_trigger)
	e_tutoMoleSupport.connect(e_tutoMoleSupport_trigger)
	e_tutoMoleTank.connect(e_tutoMoleTank_trigger)

	e_interruption1.connect(e_interruption1_trigger)
	e_interruption2.connect(e_interruption2_trigger)
	e_interruption3.connect(e_interruption3_trigger)
	e_interruption4.connect(e_interruption4_trigger)
	e_interruption5.connect(e_interruption5_trigger)
	e_closeSoon.connect(e_closeSoon_trigger)

	e_victory.connect(e_victory_trigger)
	e_defeat.connect(e_defeat_trigger)

	GameManager.e_endGame.connect(_on_game_manager_e_end_game)

	if (_shopManager != null):
		for slot in _shopManager._slots:
			if (slot != null && !slot.e_slotClicked.is_connected(_on_shop_slot_clicked)):
				slot.e_slotClicked.connect(_on_shop_slot_clicked)

	e_tutoStart.emit()
	pass

func _process(delta: float) -> void:
	if (!_isPlaying):
		return

	_cooldownCurrent -= delta
	if (_cooldownCurrent > 0.0):
		return

	if (!_ShowCurrentParagraph()):
		_StartNextInQueue()
	pass

func PlayDialogue(dialogues: Array[DialogueData]) -> void:
	if (!dialogues || dialogues.is_empty()):
		return

	_dialogueQueue.append(dialogues)
	if (!_isPlaying):
		_StartNextInQueue()
	pass

func _StartNextInQueue() -> void:
	while (!_dialogueQueue.is_empty()):
		_currentDialogues = _dialogueQueue.pop_front()
		_currentIndex = 0
		if (_ShowCurrentParagraph()):
			_isPlaying = true
			return

	_currentDialogues = []
	_currentIndex = 0
	_isPlaying = false
	if (_bubbleManager != null):
		_bubbleManager.HideDialogue()
	pass

func _ShowCurrentParagraph() -> bool:
	while (_currentIndex < _currentDialogues.size()):
		var data: DialogueData = _currentDialogues[_currentIndex]
		_currentIndex += 1
		if (!data || data._text.strip_edges().is_empty()):
			continue
		if (!_bubbleManager):
			push_warning("DialogueEventManager: _bubbleManager null")
			return false

		_bubbleManager.ShowDialogue(data)
		_cooldownCurrent = maxf(data._displayDuration, MIN_DISPLAY_DURATION)
		return true

	return false

func e_tutoStart_trigger() -> void:
	PlayDialogue(_tutoStart)
	pass

func e_tutoCombo_trigger() -> void:
	PlayDialogue(_tutoCombo)
	pass

func e_tutoShop_trigger() -> void:
	PlayDialogue(_tutoShop)
	pass

func e_tutoMoleNegative_trigger() -> void:
	PlayDialogue(_tutoMoleNegative)
	pass

func e_tutoMoleSupport_trigger() -> void:
	PlayDialogue(_tutoMoleSupport)
	pass

func e_tutoMoleTank_trigger() -> void:
	PlayDialogue(_tutoMoleTank)
	pass

func e_interruption1_trigger() -> void:
	PlayDialogue(_interruption1)
	pass

func e_interruption2_trigger() -> void:
	PlayDialogue(_interruption2)
	pass

func e_interruption3_trigger() -> void:
	PlayDialogue(_interruption3)
	pass

func e_interruption4_trigger() -> void:
	PlayDialogue(_interruption4)
	pass

func e_interruption5_trigger() -> void:
	PlayDialogue(_interruption5)
	pass

func e_closeSoon_trigger() -> void:
	PlayDialogue(_closeSoon)
	pass

func e_victory_trigger() -> void:
	PlayDialogue(_victory)
	pass

func e_defeat_trigger() -> void:
	PlayDialogue(_defeat)
	pass

func _on_shop_slot_clicked(_slot: ShopSlot) -> void:
	if (_tutoShopTriggered):
		return
	_tutoShopTriggered = true
	e_tutoShop.emit()
	pass

func _on_game_manager_e_end_game() -> void:
	if (_gameEnded):
		return
	_gameEnded = true
	if (GameManager.GetGlobalTickets() <= 0):
		e_victory.emit()
	else:
		e_defeat.emit()
	pass
