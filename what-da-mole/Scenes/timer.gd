extends Control

@export var duration: float = 60.0
@export var radius: float = 50.0
@export var thickness: float = 8.0
@export var bg_color: Color = Color(0, 0, 0, 0.3)
@export var fill_color: Color = Color(0.2, 0.9, 0.2)
@export var warning_color: Color = Color.RED
@export var warning_threshold: float = 5.0

var _time_left: float = 0.0

func _ready() -> void:
	_time_left = duration

func _process(delta: float) -> void:
	if _time_left > 0.0:
		_time_left = maxf(_time_left - delta, 0.0)
		if _time_left <= warning_threshold:
			fill_color = warning_color
	queue_redraw()

func _draw() -> void:
	var center := size / 2.0
	var progress: float = _time_left / duration

	# Fond
	draw_arc(center, radius, 0, TAU, 64, bg_color, thickness, true)

	# Progression (départ en haut, sens horaire)
	var start := deg_to_rad(270.0)
	var end := start + TAU * progress
	draw_arc(center, radius, start, end, 64, fill_color, thickness, true)

	# Texte au centre
	var font := ThemeDB.fallback_font
	var text := str(ceili(_time_left))
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, 32)
	draw_string(font, center - text_size / 2.0, text, HORIZONTAL_ALIGNMENT_CENTER, -1, 32, Color.WHITE)   
