extends Node

signal shot_fired(chamber_index: int, ctx: ShotContext)
signal bullet_hit(ctx: ShotContext, target: Node2D)
signal begin_reload()
signal finish_reload()
signal dashed(dir: Vector2, hunter: Node)
