extends StaticBody2D
class_name DestinyEnergyBarrier
signal disabled
@onready var blocker: CollisionShape2D = $CollisionShape2D
var active: bool = true
func deactivate() -> void:
    if not active: return
    active = false
    blocker.set_deferred("disabled", true)
    visible = false
    disabled.emit()
func reset() -> void:
    active = true
    blocker.set_deferred("disabled", false)
    visible = true
