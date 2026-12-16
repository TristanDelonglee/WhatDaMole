extends Node

@export_category("References")
@export var _ambianceSounds : AudioStream
@export var _ambianceGain: float = 0.0
@export var _ambianceBus: StringName = &"Ambiance"

var _ambiancePlayer : AudioStreamPlayer

func _ready() -> void:
	PlayAmbiance()
	GameManager.e_endGame.connect(EndAmbiance)
	pass

func PlayAmbiance():
	if _ambianceSounds == null:
		push_warning("SoundPlayerManager: _ambianceSounds null")
		return
	
	_ambiancePlayer = AudioStreamPlayer.new()
	add_child(_ambiancePlayer)

	_ambiancePlayer.stream = _ambianceSounds
	_ambiancePlayer.volume_db = _ambianceGain
	_ambiancePlayer.bus = _ambianceBus

	_ambiancePlayer.finished.connect(_ambiancePlayer.queue_free)
	_ambiancePlayer.play()
	pass

# Warning : need to be modify in SoundData script too
func PlaySound(soundData: SoundData) -> void:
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

func EndAmbiance():
	_ambiancePlayer.stop()
	pass
