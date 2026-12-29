extends Area2D
class_name DestinyPressurePlate
signal activated
signal deactivated
@export var one_shot: bool = false
@export var actor_group: StringName = &"guardian"
var occupants: Dictionary = {}
var is_active: bool = false
func _ready() -> void:
    body_entered.connect(_on_enter)
    body_exited.connect(_on_exit)
func _on_enter(body: Node2D) -> void:
    if not body.is_in_group(actor_group): return
    occupants[body.get_instance_id()] = true
    if not is_active:
        is_active = true
        activated.emit()
func _on_exit(body: Node2D) -> void:
    occupants.erase(body.get_instance_id())
    if is_active and occupants.is_empty() and not one_shot:
        is_active = false
        deactivated.emit()
func reset() -> void:
    occupants.clear()
    is_active = false
    deactivated.emit()
