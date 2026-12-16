@tool
class_name SoundData
extends Resource

@export_category("Audio")
@export var _sounds: Array[AudioStream] = []
@export var _bus: StringName = &"Master"

@export_category("Pitch")
@export_range(0.7, 1.5, 0.1) var _pitchMin: float = 1.0
@export_range(0.7, 1.5, 0.1) var _pitchMax: float = 1.0

@export_category("Volume")
@export_range(-80.0, 24.0, 0.5, "dB") var _gainDb: float = 0.0

@export_category("Test")
@warning_ignore("UNUSED_PRIVATE_CLASS_VARIABLE")
@export_tool_button("Play random", "AudioStreamPlayer") var _playTestButton: Callable = _play_test_sound
func _play_test_sound() -> void:
	if (!Engine.is_editor_hint()):
		return

	if _sounds.is_empty():
		push_warning("SoundPlayerManager: SoundData null or no sounds")
		return

	var editorInterface: Object = Engine.get_singleton("EditorInterface")
	if (!editorInterface):
		return

	var player := AudioStreamPlayer.new()
	editorInterface.get_base_control().add_child(player)
	
	player.stream = _sounds.pick_random()
	player.pitch_scale = randf_range(
		minf(_pitchMin, _pitchMax),
		maxf(_pitchMin, _pitchMax)
	)
	player.volume_db = _gainDb
	player.bus = _bus

	player.finished.connect(player.queue_free)
	player.play()
	pass