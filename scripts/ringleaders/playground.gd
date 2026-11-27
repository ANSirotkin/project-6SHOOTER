extends Node2D

@export_group("Scenes")
@export var hunter_scene : PackedScene
@export var enemy_scene : PackedScene

@export_group("Resources")
@export var hunter_data : HunterData
@export var gun_data : GunData
@export var enemy_data : EnemyData
@export var loadout : Array[BulletData] = []

@export_group("Enemies")
@export var enemy_count := 3
@export var ring_radius := 50.0
@export var respawn_on_death := true
@export var respawn_delay := 5.0

@onready var _enemy_spawn : Node2D = $EnemySpawn
@onready var _label : Label = $UI/Label

var hunter : Hunter
var _generation : int = 0
var _damage_log : Array = []
var _total_damage : float = 0.0

func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.keycode:
		KEY_R: _reset_all()
		KEY_BRACKETLEFT:  Engine.time_scale = maxf(Engine.time_scale * 0.5, 0.125)
		KEY_BRACKETRIGHT: Engine.time_scale = minf(Engine.time_scale * 2.0, 4.0)
		KEY_BACKSLASH:    Engine.time_scale = 1.0
		
func _ready() -> void:
	Events.enemy_damaged.connect(_log_damage)
	_reset_all()

func _reset_all() -> void:
	_generation += 1
	_total_damage = 0
	_damage_log.clear()
	
	for e in _enemy_spawn.get_children():
		e.queue_free()
	if is_instance_valid(hunter):
		hunter.queue_free()
	
	_spawn_hunter()
	_spawn_enemies()

func _spawn_hunter() -> void:
	hunter = hunter_scene.instantiate()
	hunter.hunter_data = hunter_data
	hunter.get_node("GunController").gun_data = gun_data
	hunter.get_node("GunController").hunter_data = hunter_data
	hunter.global_position = Vector2.ZERO
	add_child(hunter)
	hunter.get_node("GunController").load_cylinder(loadout)

func _spawn_enemies() -> void:
	for e in enemy_count:
		var angle := TAU * e / maxf(enemy_count, 1)
		_spawn_enemy(Vector2.from_angle(angle) * ring_radius, _generation)

func _spawn_enemy(pos: Vector2, gen: int) -> void:
	var e : Enemy = enemy_scene.instantiate()
	e.position = pos
	e.setup(enemy_data, hunter)
	_enemy_spawn.add_child(e)
	if respawn_on_death:
		e.tree_exited.connect(_on_enemy_gone.bind(pos, gen))

func _on_enemy_gone(pos: Vector2, gen: int) -> void:
	if gen != _generation or not is_inside_tree():
		return
	await get_tree().create_timer(respawn_delay).timeout
	if gen == _generation:
		_spawn_enemy(pos, gen)
	
func _log_damage(enemy: Enemy, amount: float) -> void:
	_total_damage += amount
	_damage_log.append([Time.get_ticks_msec(), amount])

func _process(delta: float) -> void:
	var now := Time.get_ticks_msec()
	while _damage_log.size() > 0 and now - _damage_log[0][0] > 3000:
		_damage_log.pop_front()
	
	var recent := 0.0
	
	for e in _damage_log:
		recent += e[1]
	
	_label.text = "DPS (3s): %.1f\nTotal: %.0f" % [ recent / 3.0, _total_damage]
