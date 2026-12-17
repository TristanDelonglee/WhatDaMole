@tool
class_name DialogueBubbleManager
extends Node2D

@export_category("References")
@export var _bulleDialoguePnj: Container
@export var _bulleDialoguePnjLabel: RichTextLabel
@export var _bulleDialoguePnjOffset: Vector2 = Vector2(20, 0):
	set(value):
		_bulleDialoguePnjOffset = value
		if (_bulleDialoguePnj):
			_bulleDialoguePnj.position = _bulleDialoguePnjOffset

@export var _textPlushes: Container
@export var _textPlushesLabel: RichTextLabel
@export var _textPlushesOffset: Vector2 = Vector2(20, 0):
	set(value):
		_textPlushesOffset = value
		if (_textPlushes):
			_textPlushes.position = _textPlushesOffset

func ShowDialogue(data: DialogueData) -> void:
	if (data == null):
		return

	HideDialogue()

	match data._speaker:
		DialogueData.Speaker.PNJ:
			if (!_bulleDialoguePnj || !_bulleDialoguePnjLabel):
				push_warning("DialogueBubbleManager: PNJ bubble references missing")
				return
			_bulleDialoguePnj.position = _bulleDialoguePnjOffset + data._bubbleDialogueOffset
			_bulleDialoguePnj.scale = data._bubbleDialogueScale
			_bulleDialoguePnjLabel.text = data._text
			_bulleDialoguePnj.visible = true
		DialogueData.Speaker.PELUCHE:
			if (!_textPlushes || !_textPlushesLabel):
				push_warning("DialogueBubbleManager: Peluche bubble references missing")
				return
			_textPlushes.position = _textPlushesOffset + data._bubbleDialogueOffset
			_textPlushesLabel.text = data._text
			_textPlushes.visible = true
	pass

func HideDialogue() -> void:
	if (_bulleDialoguePnj):
		_bulleDialoguePnj.visible = false
	if (_textPlushes):
		_textPlushes.visible = false
	pass
