extends Area2D
class_name DestinyCaptureZone
signal progress_changed(value: float)
signal completed
@export var required_seconds: float = 5.0
@export var decay_per_second: float = 0.0
@export var actor_group: StringName = &"guardian"
var occupants: Dictionary = {}
var progress: float = 0.0
var finished: bool = false
func _ready() -> void:
    body_entered.connect(func(body: Node2D):
        if body.is_in_group(actor_group): occupants[body.get_instance_id()] = true)
    body_exited.connect(func(body: Node2D): occupants.erase(body.get_instance_id()))
func _physics_process(delta: float) -> void:
    if finished: return
    var previous := progress
    if not occupants.is_empty():
        progress = minf(required_seconds, progress + delta)
    else:
        progress = maxf(0.0, progress - decay_per_second * delta)
    if progress != previous: progress_changed.emit(progress / maxf(required_seconds, 0.001))
    if progress >= required_seconds:
        finished = true
        completed.emit()
func reset() -> void:
    occupants.clear()
    progress = 0.0
    finished = false
    progress_changed.emit(0.0)
