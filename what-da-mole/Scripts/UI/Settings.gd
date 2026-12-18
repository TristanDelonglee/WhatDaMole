extends Node

@export var sensitivity_slider: HSlider
@export var _sound : AudioStream
@export var _volumeDiv : float = 10.0

var is_muted_by_checkbox: bool = false

var _masterBusIdx: int = 0
var _ambianceBusIdx: int = 0
var _uiBusIdx: int = 0
var _sfxBusIdx: int = 0

func _ready() -> void:
	_masterBusIdx = AudioServer.get_bus_index("Master")
	_ambianceBusIdx = AudioServer.get_bus_index("Ambiance")
	_uiBusIdx = AudioServer.get_bus_index("UI")
	_sfxBusIdx = AudioServer.get_bus_index("SFX")

	# Configure le slider de sensibilité de 10 à 100 (50 % = vitesse normale x1.0)
	if sensitivity_slider:
		sensitivity_slider.min_value = 10.0
		sensitivity_slider.max_value = 100.0
		sensitivity_slider.step = 1.0
		sensitivity_slider.value = 50.0
	_on_sensitivity_slider_value_changed(50.0)

func _on_sensitivity_slider_value_changed(value: float) -> void:
	# 50 % -> 1.0 (normal) | 25 % -> 0.5 (2x plus lent) | 100 % -> 2.0 (2x plus rapide)
	GameManager.mouse_sensitivity = maxf(value, 5.0) / 50.0

func _on_back_btn_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/MainMenu_test.tscn")

func _on_options_master_value_changed(value: float) -> void:
	if value <= 0.0:
		AudioServer.set_bus_mute(_masterBusIdx, true)
	else:
		AudioServer.set_bus_mute(_masterBusIdx, is_muted_by_checkbox)
		AudioServer.set_bus_volume_db(_masterBusIdx, value / _volumeDiv)
	pass # Replace with function body.

func _on_options_ambiance_value_changed(value: float) -> void:
	if value <= 0.0:
		AudioServer.set_bus_mute(_ambianceBusIdx, true)
	else:
		AudioServer.set_bus_mute(_ambianceBusIdx, is_muted_by_checkbox)
		AudioServer.set_bus_volume_db(_ambianceBusIdx, value / _volumeDiv)
	pass # Replace with function body.

func _on_options_sfx_value_changed(value: float) -> void:
	if value <= 0.0:
		AudioServer.set_bus_mute(_sfxBusIdx, true)
	else:
		AudioServer.set_bus_mute(_sfxBusIdx, is_muted_by_checkbox)
		AudioServer.set_bus_volume_db(_sfxBusIdx, value / _volumeDiv)
	pass # Replace with function body.

func _on_options_ui_value_changed(value: float) -> void:
	if value <= 0.0:
		AudioServer.set_bus_mute(_uiBusIdx, true)
	else:
		AudioServer.set_bus_mute(_uiBusIdx, is_muted_by_checkbox)
		AudioServer.set_bus_volume_db(_uiBusIdx, value / _volumeDiv)
	pass # Replace with function body.

func _on_options_master_drag_ended(valueChanged: bool):
	if(!valueChanged):
		return
	PlaySound(_masterBusIdx)
	pass

func _on_options_ambiance_drag_ended(valueChanged: bool):
	if(!valueChanged):
		return
	PlaySound(_ambianceBusIdx)
	pass

func _on_options_sfx_drag_ended(valueChanged: bool):
	if(!valueChanged):
		return
	PlaySound(_sfxBusIdx)
	pass

func _on_options_ui_drag_ended(valueChanged: bool):
	if(!valueChanged):
		return
	PlaySound(_uiBusIdx)
	pass


func PlaySound(busIdx):
	if (!_sound):
		push_warning("Settings: SoundData null or no sounds")
		return

	var player := AudioStreamPlayer.new()
	self.add_child(player)
	
	player.stream = _sound
	player.bus = AudioServer.get_bus_name(busIdx)

	player.finished.connect(player.queue_free)
	player.play()
	pass