extends Control

@export var fx_array: Array[PackedScene]
@export var faces: Array[CompressedTexture2D]
@export var screen_shake: ColorRect
@export var shop_face: Sprite2D
@export var shop: Node2D
@export var anim: AnimationPlayer
@export var fade_screen: ColorRect
@warning_ignore("UNUSED_SIGNAL")
signal wrongtaupe


func _ready() -> void:
	fade_screen.visible = true
	anim.play("ouverture")
	
	
	for n in shop._slots:
		n.e_slotClicked.connect(_face_sold)
		pass
	pass

func _playfx(nmbr: int, corr: Vector2= Vector2(0.0,0.0), a=1):
	var instance = fx_array[nmbr].instantiate()
	instance.position = corr
	if "emitting" in instance:
		instance.emitting = true
	if nmbr == 13 :
		var amnt = a 
		if a == 0:
			amnt = 1
			pass
		instance.set("amount", amnt)
		pass
		
	add_child(instance)
	pass

func _unhandled_input(event):
	if event is InputEventMouseButton:
		if event.button_index == 1:
			if event.pressed:
				#_playfx(4, get_viewport().get_mouse_position())
				#_smallshake()
				pass
	pass


func _smallshake():
	var tween = get_tree().create_tween()
	tween.tween_property(screen_shake.material, 'shader_parameter/ShakeStrength', 0.1, 0.05)
	tween.tween_property(screen_shake.material, 'shader_parameter/ShakeStrength', 0.0, 0.15)
	pass

func _mediumshake():
	var tween = get_tree().create_tween()
	tween.tween_property(screen_shake.material, 'shader_parameter/ShakeStrength', 0.1, 0.5)
	tween.tween_property(screen_shake.material, 'shader_parameter/ShakeStrength', 0.0, 0.7)
	pass
	

func _bigshake():
	var tween = get_tree().create_tween()
	tween.tween_property(screen_shake.material, 'shader_parameter/ShakeStrength', 0.5, 0.5)
	tween.tween_property(screen_shake.material, 'shader_parameter/ShakeStrength', 0.0, 0.5)
	pass

func _face_hit():
	shop_face.texture = faces[1]
	var tween = get_tree().create_tween()
	tween.tween_property(shop_face, 'texture', faces[0], 0.7)
	
	pass
	
func _face_sold(a):
	shop_face.texture = faces[2]
	var tween = get_tree().create_tween()
	tween.tween_property(shop_face, 'texture', faces[0], 1.0)
	
	pass
