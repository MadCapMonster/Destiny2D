extends Node2D
# Self-contained input actions for the prototype, without changing project.godot.
@onready var guardian: DestinyGuardianController = $Guardian
@onready var status: Label = $HUD/Status
func _ready() -> void:
    _bind(&"move_left", KEY_A)
    _bind(&"move_right", KEY_D)
    _bind(&"jump", KEY_SPACE)
    _bind(&"fire", MOUSE_BUTTON_LEFT, true)
    _bind(&"grenade", KEY_G)
    _bind(&"super", KEY_Q)
    _bind(&"interact", KEY_E)
    guardian.super_used.connect(func(): print("Super activated: ability hook"))
    guardian.get_node("Vitals").died.connect(func(): print("Guardian defeated"))
func _process(_delta: float) -> void:
    var vitals: DestinyGuardianVitals = guardian.get_node("Vitals")
    status.text = "WASD move | Space double jump | Mouse aim | LMB fire | G grenade | Q Super\nHP %.0f | Shield %.0f | Super %.0f" % [vitals.health, vitals.shield, guardian.super_energy]
func _bind(action: StringName, code: int, mouse: bool = false) -> void:
    if not InputMap.has_action(action): InputMap.add_action(action)
    var event: InputEvent
    if mouse:
        var m := InputEventMouseButton.new()
        m.button_index = code
        event = m
    else:
        var k := InputEventKey.new()
        k.physical_keycode = code
        event = k
    if not InputMap.action_has_event(action, event): InputMap.action_add_event(action, event)
