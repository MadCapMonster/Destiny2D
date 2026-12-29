extends Area2D
class_name DestinyGuardianProjectile
@export var speed: float = 850.0
@export var damage: float = 12.0
@export var lifetime: float = 2.0
var direction: Vector2 = Vector2.RIGHT
var owner_actor: Node2D
func _ready() -> void:
    body_entered.connect(_on_hit)
    area_entered.connect(_on_hit)
func launch(new_direction: Vector2, source: Node2D) -> void:
    direction = new_direction.normalized()
    owner_actor = source
func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta
    lifetime -= delta
    if lifetime <= 0.0: queue_free()
func _on_hit(target: Node2D) -> void:
    if target == owner_actor or target.is_in_group(&"guardian"): return
    if target.has_method(&"take_damage"): target.take_damage(damage)
    elif target.has_node("Health") and target.get_node("Health").has_method(&"take_damage"):
        target.get_node("Health").take_damage(damage)
    queue_free()
