@tool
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


