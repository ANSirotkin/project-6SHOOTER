extends Area2D
class_name Bullet

@onready var sprite := $Sprite2D

var bullet_data : BulletData
var ctx : ShotContext
var velocity : Vector2
var proj_texture : Texture2D

func setup(d: BulletData, c: ShotContext, dir: Vector2) -> void:
	bullet_data = d
	ctx = c
	velocity = dir * d.projectile_data.speed
	rotation = dir.angle()
	proj_texture = d.projectile_data.combat_sprite
	
func _ready() -> void:
	sprite.texture = proj_texture
	body_entered.connect(_on_hit)
	get_tree().create_timer(2.0).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	position += velocity * delta
	
func _on_hit(enemy: Node) -> void:
	if not enemy.is_in_group("enemies"):
		return
		
	bullet_data.casing_data.on_hit(ctx, enemy)
	bullet_data.projectile_data.on_hit(ctx, enemy)
	enemy.take_damage(ctx.final_damage())
	Events.bullet_hit.emit(ctx, enemy)
	queue_free()
