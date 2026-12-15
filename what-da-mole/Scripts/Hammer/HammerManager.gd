extends Node

# Récupère les noeuds de la scène
@onready var pivot: Node2D = $Pivot
@onready var hammer_sprite: Sprite2D = $Pivot/Sprite2D
@onready var hit_area: Area2D = $Pivot/Area2D
@onready var shadow_area: Area2D = $Area2D
@onready var anim_player: AnimationPlayer = $Pivot/AnimationPlayer
@onready var sfx: AudioStreamPlayer2D = $Pivot/AudioStreamPlayer2D
@onready var shadow_sprite : Sprite2D = $Area2D/CollisionShape2D/ShadowSprite
@onready var target_sprite2D : Sprite2D = $Area2D/CollisionShape2D/Target

# Décalage du marteau par rapport au curseur au repos
@export var idle_offset: Vector2 = Vector2(80.0, -60.0)
# Décalage visuel du marteau au moment où il frappe sur le curseur
@export var strike_offset: Vector2 = Vector2.ZERO
# Sprites du marteau (au repos et pendant la frappe)
@export var idle_texture: Texture2D
@export var strike_texture: Texture2D
# Souplesse du suivi au repos
@export var follow_smoothness: float = 14.0
# Temps pendant lequel le marteau reste plaqué au sol lors de l'impact
@export var strike_duration: float = 0.12
# Délai minimal entre deux clics (cooldown / retour)
@export var return_duration: float = 1.0
# Dégâts envoyés à la cible
@export var hammer_damage: int = 1
# Rayon de base en pixels
@export var base_radius: float = 16.0
# Multiplicateur de taille de la zone d'impact et de l'ombre
@export var shadow_target_size: float = 1.0
@export var shadow_size_percent: float = 0.1
# Son associé à l'animation du marteau on click
@export_category("Sounds")
@export var _tapSound: SoundData


enum State {FOLLOW, STRIKING, RETURNING}
var current_state: State = State.FOLLOW

var strike_start_pos: Vector2 = Vector2.ZERO
var strike_target: Vector2 = Vector2.ZERO
var return_start_pos: Vector2 = Vector2.ZERO
var state_elapsed: float = 0.0
var cooldown_timer: float = 0.0

var shadow_circle: CircleShape2D
var target_sprite: Node2D = null
var target_sprite_base_scale: Vector2 = Vector2.ONE


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	shadow_area.scale.x = shadow_target_size
	shadow_area.scale.y = shadow_target_size
	shadow_sprite.scale.x = shadow_target_size * shadow_size_percent
	shadow_sprite.scale.y = shadow_target_size * shadow_size_percent
	target_sprite2D.scale.x = shadow_target_size
	target_sprite2D.scale.y = shadow_target_size

	# Mémorise automatiquement le sprite de base s'il n'est pas renseigné dans l'inspecteur
	if hammer_sprite:
		if idle_texture == null:
			idle_texture = hammer_sprite.texture
		else:
			hammer_sprite.texture = idle_texture

	_setup_shadow_shape()
	_setup_shadow_visual()
	update_impact_size(shadow_target_size)


func _physics_process(_delta: float) -> void:
	if current_state == State.STRIKING:
		shadow_area.global_position = strike_target
	else:
		shadow_area.global_position = shadow_area.get_global_mouse_position()


func _process(delta: float) -> void:
	if cooldown_timer > 0.0:
		cooldown_timer = maxf(cooldown_timer - delta, 0.0)

	var mouse_pos: Vector2 = shadow_area.get_global_mouse_position()
	var rest_pos: Vector2 = mouse_pos + idle_offset

	match current_state:
		State.FOLLOW:
			var t := 1.0 - exp(-follow_smoothness * delta)
			pivot.global_position = pivot.global_position.lerp(rest_pos, t)

		State.STRIKING:
			state_elapsed += delta
			var duration := maxf(strike_duration, 0.001)
			var progress := clampf(state_elapsed / duration, 0.0, 1.0)
			# Maintient le marteau téléporté sur la cible avec son offset visuel
			pivot.global_position = strike_target + strike_offset
			shadow_sprite.scale.x = max(shadow_target_size * progress, shadow_target_size * shadow_size_percent)
			shadow_sprite.scale.y = max(shadow_target_size * progress, shadow_size_percent * shadow_size_percent)

			if progress >= 1.0:
				_start_return()

		State.RETURNING:
			state_elapsed += delta
			var duration := maxf(return_duration, 0.001)
			var progress := clampf(state_elapsed / duration, 0.0, 1.0)

			pivot.global_position = return_start_pos.lerp(rest_pos, progress)
			shadow_sprite.scale.x = max(shadow_target_size * 1-progress, shadow_target_size * shadow_size_percent)
			shadow_sprite.scale.y = max(shadow_target_size * 1-progress, shadow_target_size * shadow_size_percent)

			if progress >= 1.0:
				# Revient sur le sprite de base une fois le cooldown/retour terminé
				if hammer_sprite and idle_texture:
					hammer_sprite.texture = idle_texture
				current_state = State.FOLLOW


