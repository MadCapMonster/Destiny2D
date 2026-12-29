extends Area2D
class_name DestinyDamageNode
signal destroyed
signal health_changed(value: float)
@export var max_health: float = 100.0
var health: float
func _ready() -> void:
    health = max_health
func take_damage(amount: float) -> void:
    if health <= 0.0 or amount <= 0.0: return
    health = maxf(0.0, health - amount)
    health_changed.emit(health / maxf(max_health, 1.0))
    if health <= 0.0:
        destroyed.emit()
        queue_free()
