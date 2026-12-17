extends Node
class_name ShopManager

@export_category("References")
@export var _slots: Array[ShopSlot] = []
@export var _eventManager: ShopEventManager
@export var _descriptionBubble: ShopDescriptionBubble

@export_category("Sounds")
@export var _buySound: SoundData
@export var _unlockSound: SoundData
@export var _errorSound: SoundData

@export var _unlockSoundAlreadyPlayed: bool

func _ready() -> void:
	_unlockSoundAlreadyPlayed = false
	for slot in _slots:
		if (slot == null):
			continue
		if (!slot.e_slotClicked.is_connected(_on_slot_clicked)):
			slot.e_slotClicked.connect(_on_slot_clicked)
		if (_descriptionBubble && !slot.e_slotHovered.is_connected(_on_slot_hovered)):
			slot.e_slotHovered.connect(_on_slot_hovered)
		slot.Setup()

	if (!GameManager.e_ticketUpdate.is_connected(_on_game_manager_e_ticket_update)):
		GameManager.e_ticketUpdate.connect(_on_game_manager_e_ticket_update)

	RefreshAffordability()
	pass

func RefreshAffordability() -> bool:
	var isAfforded : bool = false
	for slot in _slots:
		if (slot == null):
			continue
		var item := slot.GetCurrentItem()
		if (item != null):
			var afford : bool = GameManager.CanAfford(item._price)
			if(afford):
				isAfforded = true
			slot.SetAffordable(afford)

	return (!_unlockSoundAlreadyPlayed && isAfforded)
	

func _on_slot_clicked(slot: ShopSlot) -> void:
	var item := slot.GetCurrentItem()
	if (item == null):
		return

	if (!GameManager.TrySpendTickets(item._price)):
		if (_errorSound != null):
			SoundPlayerManager.PlaySound(_errorSound)
		return

	if (_buySound != null):
		SoundPlayerManager.PlaySound(_buySound)

	item.Apply(_eventManager)
	slot.Advance()
	if (_descriptionBubble):
		_descriptionBubble.RefreshSlot(slot)

	RefreshAffordability()
	pass

func _on_slot_hovered(slot: ShopSlot, isHovered: bool) -> void:
	if (!_descriptionBubble):
		return
	if (isHovered):
		_descriptionBubble.ShowSlot(slot)
	else:
		_descriptionBubble.HideSlot(slot)
	pass

func _on_game_manager_e_ticket_update() -> void:
	if(RefreshAffordability()):
		print("unlock sound")
		_unlockSoundAlreadyPlayed = true
		SoundPlayerManager.PlaySound(_unlockSound)
	pass
