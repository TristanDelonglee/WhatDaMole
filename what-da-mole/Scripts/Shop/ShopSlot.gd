@tool
extends Area2D
class_name ShopSlot

signal e_slotClicked(slot: ShopSlot)
signal e_slotHovered(slot: ShopSlot, isHovered: bool)

@export_category("References")
@export var _sprite: Sprite2D
@export var _collisionShape: CollisionShape2D
@export var _priceTag: Node2D
@export var _priceLabel: Label
@export var _sprite_label: Sprite2D
@export var _label_content: Control
@export var display: Node2D
@export var fx_achat: PackedScene


@export_category("Shop Parameters")
@export var _itemQueue: Array[ShopItemData] = []

@export_category("Visual Feedback")
@export var _labelOffset: Vector2 = Vector2(20, 0):
	set(value):
		_labelOffset = value
		if (_priceTag):
			_priceTag.position = _labelOffset
@export var _colisionOffset: Vector2 = Vector2(0, 0):
	set(value):
		_colisionOffset = value
		if (_collisionShape):
			_collisionShape.position = _colisionOffset
@export var _colisionScaleOffset: Vector2 = Vector2(0, 0):
	set(value):
		_colisionScaleOffset = value
		if (_collisionShape):
			_collisionShape.scale = _colisionScaleOffset

@export var mirror_sprite_label: bool = false:
	set(value):
		mirror_sprite_label = value
		if (_sprite_label):
			_sprite_label.flip_h = mirror_sprite_label
		
@export var _label_content_Offset: Vector2 = Vector2(0, 0):
	set(value):
		_label_content_Offset = value
		if (_label_content):
			_label_content.position = _label_content_Offset

@export var _hoverScale: float = 1.1
@export var _unaffordableModulate: Color = Color(0.45, 0.45, 0.45, 1.0)

var _currentIndex: int = 0
var _baseScale: Vector2 = Vector2.ONE
var _isAffordable: bool = true

func _ready() -> void:
	if (_sprite == null):
		_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if (_collisionShape == null):
		_collisionShape = get_node_or_null("CollisionShape2D") as CollisionShape2D

	if (_sprite != null):
		_baseScale = Vector2(1, 1)

	if (_priceTag):
		_priceTag.visible = false
		_sprite_label.flip_h = mirror_sprite_label
	
	if (!input_event.is_connected(_on_input_event)):
		input_event.connect(_on_input_event)
	if (!mouse_entered.is_connected(_on_mouse_entered)):
		mouse_entered.connect(_on_mouse_entered)
	if (!mouse_exited.is_connected(_on_mouse_exited)):
		mouse_exited.connect(_on_mouse_exited)

	Setup()

func Setup() -> void:
	_currentIndex = 0
	RefreshDisplay()
	pass

func HasItem() -> bool:
	return _currentIndex >= 0 and _currentIndex < _itemQueue.size() and _itemQueue[_currentIndex] != null

func GetCurrentItem() -> ShopItemData:
	if (!HasItem()):
		return null
	return _itemQueue[_currentIndex]

func Advance() -> void:
	_currentIndex += 1
	var instance = fx_achat.instantiate()
	instance.emitting = true
	instance.position = global_position
	get_parent().add_child(instance)
	RefreshDisplay()
	pass

func SetAffordable(canAfford: bool) -> void:
	_isAffordable = canAfford
	_update_modulate()
	pass

func RefreshDisplay() -> void:
	var item := GetCurrentItem()
	var hasItem := item != null

	visible = hasItem

	if (hasItem):
		_priceLabel.text = str(item._price)
		
	_priceTag.visible = hasItem

	input_pickable = hasItem
	if (_collisionShape != null):
		_collisionShape.disabled = not hasItem

	if (_sprite != null):
		_sprite.texture = item._icon if hasItem else null
	display.scale = Vector2(0, 0)
	var tween = get_tree().create_tween()
	tween.tween_property(display, "scale", Vector2(1.2, 1.2), 0.3)
	tween.tween_property(display, "scale", Vector2(1, 1), 0.1)
	_update_modulate()
	pass

func _update_modulate() -> void:
	if (_sprite == null):
		return
	_sprite.self_modulate = Color.WHITE if _isAffordable else _unaffordableModulate
	for n in _label_content.get_child(0).get_children():
		modulate = Color.WHITE if _isAffordable else _unaffordableModulate
		pass

func _on_input_event(_viewport: Node, event: InputEvent, _shapeIdx: int) -> void:
	if (!HasItem()):
		return

	if (event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT && event.pressed):
		get_viewport().set_input_as_handled()
		e_slotClicked.emit(self)

	pass

func _on_mouse_entered() -> void:
	if (_sprite != null && HasItem()):
		_sprite.scale = _baseScale * _hoverScale
		scale = _baseScale * _hoverScale
	e_slotHovered.emit(self, true)
	pass

func _on_mouse_exited() -> void:
	if (_sprite != null):
		_sprite.scale = _baseScale
		scale = _baseScale
	e_slotHovered.emit(self, false)
	pass
