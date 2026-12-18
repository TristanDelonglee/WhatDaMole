extends Node2D

@export var anim: AnimationPlayer
@export var Gamescene: PackedScene
@export var hammer_manager: HammerManager

var _is_button_busy: bool = false

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func _trigger_button_strike(anim_name: String) -> void:
	if _is_button_busy:
		return
	_is_button_busy = true

	if hammer_manager != null:
		hammer_manager.strike_menu_button()

	if anim != null:
		anim.play(anim_name)


func _on_button_play_pressed() -> void:
	_trigger_button_strike("squish_play")
	$Control2/ClickPlayer.play()

func _switchscene() -> void:
	var inst := Gamescene.instantiate()
	get_tree().root.add_child(inst)
	get_tree().current_scene = inst
	queue_free()


func _on_button_quit_pressed() -> void:
	_trigger_button_strike("squish_quit")
	$Control2/ClickPlayer.play()

func _quit() -> void:
	get_tree().quit()
	

func _on_button_credits_pressed() -> void:
	_trigger_button_strike("squish_credit")
	$Control2/ClickPlayer.play()

func switch_credit() -> void:
	get_tree().change_scene_to_file("res://addons/credits/Credits.tscn")


func switch_option() -> void:
	get_tree().change_scene_to_file("res://Scenes/Options.tscn")


func _on_button_option_pressed() -> void:
	_trigger_button_strike("squish_option")
	$Control2/ClickPlayer.play()

func _on_button_play_mouse_entered() -> void:
	$Control2/HoverPlayer.play()


func _on_button_option_mouse_entered() -> void:
	$Control2/HoverPlayer.play()
	
func _on_button_quit_mouse_entered() -> void:
	$Control2/HoverPlayer.play()
	
func _on_button_credits_mouse_entered() -> void:
	$Control2/HoverPlayer.play()
