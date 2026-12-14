extends Control

@export var fx_array : Array[PackedScene]
signal wrongtaupe

func _ready() -> void:

	pass

func _playfx(nmbr:int, corr : Vector2):
	
	var instance = fx_array[nmbr].instantiate()
	instance.position = corr
	if "emitting" in instance:
		instance.emitting = true
		
	add_child(instance)
	pass

func _unhandled_input(event):
	if event is InputEventMouseButton:
		if event.button_index == 1:
			if event.pressed:
				_playfx(0, get_viewport().get_mouse_position())
	pass
