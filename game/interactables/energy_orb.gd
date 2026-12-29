extends Area2D
class_name DestinyEnergyOrb
signal picked_up(carrier: Node2D)
signal deposited
@export var actor_group: StringName = &"guardian"
@export var follow_offset: Vector2 = Vector2(0, -28)
var carrier: Node2D
var consumed: bool = false
func _ready() -> void:
    body_entered.connect(_on_body_entered)
func _on_body_entered(body: Node2D) -> void:
    if consumed or carrier != null or not body.is_in_group(actor_group): return
    if body.has_meta(&"carrying_orb") and body.get_meta(&"carrying_orb"): return
    carrier = body
    body.set_meta(&"carrying_orb", true)
    picked_up.emit(body)
func _process(_delta: float) -> void:
    if is_instance_valid(carrier): global_position = carrier.global_position + follow_offset
func deposit() -> void:
    if consumed or carrier == null: return
    if is_instance_valid(carrier): carrier.set_meta(&"carrying_orb", false)
    carrier = null
    consumed = true
    deposited.emit()
    queue_free()
func drop() -> void:
    if is_instance_valid(carrier): carrier.set_meta(&"carrying_orb", false)
    carrier = null
