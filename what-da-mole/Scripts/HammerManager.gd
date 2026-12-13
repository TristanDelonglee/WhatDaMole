extends Node

@onready var sprite_2d: Sprite2D = $Pivot/Sprite2D

@export var speed = 200
var velocity = Vector2()
var mouse_position = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func _physics_process(delta):
	velocity = Vector2(0, 0)
	mouse_position = get_viewport().get_mouse_position()
	var direction = (mouse_position - self.position).normalized()
	velocity = direction * speed
	
