extends Node2D
class_name MoleManager

@export_category("Child node")
@export var Anim: AnimationPlayer
#@export var canva: CanvasLayer

@export_category("fx")
@export var fx_array: Array[PackedScene]

@export_category("Sounds")
@export var _appearSound: SoundData
@export var _desappearSound: SoundData
@export var _hitSound: SoundData
@export var _dieSound: SoundData

@export_category("Mole Parameters")
@export_range(0.5, 5, 0.1) var _lifeCooldown: float = 1.0
@export_range(0.1, 1, 0.05) var _desappearCooldown: float = 0.1
@export var _positionOffset: Vector2 = Vector2(0, -1)
@export var _ticketNumberBase: int = 1
@export var _isNegaMole: bool = false

var _isDead: bool = false
var _desappearCooldownCurrent: float
var _lifeCooldownCurrent: float
var _lifeCooldownStarted: bool = false
var _healthPoints: int = 1
var _ticketGain: int = 0


func _ready() -> void:
	_lifeCooldownCurrent = _lifeCooldown
	_desappearCooldownCurrent = _desappearCooldown
	_playfx(0, self.global_position)
	Anim.play("spawn")
	if (_appearSound != null):
		SoundPlayerManager.PlaySound(_appearSound)


func _process(delta: float) -> void:
	if (_lifeCooldownStarted && !_isDead):
		ProcessCooldown(delta)
	elif (_isDead):
		ProcessDesappear(delta)


func ProcessCooldown(delta: float):
	_lifeCooldownCurrent -= delta

	if (_lifeCooldownCurrent < 0):
		if not _isNegaMole:
			GameManager.PenalizeComboEscape()
		if (_desappearSound != null):
			SoundPlayerManager.PlaySound(_desappearSound)
		Anim.play_backwards("spawn_2")
		#self.queue_free()


func ProcessDesappear(delta: float):
	_desappearCooldownCurrent -= delta
	self.modulate = Color(1, 1, 1, _desappearCooldownCurrent / _desappearCooldown)

	if (_desappearCooldownCurrent < 0):
		Anim.play_backwards("spawn_2")
		#self.queue_free()


func TakeDamage(damage: int) -> void:
	if (_isDead):
		return

	_healthPoints -= maxi(damage, 1)
	if (_healthPoints <= 0):
		Die()
	else:
		if (_hitSound != null):
			SoundPlayerManager.PlaySound(_hitSound)


func Die():
	if (_isDead):
		return

	Anim.play("death")
	var fenetre_fx := get_parent().get_parent().get_parent().get_parent().get_node("%Fenetre_fx")

	if _isNegaMole:
		GameManager.PenalizeComboNegaMole()
		fenetre_fx._face_hit()
	else:
		GameManager.AddCombo()
		var finalTickets: int = (_ticketGain + _ticketNumberBase) * GameManager.GetComboMultiplier()
		fenetre_fx._playfx(13, self.global_position, finalTickets)
		fenetre_fx._face_hit()
		GameManager.TicketGain(finalTickets)

	self.modulate = Color(669958)
	if (_dieSound != null):
		SoundPlayerManager.PlaySound(_dieSound)
	_isDead = true


func StartCooldown():
	_lifeCooldownStarted = true


func SetupStats(time: float, health: int, tickets: int):
	_lifeCooldown = time
	_healthPoints = health
	_ticketGain = tickets


# Getter / Setter
func GetOffset() -> float:
	return _positionOffset.x


func SetZIndex(z: int):
	self.z_index = z


func _playfx(nmbr: int, corr: Vector2):
	var instance = fx_array[nmbr].instantiate()
	instance.position = corr
	if "emitting" in instance:
		instance.emitting = true
		
	add_child(instance)
