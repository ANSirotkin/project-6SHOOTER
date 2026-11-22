extends Resource
class_name HunterPassive

func on_fire(ctx: ShotContext) -> void:
	pass

func on_hit(ctx: ShotContext, enemy: Node) -> void:
	pass

func on_reload(hunter: Node) -> void:
	pass

func on_dash(dir: Vector2, hunter: Node) -> void:
	pass
