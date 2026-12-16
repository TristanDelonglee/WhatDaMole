extends Node2D

@export var anim : AnimationPlayer
@export var Gamescene : PackedScene


func _on_button_play_pressed() -> void:
	anim.play("squish_play")
	pass # Replace with function body.


func _switchscene():
	var inst = Gamescene.instantiate()
	get_tree().root.add_child(inst)
	queue_free()
	pass


func _on_button_quit_pressed() -> void:
	anim.play("squish_quit")
	pass # Replace with function body.

func _quit():
	get_tree().quit()
pass


func _on_button_credits_pressed() -> void:
	anim.play("squish_credit")
	pass


func switch_credit():
	get_tree().change_scene_to_file("res://addons/credits/Credits.tscn")
	pass
	
func switch_option():
	get_tree().change_scene_to_file("res://Scenes/Options.tscn")
	pass

func _on_button_option_pressed() -> void:
	anim.play("squish_option")
	pass
