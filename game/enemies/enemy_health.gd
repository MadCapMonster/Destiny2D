extends Node
class_name DestinyEnemyHealth
signal damaged(amount: float)
signal died
@export var max_health: float = 100.0
@export var max_shield: float = 0.0
var health: float
var shield: float
func _ready() -> void:
    reset()
func take_damage(amount: float) -> void:
    if health <= 0.0 or amount <= 0.0: return
    var absorbed := minf(shield, amount)
    shield -= absorbed
    health = maxf(0.0, health - (amount - absorbed))
    damaged.emit(amount)
    if health <= 0.0: died.emit()
func reset() -> void:
    health = max_health
    shield = max_shield
