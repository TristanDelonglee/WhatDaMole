extends Node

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
