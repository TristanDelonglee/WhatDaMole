extends Node2D
class_name MoleManager

@export_category("Child node")
@export var Anim: AnimationPlayer
@export var _sprite: Sprite2D

@export_category("fx")
@export var fx_array: Array[PackedScene]
@export var explo_fx : PackedScene
@export var ShieldSupport : PackedScene
@export var ShieldTank : Node2D
@export var Wrong_fx : PackedScene
@export var tank_sprite : CompressedTexture2D

@export_category("Sounds")
@export var _appearSound: SoundData
@export var _desappearSound: SoundData
@export var _hitSound: SoundData
@export var _dieSound: SoundData
@export var _escapeSound: SoundData

@export_category("Mole Parameters")
@export var _moleData: MoleData
@export_range(0.5, 5, 0.1) var _lifeCooldown: float = 1.0
@export_range(0.1, 1, 0.05) var _desappearCooldown: float = 0.1
@export var _positionOffset: Vector2 = Vector2(0, -1)
@export var _ticketNumberBase: int = 1
@export var _isNegaMole: bool = false





var _isDead: bool = false
var _hasEscaped: bool = false
var _desappearCooldownCurrent: float
var _lifeCooldownCurrent: float
var _lifeCooldownStarted: bool = false
var _healthPoints: int = 1
var _eventManager: MoleEventManager

var _ticketGain: int = 0

func _ready() -> void:
	if (_sprite == null):
		_sprite = get_node_or_null("Alien") as Sprite2D

	ApplyMoleDataVisuals()

	_lifeCooldownCurrent = _lifeCooldown
	_desappearCooldownCurrent = _desappearCooldown
	_playfx(0, self.global_position)
	Anim.play("spawn")
	if (_appearSound != null):
		SoundPlayerManager.PlaySound(_appearSound)

	TriggerSpawnEffects()
	pass

func _process(delta: float) -> void:
	if (_lifeCooldownStarted && !_isDead):
		ProcessCooldown(delta)
	elif (_isDead):
		ProcessDesappear(delta)


func ProcessCooldown(delta: float):
	_lifeCooldownCurrent -= delta

	if (_lifeCooldownCurrent < 0 && !_hasEscaped):
		_hasEscaped = true
		_lifeCooldownStarted = false
		TriggerEscapeEffects()

		if not _isNegaMole:
			GameManager.PenalizeComboEscape()
		var escapeSfx: SoundData = _escapeSound if _escapeSound != null else _desappearSound
		if (escapeSfx != null):
			SoundPlayerManager.PlaySound(escapeSfx)
		Anim.play_backwards("spawn_2")
		# self.queue_free()
	pass


func ProcessDesappear(delta: float):
	_desappearCooldownCurrent -= delta
	self.modulate = Color(1, 1, 1, _desappearCooldownCurrent / _desappearCooldown)

	if (_desappearCooldownCurrent < 0):
		Anim.play_backwards("spawn_2")
		#self.queue_free()


func TakeDamage(damage: int) -> void:
	if (_isDead):
		return

	if (_eventManager != null && _eventManager.IsProtected(GetCell())):
		if (_hitSound != null):
			SoundPlayerManager.PlaySound(_hitSound)
		return

	if (_moleData != null && _eventManager != null):
		for effect in _moleData._hitEffects:
			if (effect != null):
				effect.OnHit(self, damage, _eventManager)

	_healthPoints -= maxi(damage, 1)
	if (_healthPoints == 1):
		if (_moleData != null && _moleData._displayName == "Tank"):
			Anim.play("Squish_shield")
			_sprite.texture = tank_sprite
			pass
		pass
	if (_healthPoints <= 0):
		Die()
	else:
		if (_hitSound != null):
			SoundPlayerManager.PlaySound(_hitSound)


func Die():
	if (_isDead):
		return

	_isDead = true

	Anim.play("death")

	var fxWindow := GetFxWindow()

	if _isNegaMole:
		GameManager.PenalizeComboNegaMole()
		if (fxWindow != null):
			fxWindow._face_hit()
	else:
		GameManager.AddCombo()
		var finalTickets: int = _ticketGain * GameManager.GetComboMultiplier()
		if (fxWindow != null):
			fxWindow._playfx(13, self.global_position, finalTickets)
			fxWindow._face_hit()
		GameManager.TicketGain(finalTickets)

	self.modulate = Color(669958)
	if (_dieSound != null):
		SoundPlayerManager.PlaySound(_dieSound)
	if (_moleData != null):
		if _moleData._displayName == "Explosive":
			var exploinstance = explo_fx.instantiate()
			add_child(exploinstance)
		if (_moleData._displayName) == "Negative":
			var wrongfx = Wrong_fx.instantiate()
			add_child(wrongfx)
		pass
	if (_moleData != null && _eventManager != null):
		print(_moleData._displayName)
		for effect in _moleData._deathEffects:
			if (effect != null):
				print("On death effect")
				effect.OnDeath(self, _eventManager)
		pass
	pass

