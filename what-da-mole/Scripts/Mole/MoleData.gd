@tool
class_name MoleData
extends Resource

@warning_ignore_start("UNUSED_PRIVATE_CLASS_VARIABLE")

@export_category("Informations")
@export var _id: StringName = &""
@export var _displayName: String = ""

@export_category("Visual")
@export var _icon: Texture2D
@export var _modulate: Color = Color.WHITE
@export var _scaleMultiplier: float = 1.0

@export_category("Stat Modifiers")
@export var _healthMultiplier: float = 1.0
@export var _bonusHealth: int = 0
@export var _lifeCooldownMultiplier: float = 1.0
@export var _ticketMultiplier: float = 1.0
@export var _bonusTickets: int = 0

@export_category("Sounds (Overrides)")
@export var _appearSound: SoundData
@export var _hitSound: SoundData
@export var _dieSound: SoundData
@export var _escapeSound: SoundData

@export_category("Effects")
@export var _spawnEffects: Array[MoleEffectData] = []
@export var _hitEffects: Array[MoleEffectData] = []
@export var _deathEffects: Array[MoleEffectData] = []
@export var _escapeEffects: Array[MoleEffectData] = []

@warning_ignore_restore("UNUSED_PRIVATE_CLASS_VARIABLE")
