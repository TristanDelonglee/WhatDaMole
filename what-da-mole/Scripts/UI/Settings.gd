extends Node

@onready var volume_slider: HSlider = $VolumeSlider
@onready var sensitivity_slider: HSlider = $SensitivitySlider

var is_muted_by_checkbox: bool = false
var default_volume_db: float = 0.0


func _ready() -> void:
	# Mémorise le volume par défaut configuré dans l'onglet Audio de Godot
	default_volume_db = AudioServer.get_bus_volume_db(0)

	# Configure le slider de volume de 0 à 100 (100 = volume par défaut)
	if volume_slider:
		volume_slider.min_value = 0.0
		volume_slider.max_value = 100.0
		volume_slider.step = 1.0
		volume_slider.value = 100.0
	_on_volume_value_changed(100.0)

	# Configure le slider de sensibilité de 10 à 100 (50 % = vitesse normale x1.0)
	if sensitivity_slider:
		sensitivity_slider.min_value = 10.0
		sensitivity_slider.max_value = 100.0
		sensitivity_slider.step = 1.0
		sensitivity_slider.value = 50.0
	_on_sensitivity_slider_value_changed(50.0)


func _on_volume_value_changed(value: float) -> void:
	var max_val: float = volume_slider.max_value if volume_slider else 100.0
	var ratio: float = clampf(value / maxf(max_val, 0.001), 0.0, 1.0)

	if ratio <= 0.0:
		AudioServer.set_bus_mute(0, true)
	else:
		AudioServer.set_bus_mute(0, is_muted_by_checkbox)
		# À 100 %, linear_to_db(1.0) = 0 dB -> reste exactement au volume par défaut
		AudioServer.set_bus_volume_db(0, default_volume_db + linear_to_db(ratio))


func _on_check_box_toggled(toggled_on: bool) -> void:
	is_muted_by_checkbox = toggled_on
	var slider_is_zero := volume_slider != null and volume_slider.value <= 0.0
	AudioServer.set_bus_mute(0, is_muted_by_checkbox or slider_is_zero)


func _on_sensitivity_slider_value_changed(value: float) -> void:
	# 50 % -> 1.0 (normal) | 25 % -> 0.5 (2x plus lent) | 100 % -> 2.0 (2x plus rapide)
	GameManager.mouse_sensitivity = maxf(value, 5.0) / 50.0


func _on_back_btn_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/MainMenu_test.tscn")
