extends Node2D
class_name MoleManager

@export_category("Mole Parameters")
@export_range(0.5, 5, 0.1) var _lifeCooldown: float = 1.0
@export var _positionOffset: Vector2 = Vector2(0, -1)
@export var _ticketNumber: int = 1

var _lifeCooldownCurrent: float
var _lifeCooldownStarted: bool = false

func _ready() -> void:
	_lifeCooldownCurrent = _lifeCooldown
	# transform.y = _positionOffset
	pass

func _process(delta: float) -> void:
	if (_lifeCooldownStarted):
		ProcessCooldown(delta)
	pass

func ProcessCooldown(delta: float):
	_lifeCooldownCurrent -= delta

	if (_lifeCooldownCurrent < 0):
		Die()
	pass

func Die():
	self.queue_free()
	pass

func StartCooldown():
	_lifeCooldownStarted = true
	pass

func GetOffset() -> float:
	return _positionOffset.x

func SetZIndex(z: int):
	self.SetZIndex(z)
	pass

func _on_static_body_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	Die()
	pass
