extends Sprite2D

@export var animplayer : AnimationPlayer

func _ready() -> void:
	
	animplayer.play("idle")
	
	pass
