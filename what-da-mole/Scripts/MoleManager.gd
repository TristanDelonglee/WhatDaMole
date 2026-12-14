extends Node2D
class_name MoleManager

@export_category("Sounds")
@export var _appearSound: SoundData
@export var _desappearSound: SoundData
@export var _hitSound: SoundData
@export var _dieSound: SoundData

@export_category("Mole Parameters")
@export_range(0.5, 5, 0.1) var _lifeCooldown: float = 1.0
@export var _positionOffset: Vector2 = Vector2(0, -1)
@export var _ticketNumber: int = 1

var _lifeCooldownCurrent: float
var _lifeCooldownStarted: bool = false

func _ready() -> void:
	_lifeCooldownCurrent = _lifeCooldown
	SoundPlayerManager.PlaySound(_appearSound)
	# transform.y = _positionOffset
	pass

func _process(delta: float) -> void:
	if (_lifeCooldownStarted):
		ProcessCooldown(delta)
	pass

func ProcessCooldown(delta: float):
	_lifeCooldownCurrent -= delta

	if (_lifeCooldownCurrent < 0):
		SoundPlayerManager.PlaySound(_desappearSound)
		self.queue_free()
	pass

func Die():
	GameManager.TicketGain(_ticketNumber)
	SoundPlayerManager.PlaySound(_dieSound)
	self.queue_free()
	pass

func StartCooldown():
	_lifeCooldownStarted = true
	pass

# Getter / Setter
func GetOffset() -> float:
	return _positionOffset.x

func SetZIndex(z: int):
	self.z_index = z
	pass

# Events
#func _on_static_body_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	#if event.is_action_pressed("HammerBeat"):
	#	get_viewport().set_input_as_handled()
	#	SoundPlayerManager.PlaySound(_hitSound)
	#	Die()
	#pass
