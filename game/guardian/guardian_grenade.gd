extends Area2D
class_name DestinyGuardianGrenade
@export var speed: float = 350.0
@export var fuse: float = 1.2
@export var damage: float = 65.0
@export var blast_radius: float = 75.0
var direction: Vector2 = Vector2.RIGHT
var owner_actor: Node2D
func launch(new_direction: Vector2, source: Node2D) -> void:
    direction = new_direction.normalized()
    owner_actor = source
func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta
    fuse -= delta
    if fuse <= 0.0: explode()
func explode() -> void:
    for target in get_tree().get_nodes_in_group(&"enemies"):
        if not target is Node2D: continue
        if global_position.distance_to(target.global_position) > blast_radius: continue
        if target.has_method(&"take_damage"): target.take_damage(damage)
        elif target.has_node("Health") and target.get_node("Health").has_method(&"take_damage"):
            target.get_node("Health").take_damage(damage)
    queue_free()
