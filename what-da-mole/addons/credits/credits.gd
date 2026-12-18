extends Control

@export var scroll_speed: float = 50.0
@export var main_menu_scene: String = "res://Scenes/MainMenu_test.tscn" # Pfad zu deiner Hauptszene

@onready var credits_container = $CreditsContainer

# Hier kannst du ganz einfach neue Zeilen hinzufügen!
var credits_data = [
	{"role": "", "name": "THANK YOU FOR PLAYING"},
	{"role": "", "name": ""},
	{"role": "Developers", "name": "Tristan Delonglée and Valentin Debonnefoy"},
	{"role": "", "name": ""},
	{"role": "Ergonomist", "name": "Ilyese Cedraschi"},
	{"role": "", "name": ""},
	{"role": "Game Designers", "name": "Romain Messer and Tarek Abdel Razek"},
	{"role": "", "name": ""},
	{"role": "Manager", "name": "Hugo Lovett"},
	{"role": "", "name": ""},
	{"role": "Sound Designer", "name": "Marie Seemann"},
	{"role": "", "name": ""},
	{"role": "Visual Designers", "name": "Celia Jaouen, Nina Mohammedhi and Thomas Pi Tavernier"},
	{"role": "", "name": ""},
	{"role": "", "name": ""},
	{"role": "", "name": "Made for"},
	{"role": "", "name": "Nano Projet Incremental - Cnam Enjmin 2026"},
	{"role": "", "name": ""},
	{"role": "", "name": "- End -"}
]

func _ready() -> void:
	# Erstelle die Labels automatisch aus den Daten
	for entry in credits_data:
		if entry["role"] != "":
			var role_label = Label.new()
			role_label.text = entry["role"]
			role_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			role_label.add_theme_color_override("font_color", Color.GRAY)
			credits_container.add_child(role_label)
		
		var name_label = Label.new()
		name_label.text = entry["name"]
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_font_size_override("font_size", 32)
		credits_container.add_child(name_label)
		
		# Kleiner Abstandshalter
		var spacer = Control.new()
		spacer.custom_minimum_size.y = 20
		credits_container.add_child(spacer)
	
	# Startposition unterhalb des Bildschirms
	credits_container.position.y = get_viewport_rect().size.y

func _process(delta: float) -> void:
	# Bewege den Container nach oben
	credits_container.position.y -= scroll_speed * delta
	
	# Wenn die Credits fertig sind (oder ESC gedrückt wird), zurück zum Spiel
	if credits_container.position.y + credits_container.size.y < 0 or Input.is_action_just_pressed("ui_cancel"):
		return_to_main_menu()

func return_to_main_menu() -> void:
	get_tree().change_scene_to_file(main_menu_scene)
