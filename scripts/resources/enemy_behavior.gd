extends Resource
class_name EnemyBehavior

@export var preferred_distance : float = 10

func get_move_dir(enemy: Node, delta: float) -> Vector2:
	return Vector2.ZERO

func tick(enemy: Node, delta: float) -> void:
	pass
