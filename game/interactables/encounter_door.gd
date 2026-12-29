extends StaticBody2D
class_name DestinyEncounterDoor
signal opened
signal closed
@export var start_open: bool = false
@onready var blocker: CollisionShape2D = $CollisionShape2D
var is_open: bool = false
func _ready() -> void:
    set_open(start_open)
func set_open(value: bool) -> void:
    if is_open == value and is_node_ready(): return
    is_open = value
    blocker.set_deferred("disabled", is_open)
    visible = not is_open
    if is_open: opened.emit()
    else: closed.emit()
func activate() -> void:
    set_open(true)
func reset() -> void:
    set_open(start_open)
