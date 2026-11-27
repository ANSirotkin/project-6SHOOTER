extends Node2D
class_name GunController

@onready var gun_pivot = $GunPivot
@onready var gun_sprite = $GunPivot/Sprite2D
@onready var muzzle = $GunPivot/Sprite2D/Muzzle

@export var hunter_data : HunterData
@export var gun_data : GunData
@export var bullet_scene : PackedScene

@export var aim_turn_speed : float = 20.0

var aim_dir : Vector2 = Vector2.RIGHT
var _target : Node2D

func _fire_interval() -> float:
	return gun_data.fire_interval / hunter_data.aim_speed

func _reload_time() -> float:
	return gun_data.reload_time / hunter_data.reload_speed

func _spread() -> float:
	return gun_data.base_spread / hunter_data.accuracy

var cylinder : Array[BulletData] = []
var chamber_index : int = 0

enum State {IDLE, FIRING, RELOADING}
var state := State.IDLE

var _timer : float = 0.0

var carry : Dictionary = {}

func load_cylinder(bullets: Array[BulletData]) -> void:
	cylinder = bullets.duplicate()
	chamber_index = 0
	carry.clear()
	state = State.IDLE

func _ready() -> void:
	gun_sprite.texture = gun_data.sprite
	
func _process(delta: float) -> void:
	_update_aim(delta)
	_timer -= delta
	if _timer > 0.0:
		return
	
	match state:
		
		State.IDLE:
			if _target != null:
				state = State.FIRING
				
		State.FIRING:
			var target = _target
			if target == null: 
				state = State.IDLE
			
			var to_target := global_position.direction_to(_target.global_position)
			if aim_dir.dot(to_target) < 0.98:
				return
				
			_fire(target)
			chamber_index += 1
			if chamber_index >= cylinder.size():
				state = State.RELOADING
				_timer = _reload_time()
				Events.begin_reload.emit()
			else:
				_timer = _fire_interval()
				
		State.RELOADING:
			chamber_index = 0
			state = State.FIRING
			Events.finish_reload.emit()

func _fire(target : Node2D) -> void:
	var bullet_data := cylinder[chamber_index]
	if bullet_data == null:
		return
	
	var ctx := ShotContext.new()
	ctx.source = self
	ctx.target = target
	ctx.damage = bullet_data.projectile_data.damage * gun_data.damage_mult
	ctx.crit_chance = hunter_data.base_crit_chance
	ctx.crit_mult = hunter_data.base_crit_mult
	
	ctx.apply(carry)
	if hunter_data.hunter_passive:
		hunter_data.hunter_passive.on_fire(ctx)
	bullet_data.casing_data.on_fire(ctx, target)
	bullet_data.projectile_data.on_fire(ctx, target)
	ctx.roll_crit()
	carry = ctx.carry
	
	var base_dir := aim_dir
	var dir := base_dir.rotated(deg_to_rad(randf_range(-_spread(), _spread())))
	var bullet := bullet_scene.instantiate()
	bullet.setup(bullet_data, ctx, dir)
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = muzzle.global_position
	Events.shot_fired.emit(chamber_index, ctx)
	
func _find_target() -> Node2D:
	var best: Node2D = null
	var best_dist : float = INF
	
	for e in get_tree().get_nodes_in_group("enemies"):
		var d := global_position.distance_to(e.global_position)
		if d < best_dist:
			best_dist = d
			best = e
			
	return best

func _update_aim(delta: float) -> void:
	_target = _find_target()
	
	if _target:
		var desired := global_position.direction_to(_target.global_position)
		aim_dir = aim_dir.slerp(desired, clampf(aim_turn_speed * delta, 0.0, 1.0))
	
	gun_pivot.rotation = aim_dir.angle()
	gun_sprite.flip_v = aim_dir.x < 0.0
	gun_sprite.offset.y = -1 if aim_dir.x < 0.0 else 1
