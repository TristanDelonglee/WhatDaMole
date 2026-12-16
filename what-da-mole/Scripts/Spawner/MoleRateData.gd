class_name MoleRateData
extends Resource
@warning_ignore_start("UNUSED_PRIVATE_CLASS_VARIABLE")

@export_category("Parameters")
@export var _molePrefab = preload("res://Prefabs/mole.tscn")
@export var _moleData: MoleData
@export_range(0.01, 1, 0.01) var _spawnRate: float = 1

@warning_ignore_restore("UNUSED_PRIVATE_CLASS_VARIABLE")