# Prépare ou récupère la forme circulaire de shadow_area
func _setup_shadow_shape() -> void:
	var shape_node: CollisionShape2D = null
	for child in shadow_area.get_children():
		if child is CollisionShape2D:
			shape_node = child
			break

	if shape_node == null:
		shape_node = CollisionShape2D.new()
		shadow_area.add_child(shape_node)

	if shape_node.shape is CircleShape2D:
		shadow_circle = shape_node.shape.duplicate() as CircleShape2D
	else:
		shadow_circle = CircleShape2D.new()

	shape_node.shape = shadow_circle


# Récupère le sprite de l'ombre enfant de shadow_area et mémorise son échelle initiale
func _setup_shadow_visual() -> void:
	for child in shadow_area.get_children():
		if child is Node2D and not (child is CollisionShape2D):
			target_sprite = child
			target_sprite_base_scale = target_sprite.scale
			break


# Modifie dynamiquement la taille du cercle d'impact et du sprite de l'ombre
func update_impact_size(new_size: float) -> void:
	shadow_target_size = new_size

	if shadow_circle == null:
		_setup_shadow_shape()
	shadow_circle.radius = base_radius * shadow_target_size

	if target_sprite == null:
		_setup_shadow_visual()
	if target_sprite != null:
		target_sprite.scale = target_sprite_base_scale * shadow_target_size


# Intercepte les clics
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if cooldown_timer <= 0.0 and current_state != State.RETURNING and current_state != State.STRIKING:
			_start_strike(shadow_area.get_global_mouse_position())


# Démarre la frappe, téléporte le marteau et détecte immédiatement les taupes
func _start_strike(target_pos: Vector2) -> void:
	strike_start_pos = pivot.global_position
	strike_target = target_pos
	pivot.global_position = target_pos + strike_offset
	shadow_area.global_position = target_pos
	state_elapsed = 0.0
	cooldown_timer = maxf(return_duration, 0.0)
	current_state = State.STRIKING

	if hammer_sprite and strike_texture:
		hammer_sprite.texture = strike_texture

	_notify_targets_at(target_pos)

	if anim_player and anim_player.has_animation("hit"):
		anim_player.stop()
		anim_player.play("hit")
		
	SoundPlayerManager.PlaySound(_tapSound)


func _start_return() -> void:
	return_start_pos = pivot.global_position
	state_elapsed = 0.0
	current_state = State.RETURNING


func _notify_targets_at(center_pos: Vector2) -> void:
	if shadow_circle == null:
		_setup_shadow_shape()

	var space_state := shadow_area.get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shadow_circle
	query.transform = Transform2D(0.0, center_pos)
	query.collision_mask = shadow_area.collision_mask
	query.collide_with_bodies = true
	query.collide_with_areas = true
	query.exclude = [shadow_area.get_rid()]

	var results := space_state.intersect_shape(query, 32)
	var hit_targets: Array[Node] = []

	for item in results:
		var collider := item.get("collider") as Node
		if collider == null:
			continue

		var target := _find_mole_target(collider)
		if target and target not in hit_targets:
			hit_targets.append(target)

	for target in hit_targets:
		target.Die()


# Remonte la hiérarchie du nœud touché jusqu'à trouver MoleManager
func _find_mole_target(node: Node) -> Node:
	var current: Node = node
	while current != null:
		if current is MoleManager or current.has_method("Die"):
			return current
		current = current.get_parent()
	return null
