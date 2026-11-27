extends CharacterBody2D
class_name Enemy

const FLASH_MATERIAL : ShaderMaterial = preload("res://resources/materials/hit_flash.tres")
const FLASH_TIME : float = 0.1

const DEATH_FLASH_MATERIAL : ShaderMaterial = preload("res://resources/materials/death_flash.tres")
const DEATH_FLASH_TIME :float = 0.15

var enemy_data : EnemyData
var target : Node2D
var health : float
var max_health : float
var statuses : Dictionary = {}

var _flash_timer : float = 0.0

@onready var sprite : Sprite2D = $Sprite2D

func setup(data: EnemyData, hunter: Node2D, health_mult := 1.0) -> void:
	target = hunter
	enemy_data = data
	max_health = enemy_data.max_health * health_mult
	health = max_health

func _ready() -> void:
	sprite.texture = enemy_data.sprite
	sprite.modulate = enemy_data.tint
	add_to_group("enemies")

func _physics_process(delta: float) -> void:
	enemy_data.behavior.tick(self, delta)
	var dir := enemy_data.behavior.get_move_dir(self, delta)
	velocity = dir.normalized() * enemy_data.move_speed
	tick_status(delta)
	_tick_flash(delta)
	move_and_slide()
	sprite.flip_h = velocity.x < 0.0

func tick_status(delta: float) -> void:
	pass

func take_damage(amount : float) -> void:
	health -= amount
	Events.enemy_damaged.emit(self, amount)
	if health <= 0.0:
		_die()
	_flash()

func _die() -> void:
	enemy_data.on_death()
	Events.enemy_died.emit(self)
	
	_flash_timer = 0.0
	sprite.material = DEATH_FLASH_MATERIAL
	await get_tree().create_timer(DEATH_FLASH_TIME).timeout
	if not is_inside_tree():
		return
	
	queue_free()

func _flash() -> void:
	_flash_timer = FLASH_TIME
	sprite.material = FLASH_MATERIAL

func _tick_flash(delta: float) -> void:
	if _flash_timer <= 0.0:
		return
	_flash_timer -= delta
	if _flash_timer <= 0.0:
		sprite.material = null
