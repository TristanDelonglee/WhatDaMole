extends Node
class_name HammerManager

# Récupère les noeuds de la scène
@onready var pivot: Node2D = $Pivot
@onready var hammer_sprite: Sprite2D = $Pivot/Sprite2D
@onready var hit_area: Area2D = $Pivot/Area2D
@onready var shadow_area: Area2D = $Area2D
@onready var anim_player: AnimationPlayer = $Pivot/AnimationPlayer
@onready var sfx: AudioStreamPlayer2D = $Pivot/AudioStreamPlayer2D
@onready var shadow_sprite: Sprite2D = $Area2D/CollisionShape2D/Sprite2D
@onready var color_rect: ColorRect = $Area2D/CollisionShape2D/Sprite2D/ColorRect

# Décalage du marteau par rapport au curseur au repos
@export var idle_offset: Vector2 = Vector2(90.0, -50.0)
# Décalage visuel du marteau au moment où il frappe sur le curseur
@export var strike_offset: Vector2 = Vector2(60.0, 0.0)
# Sprites du marteau (au repos et pendant la frappe)
@export var idle_texture: Texture2D
@export var strike_texture: Texture2D
# Souplesse du suivi au repos
@export var follow_smoothness: float = 14.0
# Temps pendant lequel le marteau reste plaqué au sol lors de l'impact
@export var strike_duration: float = 0.25
# Durée customisable de l'animation de retour du marteau (bloque le clic tant qu'elle dure)
@export var return_duration: float = 0.5
# Dégâts envoyés à la cible
@export var hammer_damage: int = 1
# Rayon de base en pixels
@export var base_radius: float = 16.0
# Multiplicateur de taille de la zone d'impact, de l'ombre et du ColorRect
@export var shadow_target_size: float = 1.0:
	set(value):
		shadow_target_size = value
		if is_node_ready():
			_apply_impact_size()
@export var shadow_size_percent: float = 0.1
# Zone du shop
@export var shop_zone: Control

# Son associé à l'animation du marteau au clic
@export_category("Sounds")
@export var _tapSound: SoundData

enum State {FOLLOW, STRIKING, RETURNING}
var current_state: State = State.FOLLOW

var strike_target: Vector2 = Vector2.ZERO
var return_start_pos: Vector2 = Vector2.ZERO
var state_elapsed: float = 0.0

var shadow_circle: CircleShape2D
var shadow_sprite_base_scale: Vector2 = Vector2.ONE
var color_rect_base_scale: Vector2 = Vector2.ONE
var color_rect_base_pos: Vector2 = Vector2.ZERO

# Position virtuelle du curseur à l'écran (pilotée par GameManager.mouse_sensitivity)
var virtual_mouse_screen_pos: Vector2 = Vector2.ZERO
var is_warping_mouse: bool = false

func _ready() -> void:
	virtual_mouse_screen_pos = get_viewport().get_mouse_position()
	# Masque le curseur système sans le piéger dans la fenêtre
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	shadow_area.scale = Vector2.ONE

	if shadow_sprite:
		shadow_sprite_base_scale = shadow_sprite.scale
	if color_rect:
		color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		color_rect_base_scale = color_rect.scale
		color_rect_base_pos = color_rect.position

	if hammer_sprite:
		if idle_texture == null:
			idle_texture = hammer_sprite.texture
		else:
			hammer_sprite.texture = idle_texture

	_setup_shadow_shape()
	_apply_impact_size()
	_set_color_rect_progress(1.0)


func _exit_tree() -> void:
	# Réaffiche le curseur système si on quitte la scène de jeu (ex. : retour au menu)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


# Met à jour la position du curseur et synchronise le curseur système pour les boutons UI
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if is_warping_mouse:
			is_warping_mouse = false
			return

		var sensitivity: float = GameManager.mouse_sensitivity if "mouse_sensitivity" in GameManager else 1.0
		if is_equal_approx(sensitivity, 1.0):
			virtual_mouse_screen_pos = event.position
			return

		var viewport_size := get_viewport().get_visible_rect().size
		virtual_mouse_screen_pos = (virtual_mouse_screen_pos + event.relative * sensitivity).clamp(Vector2.ZERO, viewport_size)
		is_warping_mouse = true
		Input.warp_mouse(virtual_mouse_screen_pos)


