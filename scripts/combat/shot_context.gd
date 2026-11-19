extends RefCounted
class_name ShotContext

var source : Node
var target : Node
var damage : float
var crit_chance : float = 0.0
var crit_mult : float = 1.5
var is_crit : bool = false

var carry : Dictionary = {}

func apply(incoming : Dictionary) -> void:
	crit_chance += incoming.get("crit_chance_bonus", 0.0)
	damage += incoming.get("damage_bonus", 0.0)
	damage += incoming.get("damage_mult", 1.0)

func roll_crit() -> void:
	is_crit = randf() < crit_chance
	
func final_damage() -> float:
	return damage * (crit_mult if is_crit else 1.0)
