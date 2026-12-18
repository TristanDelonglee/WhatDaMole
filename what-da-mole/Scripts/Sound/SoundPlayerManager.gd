extends Node

@export_category("References")
@export var _ambianceSounds : AudioStream
@export var _ambianceGain: float = 0.0
@export var _ambianceBusName: StringName = &"Ambiance"
@export var _ambianceCooldownToDelete : float = 360

var _ambiancePlayer : AudioStreamPlayer
var _startAmbiance : bool = false
var _isStartedAmbiance : bool = false

func _ready() -> void:
	_startAmbiance = false
	_isStartedAmbiance = false
	pass

func _process(delta: float) -> void:
	if(_ambianceCooldownToDelete > 0):
		_ambianceCooldownToDelete -= delta
	
	if(_ambianceCooldownToDelete <= 0 && _ambiancePlayer):
		# _ambiancePlayer.stop()
		_ambiancePlayer.is_queued_for_deletion()

	if(!_isStartedAmbiance && _startAmbiance):
		
		_isStartedAmbiance = true


func PlayAmbiance():
	print("Play ambiance")
	if _ambianceSounds == null:
		push_warning("SoundPlayerManager: _ambianceSounds null")
		return
	
	_ambiancePlayer = AudioStreamPlayer.new()
	add_child(_ambiancePlayer)

	_ambiancePlayer.stream = _ambianceSounds
	_ambiancePlayer.volume_db = _ambianceGain
	_ambiancePlayer.bus = _ambianceBusName

	_ambiancePlayer.finished.connect(_ambiancePlayer.queue_free)
	_ambiancePlayer.play()
	pass

# Warning : need to be modify in SoundData script too
func PlaySound(soundData: SoundData) -> void:
	if(GameManager._isEnd || GameManager._gameDurationCurrent <= 0 || GameManager._ticketNumberCurrent <= 0): return
	print("Play sound")
	if soundData == null or soundData._sounds.is_empty():
		push_warning("SoundPlayerManager: SoundData null or no sounds")
		return

	var player := AudioStreamPlayer.new()
	add_child(player)

	player.stream = soundData._sounds.pick_random()
	player.pitch_scale = randf_range(
		minf(soundData._pitchMin, soundData._pitchMax),
		maxf(soundData._pitchMin, soundData._pitchMax)
	)
	player.volume_db = soundData._gainDb
	player.bus = soundData._bus

	player.finished.connect(player.queue_free)
	player.play()
	pass

func Reset():
	_startAmbiance = false
	_isStartedAmbiance = false
	_ambianceCooldownToDelete = 360
