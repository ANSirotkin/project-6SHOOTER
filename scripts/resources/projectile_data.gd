extends Resource
class_name ProjectileData

@export var display_name : String

@export var sprite : Texture2D # Sprite used in UI
@export var combat_sprite : Texture2D # Sprite used in combat

@export var damage : float = 10.0
@export var speed : float = 600.0

func on_hit(ctx: ShotContext, target: Node2D) -> void:
	pass

func on_fire(ctx: ShotContext, target: Node2D) -> void:
	pass
