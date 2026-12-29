extends Node2D
class_name DestinyRelicPedestal
signal relic_spawned(relic: Node)
@export var relic_scene: PackedScene
@export var spawn_once: bool = true
var has_spawned: bool = false
func activate() -> void:
    if relic_scene == null or (spawn_once and has_spawned): return
    var relic := relic_scene.instantiate()
    get_parent().add_child(relic)
    if relic is Node2D: relic.global_position = global_position
    has_spawned = true
    relic_spawned.emit(relic)
func reset() -> void:
    has_spawned = false
