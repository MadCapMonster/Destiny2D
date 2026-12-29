extends StaticBody2D
@export var max_health: float = 120.0
var health: float
func _ready() -> void:
    add_to_group(&"enemies")
    health = max_health
func take_damage(amount: float) -> void:
    health -= amount
    modulate = Color(1, maxf(0.25, health / max_health), maxf(0.25, health / max_health))
    if health <= 0.0:
        print("Test enemy defeated")
        queue_free()
