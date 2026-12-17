class_name DialogueData
extends Resource

enum Speaker {PNJ, PELUCHE}

@warning_ignore_start("UNUSED_PRIVATE_CLASS_VARIABLE")

@export_category("Parameters")
@export var _speaker: Speaker = Speaker.PELUCHE
@export_multiline var _text: String = ""
@export var _displayDuration: float = 3.0
@export var _bubbleDialogueOffset: Vector2 = Vector2.ZERO
@export var _bubbleDialogueScale: Vector2 = Vector2(1, 1)

@warning_ignore_restore("UNUSED_PRIVATE_CLASS_VARIABLE")
