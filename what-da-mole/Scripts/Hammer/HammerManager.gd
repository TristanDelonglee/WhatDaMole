extends Node

# Récupère les noeuds de la scène
@onready var pivot: Node2D = $Pivot
@onready var hit_area: Area2D = $Pivot/Area2D
@onready var shadow_area: Area2D = $Area2D
@onready var collision_shape: CollisionShape2D = $Pivot/Area2D/CollisionShape2D
@onready var anim_player: AnimationPlayer = $Pivot/AnimationPlayer
@onready var sfx: AudioStreamPlayer2D = $Pivot/AudioStreamPlayer2D

# Décalage du marteau par rapport au curseur au repos
@export var idle_offset: Vector2 = Vector2(80.0, -60.0)
# Souplesse du suivi au repos
@export var follow_smoothness: float = 14.0
# Temps pour atteindre la cible, quelle que soit la distance
@export var strike_duration: float = 0.12
# Délai minimal entre deux clics
@export var return_duration: float = 1.0
# Dégâts envoyés à la cible
@export var hammer_damage: int = 1
# Taille de la zone d'impact
@export var shadow_target_size: float = 1.0
# Son associé à l'animation du marteau on click
@export_category("Sounds")
@export var _tapSound: SoundData

enum State { FOLLOW, STRIKING, RETURNING }
var current_state: State = State.FOLLOW

# Position du marteau au moment du clic
var strike_start_pos: Vector2 = Vector2.ZERO
# Mémorise la position du clic
var strike_target: Vector2 = Vector2.ZERO
# Mémorise la position du marteau au début de la phase de retour
var return_start_pos: Vector2 = Vector2.ZERO
# Temps écoulé dans l'état en cours
var state_elapsed: float = 0.0
# Temps restant avant qu'un nouveau clic soit autorisé
var cooldown_timer: float = 0.0
# Booleen interdisant les coups trop tôt
var has_dealt_hit: bool = false

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	shadow_area.scale.x = shadow_target_size
	shadow_area.scale.y = shadow_target_size

func _process(delta: float) -> void:
	# Met à jour le délai minimal entre deux frappes
	if cooldown_timer > 0.0:
		cooldown_timer = maxf(cooldown_timer - delta, 0.0)

	# Récupère la position actuelle de la souris dans l'espace
	var mouse_pos: Vector2 = pivot.get_global_mouse_position()
	shadow_area.global_position = mouse_pos
	# Calcule la position cible en ajoutant le décalage `idle_offset` à la souris.
	var rest_pos: Vector2 = mouse_pos + idle_offset

	# Sélectionne le comportement à appliquer selon l'état du marteau.
	match current_state:
		# Cas 1 : le marteau suit la souris avec son décalage.
		State.FOLLOW:
			var t := 1.0 - exp(-follow_smoothness * delta)
			# Déplace progressivement `pivot` vers `rest_pos`.
			pivot.global_position = pivot.global_position.lerp(rest_pos, t)

		# Cas 2 : le marteau fonce vers `strike_target` en un temps `strike_duration`.
		State.STRIKING:
			state_elapsed += delta
			var duration := maxf(strike_duration, 0.001)
			# Calcule l'avancement
			var progress := clampf(state_elapsed / duration, 0.0, 1.0)

			# Avance de strike_start_pos à strike_target en un temps `duration`
			pivot.global_position = strike_start_pos.lerp(strike_target, progress)

			# Vérifie si la frappe a atteint la fin de sa durée 
			if progress >= 1.0:
				# Déclenche la détection et l'envoi d'infos à l'impact.
				if not has_dealt_hit:
					has_dealt_hit = true
					_notify_targets()
				# Passe à la phase de retour.
				_start_return()

		# Cas 3 : le marteau revient vers sa position de suivi `rest_pos`.
		State.RETURNING:
			state_elapsed += delta
			var duration := maxf(return_duration, 0.001)
			# Calcule l'avancement du retour
			var progress := clampf(state_elapsed / duration, 0.0, 1.0)
			# Revient vers la position de suivi actuelle en un temps `duration`
			pivot.global_position = return_start_pos.lerp(rest_pos, progress)

			# Une fois le retour terminé, repasse en suivi normal
			if progress >= 1.0:
				current_state = State.FOLLOW

# Intercepte les clics
func _unhandled_input(event: InputEvent) -> void:
	# Vérifie qu'il s'agit d'un bouton de souris, que c'est le clic gauche et qu'il vient d'être pressé.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		# N'accepte le clic que si le délai `return_duration` est écoulé et qu'on ne frappe pas déjà
		if cooldown_timer <= 0.0 and current_state != State.STRIKING:
			# Lance la frappe vers la position actuelle de la souris.
			_start_strike(pivot.get_global_mouse_position())

# Initialise et démarre une frappe vers `target_pos`.
func _start_strike(target_pos: Vector2) -> void:
	# Enregistre le point de départ du marteau.
	strike_start_pos = pivot.global_position
	# Enregistre la position cible du clic.
	strike_target = target_pos
	# Réinitialise le chronomètre d'état à zéro.
	state_elapsed = 0.0
	# Active le délai minimal avant le prochain clic autorisé 
	cooldown_timer = maxf(return_duration, 0.0)
	# Réinitialise la nouvelle frappe.
	has_dealt_hit = false
	# Bascule l'état sur STRIKING.
	current_state = State.STRIKING

	# Lance l'animation Hit
	if anim_player and anim_player.has_animation("hit"):
		anim_player.stop()
		anim_player.play("hit")
		
	SoundPlayerManager.PlaySound(_tapSound)


# Initialise et démarre la phase de retour vers la position de suivi.
func _start_return() -> void:
	# Enregistre la position actuelle du marteau comme point de départ du retour.
	return_start_pos = pivot.global_position
	state_elapsed = 0.0
	# Bascule l'état sur RETURNING.
	current_state = State.RETURNING

# Détecte les cibles et leur transmet les informations du coup.
func _notify_targets() -> void:
	# Construit un dictionnaire contenant les infos de la frappe.
	var hit_data := {
		"damage": hammer_damage
	}

	# Indique si au moins une cible a été touchée.
	var touched_any := false

	# Parcourt toutes les `Area2D` qui chevauchent `hit_area`.
	for area in shadow_area.get_overlapping_areas():
		# Vérifie que la cible possède bien une méthode `on_hammer_hit` avant de l'appeler.
		if area.has_method("Die"):
			touched_any = true
			area.Die()

	# Parcourt également tous les corps qui chevauchent `hit_area`.
	for body in shadow_area.get_overlapping_bodies():
		# Vérifie la présence de `on_hammer_hit` puis transmet `hit_data`.
		if body.get_parent().has_method("Die"):
			touched_any = true
			body.Die()

	# Affiche un résumé de l'impact dans la console de sortie.
	print("Impact à ", pivot.global_position, " | Cible touchée : ", touched_any)