# Convertit la position du curseur virtuel en coordonnées du monde 2D
func _get_virtual_mouse_world_pos() -> Vector2:
	return shadow_area.get_canvas_transform().affine_inverse() * virtual_mouse_screen_pos


func _physics_process(_delta: float) -> void:
	if current_state == State.STRIKING:
		shadow_area.global_position = strike_target
	else:
		shadow_area.global_position = _get_virtual_mouse_world_pos()


func _process(delta: float) -> void:
	var mouse_pos: Vector2 = _get_virtual_mouse_world_pos()
	var rest_pos: Vector2 = mouse_pos + idle_offset

	var min_shadow_factor: float = shadow_target_size * shadow_size_percent
	var max_shadow_factor: float = shadow_target_size

	match current_state:
		State.FOLLOW:
			var t := 1.0 - exp(-follow_smoothness * delta)
			pivot.global_position = pivot.global_position.lerp(rest_pos, t)
			_apply_visual_scales(min_shadow_factor)

		State.STRIKING:
			state_elapsed += delta
			var duration := maxf(strike_duration, 0.001)
			var progress := clampf(state_elapsed / duration, 0.0, 1.0)

			# Maintient le marteau téléporté sur la cible avec Strike Offset
			pivot.global_position = strike_target + strike_offset

			# L'ombre grandit
			var current_factor := lerpf(min_shadow_factor, max_shadow_factor, progress)
			_apply_visual_scales(current_factor)

			if progress >= 1.0:
				_start_return()

		State.RETURNING:
			state_elapsed += delta
			var duration := maxf(return_duration, 0.001)
			var progress := clampf(state_elapsed / duration, 0.0, 1.0)

			# Ramène progressivement le marteau vers sa position au repos
			pivot.global_position = return_start_pos.lerp(rest_pos, progress)

			# L'ombre rétrécit
			var current_factor := lerpf(max_shadow_factor, min_shadow_factor, progress)
			_apply_visual_scales(current_factor)

			# Fait évoluer le paramètre "progress" du ShaderMaterial de 0 à 1
			_set_color_rect_progress(progress)

			if progress >= 1.0:
				_set_color_rect_progress(1.0)
				if anim_player:
					anim_player.speed_scale = 1.0
				if hammer_sprite and idle_texture:
					hammer_sprite.texture = idle_texture
				current_state = State.FOLLOW


# Applique la taille de l'ombre tout en maintenant le ColorRect enfant à la taille shadow_target_size
func _apply_visual_scales(current_shadow_factor: float) -> void:
	if shadow_sprite:
		shadow_sprite.scale = shadow_sprite_base_scale * current_shadow_factor

	if color_rect:
		var safe_factor := maxf(current_shadow_factor, 0.0001)
		var compensation := shadow_target_size / safe_factor
		color_rect.scale = color_rect_base_scale * compensation
		color_rect.position = color_rect_base_pos * compensation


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


# Modifie dynamiquement la taille de la zone d'impact
func update_impact_size(new_size: float) -> void:
	shadow_target_size = new_size


# Applique le rayon physique et les échelles visuelles sans réassigner shadow_target_size
func _apply_impact_size() -> void:
	if shadow_circle == null:
		_setup_shadow_shape()
	shadow_circle.radius = base_radius * shadow_target_size

	if current_state == State.FOLLOW:
		_apply_visual_scales(shadow_target_size * shadow_size_percent)
	else:
		_apply_visual_scales(shadow_target_size)


# Met à jour le paramètre "progress" du ShaderMaterial du ColorRect
func _set_color_rect_progress(value: float) -> void:
	if color_rect and color_rect.material is ShaderMaterial:
		(color_rect.material as ShaderMaterial).set_shader_parameter("progress", value)


# Bloque tout nouveau clic tant que le marteau n'a pas fini son retour ou si on clique sur la boutique
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if current_state == State.FOLLOW and not _is_clicking_shop():
			_start_strike(shadow_area.get_global_mouse_position())

