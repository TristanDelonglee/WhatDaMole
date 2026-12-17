class_name ShopDescriptionBubble
extends MarginContainer

@export_category("References")
@export var _label: RichTextLabel

@export_category("Parameters")
@export var _slotOffset: Vector2 = Vector2(-850, -180)

var _currentSlot: ShopSlot = null

func _ready() -> void:
	visible = false
	pass

func ShowSlot(slot: ShopSlot) -> void:
	if (!slot || !slot.GetCurrentItem()):
		return

	_currentSlot = slot
	var item := slot.GetCurrentItem()
	if (_label):
		_label.text = "[u][b]%s :[/b][/u]\n%s" % [item._displayName, item._description]

	global_position = slot.global_position + _slotOffset
	visible = true
	pass

func HideSlot(slot: ShopSlot) -> void:
	if (_currentSlot != slot):
		return

	_currentSlot = null
	visible = false
	pass

func RefreshSlot(slot: ShopSlot) -> void:
	if (_currentSlot != slot):
		return

	if (!slot.GetCurrentItem()):
		_currentSlot = null
		visible = false
	else:
		ShowSlot(slot)
	pass
