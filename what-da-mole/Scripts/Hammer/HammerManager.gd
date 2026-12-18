extends Node2D
class_name HammerManager

# Récupère les noeuds de la scène
@onready var pivot: Node2D = $Pivot
@onready var hammer_sprite: Sprite2D = $Pivot/Sprite2D
@onready var hit_area: Area2D = $Pivot/Area2D
@onready var shadow_area: Area2D = $Area2D
@onready var anim_player: AnimationPlayer = $Pivot/AnimationPlayer
@onready var sfx: AudioStreamPlayer2D = $Pivot/AudioStreamPlayer2D
@onready var shadow_sprite: Sprite2D = $Area2D/CollisionShape2D/Sprite2D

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
# Rayon de base en pixels (correspondant à l'ombre avant shadow_visual_scale)
@export var base_radius: float = 16.0
# Multiplicateur visuel de base de l'ombre (3.0 conserve la taille actuelle)
@export var shadow_visual_scale: float = 3.0:
	set(value):
		shadow_visual_scale = maxf(value, 0.1)
		if is_node_ready():
			_apply_impact_size()
# Multiplicateur de générosité de la zone de frappe par rapport à l'ombre (ex. 1.2 = +20 %)
@export var hitbox_generosity: float = 1.2:
	set(value):
		hitbox_generosity = maxf(value, 0.1)
		if is_node_ready():
			_apply_impact_size()
# Ratio de croissance du marteau par rapport à l'ombre (0.08 = 12x moins vite que l'ombre)
@export var hammer_growth_ratio: float = 0.08:
	set(value):
		hammer_growth_ratio = maxf(value, 0.0)
		if is_node_ready():
			_apply_impact_size()
# Plafond d'agrandissement du sprite du marteau (1.35 = +35 % maximum par rapport à la taille initiale)
@export var hammer_max_scale_multiplier: float = 1.35:
	set(value):
		hammer_max_scale_multiplier = maxf(value, 1.0)
		if is_node_ready():
			_apply_impact_size()
# Multiplicateur appliqué au bonus de taille reçu depuis le shop
@export var shop_size_upgrade_multiplier: float = 0.8
# Gain minimal de taille garanti à chaque achat positif dans le shop
@export var shop_size_min_step: float = 0
# Multiplicateur de taille de la zone d'impact et de l'ombre
@export var shadow_target_size: float = 1.0:
	set(value):
		shadow_target_size = maxf(value, 0.1)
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

var shadow_shape_node: CollisionShape2D = null
var shadow_circle: CircleShape2D
var query_circle: CircleShape2D
var root_base_scale: Vector2 = Vector2.ONE
var shadow_sprite_base_scale: Vector2 = Vector2.ONE
var shadow_pop_multiplier: float = 1.0
var _shadow_pop_tween: Tween = null

# Position virtuelle du curseur à l'écran (pilotée par GameManager.mouse_sensitivity)
var virtual_mouse_screen_pos: Vector2 = Vector2.ZERO
var is_warping_mouse: bool = false

func _ready() -> void:
	virtual_mouse_screen_pos = get_viewport().get_mouse_position()
	# Affiche le curseur système partout sauf dans MainGameScene (sans le piéger)
	_update_mouse_visibility()
	_update_mouse_visibility.call_deferred()

	root_base_scale = scale

	if shadow_sprite:
		shadow_sprite_base_scale = shadow_sprite.scale

	if hammer_sprite:
		if idle_texture == null:
			idle_texture = hammer_sprite.texture
		else:
			hammer_sprite.texture = idle_texture

	_setup_shadow_shape()
	_apply_impact_size()





func _update_mouse_visibility() -> void:
	if not is_inside_tree():
		return
	var current_scene := get_tree().current_scene
	print(current_scene.name)
	if current_scene != null and current_scene.name == "MainGameScene":
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)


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

			if progress >= 1.0:
				if anim_player:
					anim_player.speed_scale = 1.0
				if hammer_sprite and idle_texture:
					hammer_sprite.texture = idle_texture
				current_state = State.FOLLOW


# Applique la taille de l'ombre en accord avec shadow_visual_scale, shadow_target_size et l'effet pop d'achat
func _apply_visual_scales(_current_shadow_factor: float) -> void:
	if shadow_sprite:
		shadow_sprite.scale = shadow_sprite_base_scale * shadow_visual_scale * shadow_target_size * shadow_pop_multiplier


# Calcule le facteur d'agrandissement très réduit et plafonné du marteau
func _get_hammer_scale_factor() -> float:
	var raw_factor := 1.0 + (shadow_target_size - 1.0) * hammer_growth_ratio
	return clampf(raw_factor, 0.25, hammer_max_scale_multiplier)


# Effet visuel de rebond sur l'ombre lors d'un achat d'agrandissement
func _play_shadow_upgrade_pop() -> void:
	if _shadow_pop_tween != null and _shadow_pop_tween.is_valid():
		_shadow_pop_tween.kill()
	shadow_pop_multiplier = 1.25
	_shadow_pop_tween = create_tween()
	_shadow_pop_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_shadow_pop_tween.tween_property(self, "shadow_pop_multiplier", 1.0, 0.25)


