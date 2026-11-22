extends Resource
class_name EnemyData

@export var display_name : String
@export var sprite : Texture2D
@export var tint := Color.WHITE

@export_group("Stats")
@export var max_health : float = 100.0
@export var move_speed : float = 0.0
@export var contact_damage : float = 10.0
@export var contact_cooldown : float = 1.0
@export var knockback_resistance : float = 0.0

@export var behavior : EnemyBehavior

func on_death() -> void:
	pass
