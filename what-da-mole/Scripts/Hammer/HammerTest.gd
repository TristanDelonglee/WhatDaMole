extends Area2D

# Affiche le nombre de dégats reçus par la cible
func on_hammer_hit(hit_data: Dictionary) -> void:
	print("Cible touchée")
	print("Dégâts : ", hit_data.get("damage"))
