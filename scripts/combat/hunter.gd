extends CharacterBody2D
class_name Hunter

@export var hunter_data : HunterData

@onready var gun_controller : GunController = $GunController
@onready var sprite : Sprite2D = $Sprite2D

enum MoveState {AUTO, DASHING}
var move_state := MoveState.AUTO
var invulnerable := false

var _dash_dir := Vector2.ZERO
var _dash_time_left : float = 0.0
var _dash_recharge_left : float = 0.0

var _dash_charges : int
var _max_dash_charges : int

func _ready() -> void:
	_max_dash_charges = hunter_data.dash_count
	_dash_charges = _max_dash_charges
	sprite.texture = hunter_data.sprite

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dash"):
		_try_dash(_read_dash_dir())
	
func _read_dash_dir() -> Vector2:
	return global_position.direction_to(get_global_mouse_position())

func _try_dash(dir: Vector2) -> void:
	if move_state == MoveState.DASHING or _dash_charges <= 0:
		return
	
	_dash_charges -= 1
	move_state = MoveState.DASHING
	_dash_dir = dir.normalized()
	_dash_time_left = hunter_data.dash_duration
	invulnerable = _dash_time_left > 0.0
	
	if hunter_data.hunter_passive:
		hunter_data.hunter_passive.on_dash(_dash_dir, self)
	
	Events.dashed.emit(_dash_dir, self)
	
func _physics_process(delta: float) -> void:
	_dash_recharge_left = maxf(_dash_recharge_left - delta, 0.0)
	
	if _dash_charges < _max_dash_charges and _dash_recharge_left <= 0.0:
		_dash_charges += 1
		if _dash_charges < _max_dash_charges:
			_dash_recharge_left = hunter_data.dash_recharge_time
	
	match move_state:
		MoveState.AUTO:
			velocity = _movement_brain() * hunter_data.move_speed
		MoveState.DASHING:
			velocity = _dash_dir * (hunter_data.dash_distance / hunter_data.dash_duration)
			_dash_time_left -= delta
			if _dash_time_left <= 0.0:
				invulnerable = false
				move_state = MoveState.AUTO
	
	sprite.flip_h = gun_controller.aim_dir.x < 0.0
	move_and_slide()

func _movement_brain() -> Vector2:
	var steer := Vector2.ZERO
	
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var to_enemy : Vector2 = enemy.global_position - global_position
		var dist := to_enemy.length()
		if dist < hunter_data.preferred_distance and dist > 0.0:
			var strength := 1.0 - dist / hunter_data.preferred_distance
			steer -= to_enemy.normalized() * strength
	
	steer += global_position.direction_to(Vector2.ZERO) * 0.15
	return steer.limit_length(1.0)
