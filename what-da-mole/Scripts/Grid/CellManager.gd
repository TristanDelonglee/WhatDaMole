extends MeshInstance2D
class_name CellManager

var r_moleManager # : MoleManager

@export_category("Grid Parameters")
@export var _enabled: bool = false

func SetActive(enabled: bool) -> void:
	_enabled = enabled

	# Change color to black or white depending of enabled
	if(enabled):
		modulate = Color.WHITE
		print("cell enabled")
	else:
		modulate = Color.BLACK
		print("cell disabled")
	pass

func SetMole(mole : Node2D) -> void:
	self.add_child(mole)
	var moleManager : MoleManager = mole
	moleManager.StartCooldown()
	pass
