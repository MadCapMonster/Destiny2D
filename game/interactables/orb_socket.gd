extends Area2D
class_name DestinyOrbSocket
signal filled
@export var actor_group: StringName = &"guardian"
var is_filled: bool = false
func _ready() -> void:
    area_entered.connect(_on_area_entered)
func _on_area_entered(area: Area2D) -> void:
    if is_filled or not area is DestinyEnergyOrb: return
    var orb := area as DestinyEnergyOrb
    if orb.carrier == null or not orb.carrier.is_in_group(actor_group): return
    is_filled = true
    orb.deposit()
    filled.emit()
func reset() -> void:
    is_filled = false
