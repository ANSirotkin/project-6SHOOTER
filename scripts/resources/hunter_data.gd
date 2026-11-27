extends Resource
class_name HunterData

@export var display_name : String
@export var sprite : Texture2D

@export var move_speed : float = 50.0
@export var max_health : float = 100.0

@export var dash_count : int = 2
@export var dash_recharge_time : float = 1.0
@export var dash_distance : float = 20.0
@export var dash_duration : float = 0.2

@export var base_crit_chance : float = 0.05
@export var base_crit_mult : float = 2.0

@export var reload_speed : float = 1.0
@export var aim_speed : float = 1.0
@export var accuracy : float = 1.0

@export var hunter_passive : HunterPassive

@export var preferred_distance : float = 260.0