# Prépare ou récupère la forme circulaire de shadow_area
func _setup_shadow_shape() -> void:
	shadow_shape_node = null
	for child in shadow_area.get_children():
		if child is CollisionShape2D:
			shadow_shape_node = child
			break

	if shadow_shape_node == null:
		shadow_shape_node = CollisionShape2D.new()
		shadow_area.add_child(shadow_shape_node)

	if shadow_shape_node.shape is CircleShape2D:
		shadow_circle = shadow_shape_node.shape.duplicate() as CircleShape2D
	else:
		shadow_circle = CircleShape2D.new()

	shadow_shape_node.shape = shadow_circle
	query_circle = CircleShape2D.new()


# Modifie dynamiquement la taille de la zone d'impact
func update_impact_size(new_size: float) -> void:
	shadow_target_size = new_size


# Applique le rayon physique, la taille de l'ombre et la croissance réduite du marteau
func _apply_impact_size() -> void:
	var hammer_factor := _get_hammer_scale_factor()

	# Le marteau grandit beaucoup moins vite que l'ombre, sans perturber les animations de $Pivot
	scale = root_base_scale * hammer_factor
	if shadow_area:
		shadow_area.scale = Vector2.ONE / hammer_factor

	if shadow_circle == null:
		_setup_shadow_shape()
	shadow_circle.radius = base_radius * shadow_visual_scale * shadow_target_size * hitbox_generosity

	if current_state == State.FOLLOW:
		_apply_visual_scales(shadow_target_size * shadow_size_percent)
	else:
		_apply_visual_scales(shadow_target_size)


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
func _start_strike(target_pos: Vector2, is_gameplay_hit: bool = true) -> void:
	strike_target = target_pos
	pivot.global_position = target_pos + strike_offset
	shadow_area.global_position = target_pos

	state_elapsed = 0.0
	current_state = State.STRIKING

	# Initialise l'ombre à sa taille réduite
	_apply_visual_scales(shadow_target_size * shadow_size_percent)

	# Change le sprite de Idle Texture en Strike Texture
	if hammer_sprite and strike_texture:
		hammer_sprite.texture = strike_texture

	# Détecte les taupes uniquement en partie (évite de pénaliser le combo dans le menu)
	if is_gameplay_hit:
		_notify_targets_at(target_pos)

	if anim_player and anim_player.has_animation("hit"):
		anim_player.speed_scale = 1.0
		anim_player.stop()
		anim_player.play("hit")

	# Évite une erreur si %Fenetre_fx n'existe pas dans la scène du menu
	var fenetre_fx := get_node_or_null("%Fenetre_fx")
	if fenetre_fx != null:
		fenetre_fx._playfx(4, virtual_mouse_screen_pos)
		fenetre_fx._smallshake()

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


# Détecte toutes les taupes présentes dans shadow_area ($Area2D) en coordonnées monde réelles
func _notify_targets_at(center_pos: Vector2) -> void:
	if shadow_circle == null or query_circle == null:
		_setup_shadow_shape()

	var query_center: Vector2 = shadow_shape_node.global_position if shadow_shape_node != null else center_pos
	var world_scale: Vector2 = shadow_shape_node.global_scale if shadow_shape_node != null else shadow_area.global_scale
	var radius_scale: float = maxf(absf(world_scale.x), absf(world_scale.y))
	query_circle.radius = shadow_circle.radius * radius_scale

	var space_state := shadow_area.get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = query_circle
	query.transform = Transform2D(0.0, query_center)
	query.collision_mask = shadow_area.collision_mask
	query.collide_with_bodies = true
	query.collide_with_areas = true
	query.exclude = [shadow_area.get_rid()]

	var results := space_state.intersect_shape(query, 128)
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
	hammer_damage += amount

func IncreaseHammerSize(size: float) -> void:
	#self.scale = Vector2(self.scale.x + size, self.scale.y + size)
	var previous_size: float = shadow_target_size
	
	var delta_size: float = size * shop_size_upgrade_multiplier
	print("delta size: %f", delta_size)
	print("size: %f", size)
	print("shop_size_upgrade_multiplier: %f", shop_size_upgrade_multiplier)
	
	if size > 0.0:
		delta_size = maxf(delta_size, shop_size_min_step)
	# Le setter de shadow_target_size appelle automatiquement _apply_impact_size()
	shadow_target_size = maxf(shadow_target_size + delta_size, 0.1)
	_play_shadow_upgrade_pop()
	print("Ombre : %.2f -> %.2f | Marteau : x%.2f" % [previous_size, shadow_target_size, _get_hammer_scale_factor()])

func IncreaseReturnDuration(duration: float) -> void:
	return_duration += duration

# Déclenche l'animation de frappe depuis un bouton du menu
func strike_menu_button() -> void:
	if current_state != State.FOLLOW:
		return
	_start_strike(_get_virtual_mouse_world_pos(), false)