func StartCooldown():
	_lifeCooldownStarted = true


func Setup(data: MoleData, waveTime: float, waveHealth: int, waveTickets: int, eventManager: MoleEventManager) -> void:
	_moleData = data
	_eventManager = eventManager
	_isNegaMole = false
	if (_moleData != null):
		for effect in _moleData._hitEffects:
			if (effect is MoleComboBreakEffectData):
				_isNegaMole = true
				break

	var healthMult: float = data._healthMultiplier if data != null else 1.0
	var bonusHealth: int = data._bonusHealth if data != null else 0
	var timeMult: float = data._lifeCooldownMultiplier if data != null else 1.0
	var ticketMult: float = data._ticketMultiplier if data != null else 1.0
	var bonusTickets: int = data._bonusTickets if data != null else 0

	_healthPoints = maxi(1, int(round(waveHealth * healthMult)) + bonusHealth)
	_lifeCooldown = maxf(0.1, waveTime * timeMult)
	_ticketGain = maxi(0, int(round((waveTickets + _ticketNumberBase) * ticketMult)) + bonusTickets)
	pass

func SetupStats(time: float, health: int, tickets: int):
	Setup(_moleData, time, health, tickets, _eventManager)
	pass

# Getter / Setter
func GetOffset() -> float:
	return _positionOffset.x


func SetZIndex(z: int):
	self.z_index = z
	pass

func GetCell() -> CellManager:
	return get_parent() as CellManager

func IsDead() -> bool:
	return _isDead

func GetMoleData() -> MoleData:
	return _moleData

func ProtectsCell(target: CellManager) -> bool:
	if (_moleData == null || _eventManager == null || _isDead):
		return false

	for effect in _moleData._spawnEffects:
		if (effect is MoleProtectNeighborsEffectData):
			if (effect.Protects(_eventManager, self, target)):
				return true
	return false

func ApplyMoleDataVisuals() -> void:
	
	#if _moleData != null:
		#if _moleData._displayName == "Support":
			#var shieldinstance = Shield
			#add_child(shieldinstance)
			#pass
	#
	#if (_moleData != null):
#
		#return
		
		
	if (_moleData == null):
		return
		
	if (_moleData._displayName == "Tank"):
		
		pass
	

	if (_sprite != null):
		if (_moleData._icon != null):
			_sprite.texture = _moleData._icon
		_sprite.modulate = _moleData._modulate

	if (_moleData._scale > 0.0):
		self.scale = Vector2.ONE * _moleData._scale

	if (_moleData._appearSound != null):
		_appearSound = _moleData._appearSound
	if (_moleData._hitSound != null):
		_hitSound = _moleData._hitSound
	if (_moleData._dieSound != null):
		_dieSound = _moleData._dieSound
	if (_moleData._escapeSound != null):
		_escapeSound = _moleData._escapeSound
	pass

func TriggerSpawnEffects() -> void:
	if (_moleData == null || _eventManager == null):
		return
	for effect in _moleData._spawnEffects:
		if (effect != null):
			effect.OnSpawn(self, _eventManager)
	pass

func TriggerEscapeEffects() -> void:
	if (_moleData == null || _eventManager == null):
		return
	for effect in _moleData._escapeEffects:
		if (effect != null):
			effect.OnEscape(self, _eventManager)
	pass

func GetFxWindow() -> Node:
	if (_eventManager != null && _eventManager._fxWindow != null):
		return _eventManager._fxWindow
	var scene := get_tree().current_scene
	if (scene != null):
		return scene.get_node_or_null("%Fenetre_fx")
	return null

func _playfx(nmbr: int, corr: Vector2):
	var instance = fx_array[nmbr].instantiate()
	instance.position = corr
	if "emitting" in instance:
		instance.emitting = true

	add_child(instance)
