extends Node
class_name DestinyGuardianVitals
signal values_changed(health: float, shield: float)
signal died
@export var max_health: float = 100.0
@export var max_shield: float = 100.0
@export var shield_recharge_delay: float = 4.0
@export var shield_recharge_rate: float = 25.0
@export var invulnerable: bool = false
var health: float
var shield: float
var recharge_timer: float = 0.0
func _ready() -> void:
    reset()
func _process(delta: float) -> void:
    recharge_timer = maxf(0.0, recharge_timer - delta)
    if recharge_timer <= 0.0 and shield < max_shield and health > 0.0:
        shield = minf(max_shield, shield + shield_recharge_rate * delta)
        values_changed.emit(health, shield)
func take_damage(amount: float) -> void:
    if invulnerable or amount <= 0.0 or health <= 0.0: return
    recharge_timer = shield_recharge_delay
    var absorbed := minf(shield, amount)
    shield -= absorbed
    health = maxf(0.0, health - (amount - absorbed))
    values_changed.emit(health, shield)
    if health <= 0.0: died.emit()
func heal(amount: float) -> void:
    health = minf(max_health, health + maxf(amount, 0.0))
    values_changed.emit(health, shield)
func reset() -> void:
    health = max_health
    shield = max_shield
    recharge_timer = 0.0
    values_changed.emit(health, shield)