# Vérifie si le curseur se trouve sur un élément ou la zone de la boutique
func _is_clicking_shop() -> bool:
	var screen_mouse_pos := get_viewport().get_mouse_position()

	# 1. Vérifie si le curseur est dans le panneau de boutique
	if shop_zone != null and shop_zone.is_visible_in_tree():
		if shop_zone.get_global_rect().has_point(screen_mouse_pos):
			return true

	# 2. Vérifie si le curseur survole une UI
	var hovered := get_viewport().gui_get_hovered_control()
	if hovered != null and (hovered is BaseButton or hovered.mouse_filter == Control.MOUSE_FILTER_STOP):
		return true

	# 3. Vérifie si le curseur pointe sur un objet de la boutique
	var space_state := shadow_area.get_world_2d().direct_space_state
	var query := PhysicsPointQueryParameters2D.new()
	query.position = shadow_area.get_global_mouse_position()
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.exclude = [shadow_area.get_rid()]

	for item in space_state.intersect_point(query, 16):
		var collider := item.get("collider") as Node
		if _is_shop_node(collider):
			return true

	return false

# Remonte les parents du collider pour voir s'il appartient à un script du dossier Shop
func _is_shop_node(node: Node) -> bool:
	var current: Node = node
	while current != null:
		if current.is_in_group("shop"):
			return true
		var script := current.get_script() as Script
		if script != null and "Shop" in script.resource_path:
			return true
		current = current.get_parent()
	return false

# Démarre la frappe
func _start_strike(target_pos: Vector2) -> void:
	strike_target = target_pos
	pivot.global_position = target_pos + strike_offset
	shadow_area.global_position = target_pos

	state_elapsed = 0.0
	current_state = State.STRIKING

	# Initialise l'ombre à sa taille réduite et le shader du ColorRect à 0
	_apply_visual_scales(shadow_target_size * shadow_size_percent)
	_set_color_rect_progress(0.0)

	# Change le sprite de Idle Texture en Strike Texture
	if hammer_sprite and strike_texture:
		hammer_sprite.texture = strike_texture

	# Détecte et avertit toutes les taupes présentes dans l'Area2D
	_notify_targets_at(target_pos)

	if anim_player and anim_player.has_animation("hit"):
		anim_player.speed_scale = 1.0
		anim_player.stop()
		anim_player.play("hit")

	%Fenetre_fx._playfx(4, virtual_mouse_screen_pos)
	%Fenetre_fx._smallshake()
	if (_tapSound != null):
		SoundPlayerManager.PlaySound(_tapSound)


# Démarre le retour progressif vers (curseur + idle_offset) sur return_duration
func _start_return() -> void:
	return_start_pos = pivot.global_position
	state_elapsed = 0.0
	current_state = State.RETURNING

	# Synchronise l'animation "return" de l'AnimationPlayer avec return_duration
	if anim_player and anim_player.has_animation("return"):
		var duration := maxf(return_duration, 0.001)
		var anim_length := anim_player.get_animation("return").length
		anim_player.speed_scale = anim_length / duration
		anim_player.play("return")


# Détecte toutes les taupes présentes dans shadow_area ($Area2D)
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

	# Aucune taupe dans la zone d'impact
	if hit_targets.is_empty():
		GameManager.PenalizeComboMiss()
		return

	for target in hit_targets:
		if (target.has_method("TakeDamage")):
			target.TakeDamage(hammer_damage)
		else:
			target.Die()


# Remonte la hiérarchie du nœud touché jusqu'à trouver MoleManager
func _find_mole_target(node: Node) -> Node:
	var current: Node = node
	while current != null:
		if current is MoleManager or current.has_method("Die"):
			return current
		current = current.get_parent()
	return null


# Shop
func IncreaseDamage(amount: int) -> void:
	print("IncreaseDamage")
	hammer_damage += amount

func IncreaseHammerSize(size: float) -> void:
	print("IncreaseHammerSize")
	self.scale = Vector2(self.scale.x + size, self.scale.y + size)

func IncreaseReturnDuration(duration: float) -> void:
	print("IncreaseReturnDuration")
	return_duration += duration
