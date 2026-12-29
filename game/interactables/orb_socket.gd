extends Area2D
class_name DestinyOrbSocket
signal filled
@export var actor_group: StringName = &"guardian"
var is_filled: bool = false
func _ready() -> void:
    area_entered.connect(_on_area_entered)
    area_exited.connect(_on_area_exited)
func _on_area_entered(area: Area2D) -> void:
    if is_filled or not area is DestinyEnergyOrb: return
    var orb := area as DestinyEnergyOrb
    var callback := _on_orb_picked_up.bind(orb)
    if not orb.picked_up.is_connected(callback): orb.picked_up.connect(callback)
    _try_deposit(orb)
func _on_area_exited(area: Area2D) -> void:
    if not area is DestinyEnergyOrb: return
    var orb := area as DestinyEnergyOrb
    var callback := _on_orb_picked_up.bind(orb)
    if orb.picked_up.is_connected(callback): orb.picked_up.disconnect(callback)
func _on_orb_picked_up(_carrier: Node2D, orb: DestinyEnergyOrb) -> void:
    _try_deposit(orb)
func _try_deposit(orb: DestinyEnergyOrb) -> void:
    if is_filled: return
    if orb.carrier == null or not orb.carrier.is_in_group(actor_group): return
    is_filled = true
    orb.deposit()
    filled.emit()
func reset() -> void:
    is_filled = false
