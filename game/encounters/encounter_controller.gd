extends Node
class_name DestinyEncounterController
signal encounter_complete
@export var required_objectives: int = 3
@export var door: DestinyEncounterDoor
var completed: Dictionary = {}
var finished: bool = false
func complete_objective(id: StringName) -> void:
    if finished or completed.has(id): return
    completed[id] = true
    if completed.size() >= required_objectives:
        finished = true
        if door != null: door.activate()
        encounter_complete.emit()
func reset() -> void:
    completed.clear()
    finished = false
    if door != null: door.reset()
