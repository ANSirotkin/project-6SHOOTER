extends Resource
class_name GunData

@export var display_name : String

@export var sprite : Texture2D
@export var muzzle_position : Vector2 = Vector2(3, -1)

@export var chambers : int = 6

@export var fire_interval : float = 0.5
@export var reload_time : float = 1.5

@export var damage_mult : float = 1.0

@export var base_spread : float = 0.01
