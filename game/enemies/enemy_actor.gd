extends StaticBody2D
class_name DestinyEnemyActor

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health: DestinyEnemyHealth = $Health

var defeated := false

func _ready() -> void:
	add_to_group(&"enemies")
	sprite.sprite_frames = load_frames()
	if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(&"idle"):
		push_error("Enemy %s has no valid idle animation" % name)
		return
	sprite.animation_finished.connect(_on_animation_finished)
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	sprite.play(&"idle")

func load_frames() -> SpriteFrames:
	return null

func take_damage(amount: float) -> void:
	health.take_damage(amount)

func _on_damaged(_amount: float) -> void:
	if health.health > 0.0 and sprite.sprite_frames.has_animation(&"hit"):
		sprite.play(&"hit")

func _on_died() -> void:
	defeated = true
	remove_from_group(&"enemies")
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	if sprite.sprite_frames.has_animation(&"death") and not sprite.sprite_frames.get_animation_loop(&"death"):
		sprite.play(&"death")
	else:
		queue_free()

func _on_animation_finished() -> void:
	if defeated:
		queue_free()
	else:
		sprite.play(&"idle")
