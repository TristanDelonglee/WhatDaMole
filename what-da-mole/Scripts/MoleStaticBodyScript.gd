extends StaticBody2D

@export var _MOLE_MANAGER : MoleManager

# func _on_StaticBody2D_input_event(viewport, event, shape_idx):
# 	if event.is_action_pressed("HammerBeat"):
# 		print("Hello")
# 		_MOLE_MANAGER.Die()

func _on_input_event(_camera, event, _position, _normal, _shape_idx):
	print ("input event recieved")
	if event.is_action_pressed("HammerBeat"):
		print("Mouse left button clicked on sphere!")
