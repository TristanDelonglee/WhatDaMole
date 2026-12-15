class_name MoleRateData
extends Resource

@export_category("Parameters")
@export var _molePrefab = preload("res://Prefabs/mole.tscn")
@export_range(0.01, 1, 0.01) var _spawnRate: float = 1