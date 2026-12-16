extends Node2D

@export var emitters : Array[GPUParticles2D]
@export var lifeTime = 0

func _ready() -> void:
	startEmitters()
	getLifetime()
	await get_tree().create_timer(lifeTime).timeout
	disposeOfEmitters()
	queue_free()

	pass


func _go():
	startEmitters()
	getLifetime()
	await get_tree().create_timer(lifeTime).timeout
	disposeOfEmitters()
	queue_free()

func getLifetime():
	for emitter in emitters:
		if emitter.lifetime > lifeTime:
			lifeTime = emitter.lifetime


func _on_DisposeTimer_timeout():
	disposeOfEmitters()
	queue_free()


func startEmitters():
	for emitter in emitters:
		emitter.emitting = true


func disposeOfEmitters():
	for emitter in emitters:
		emitter.queue_free()


func _on_fenetre_fx_wrongtaupe() -> void:
	_go()
	pass # Replace with function body.
