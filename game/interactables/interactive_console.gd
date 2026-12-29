extends Area2D
class_name DestinyConsole
signal activated
@export var action_name: StringName = &"interact"
@export var actor_group: StringName = &"guardian"
@export var one_shot: bool = true
var nearby: Dictionary = {}
var used: bool = false
func _ready() -> void:
    body_entered.connect(func(body: Node2D):
        if body.is_in_group(actor_group): nearby[body.get_instance_id()] = body)
    body_exited.connect(func(body: Node2D): nearby.erase(body.get_instance_id()))
func _process(_delta: float) -> void:
    if used and one_shot: return
    if not nearby.is_empty() and Input.is_action_just_pressed(action_name):
        used = true
        activated.emit()
func reset() -> void:
    used = false
