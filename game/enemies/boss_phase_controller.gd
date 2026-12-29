extends Node
class_name DestinyBossPhaseController
signal phase_changed(phase: int)
signal defeated
@export var health_component: DestinyEnemyHealth
@export var phase_two_at: float = 0.65
@export var phase_three_at: float = 0.30
var phase: int = 1
func _ready() -> void:
    if health_component == null: push_warning("Assign a DestinyEnemyHealth node")
    else:
        health_component.damaged.connect(_update_phase)
        health_component.died.connect(func(): defeated.emit())
func _update_phase(_amount: float) -> void:
    if health_component == null: return
    var ratio := health_component.health / maxf(health_component.max_health, 1.0)
    var next_phase := 3 if ratio <= phase_three_at else (2 if ratio <= phase_two_at else 1)
    if next_phase > phase:
        phase = next_phase
        phase_changed.emit(phase)
func reset() -> void:
    phase = 1
    if health_component != null: health_component.reset()
