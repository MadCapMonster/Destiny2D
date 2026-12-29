extends Node2D
const GuardianFrames = preload("res://game/guardian/guardian_sprite_frames.gd")
const CombatInput = preload("res://game/guardian/combat_input.gd")
@onready var guardian: DestinyGuardianController = $Guardian
@onready var status: Label = $HUD/Status
var selection_canvas: CanvasLayer
var selected_class: StringName = &""
var combat_arena_option: CheckBox
var shooting_range_option: CheckBox
func _ready() -> void:
    CombatInput.setup()
    guardian.super_used.connect(func(): print("Super activated: ability hook"))
    guardian.get_node("Vitals").died.connect(func(): print("Guardian defeated"))
    setup_selection_menu()
func _process(_delta: float) -> void:
    var vitals: DestinyGuardianVitals = guardian.get_node("Vitals")
    var class_label := String(selected_class).capitalize() if selected_class != &"" else "No class"
    status.text = "%s | HP %.0f | Shield %.0f | Super %.0f\nA/D move | Space jump | Mouse aim | LMB fire\nG grenade | Q super" % [class_label, vitals.health, vitals.shield, guardian.super_energy]

func setup_selection_menu() -> void:
    guardian.process_mode = Node.PROCESS_MODE_DISABLED
    selection_canvas = CanvasLayer.new()
    selection_canvas.layer = 20
    add_child(selection_canvas)

    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_STOP
    selection_canvas.add_child(root)

    var background := ColorRect.new()
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.color = Color(0.015, 0.025, 0.055, 0.96)
    root.add_child(background)

    var title := Label.new()
    title.text = "SELECT GUARDIAN"
    title.position = Vector2(18, 14)
    title.size = Vector2(284, 24)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 14)
    root.add_child(title)

    var cards := HBoxContainer.new()
    cards.position = Vector2(12, 42)
    cards.size = Vector2(296, 108)
    cards.add_theme_constant_override("separation", 8)
    cards.alignment = BoxContainer.ALIGNMENT_CENTER
    root.add_child(cards)

    _add_guardian_card(cards, &"titan", "TITAN", "Armored\nand resilient", load("res://assets/source_sheets/guardian/titan.png"))
    _add_guardian_card(cards, &"hunter", "HUNTER", "Fast\nand precise", load("res://assets/source_sheets/guardian/hunter.png"))
    _add_guardian_card(cards, &"warlock", "WARLOCK", "Mobile\nand ability-focused", load("res://assets/source_sheets/guardian/warlock.png"))

    combat_arena_option = CheckBox.new()
    combat_arena_option.name = "CombatArenaOption"
    combat_arena_option.text = "Play combat arena instead"
    combat_arena_option.position = Vector2(4, 151)
    combat_arena_option.add_theme_font_size_override("font_size", 7)
    root.add_child(combat_arena_option)

    shooting_range_option = CheckBox.new()
    shooting_range_option.name = "ShootingRangeOption"
    shooting_range_option.text = "Shooting range"
    shooting_range_option.position = Vector2(170, 151)
    shooting_range_option.add_theme_font_size_override("font_size", 7)
    root.add_child(shooting_range_option)
    combat_arena_option.toggled.connect(func(checked: bool):
        if checked: shooting_range_option.button_pressed = false)
    shooting_range_option.toggled.connect(func(checked: bool):
        if checked: combat_arena_option.button_pressed = false)

func _add_guardian_card(parent: Node, guardian_class: StringName, display_name: String, description: String, sheet: Texture2D) -> void:
    var card := Button.new()
    card.custom_minimum_size = Vector2(92, 108)
    card.text = display_name + "\n" + description
    card.clip_text = true
    card.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
    card.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
    card.add_theme_font_size_override("font_size", 9)
    card.add_theme_constant_override("icon_max_width", 78)

    card.icon = GuardianFrames.create(guardian_class, sheet).get_frame_texture(&"idle", 0)

    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.08, 0.11, 0.17, 1.0)
    normal.border_width_left = 1
    normal.border_width_top = 1
    normal.border_width_right = 1
    normal.border_width_bottom = 1
    normal.border_color = Color(0.30, 0.42, 0.55, 1.0)
    card.add_theme_stylebox_override("normal", normal)

    var hover := StyleBoxFlat.new()
    hover.bg_color = Color(0.12, 0.18, 0.27, 1.0)
    hover.border_width_left = 1
    hover.border_width_top = 1
    hover.border_width_right = 1
    hover.border_width_bottom = 1
    hover.border_color = Color(0.65, 0.82, 1.0, 1.0)
    card.add_theme_stylebox_override("hover", hover)
    card.add_theme_stylebox_override("pressed", hover)

    card.pressed.connect(func(): _select_guardian(guardian_class, sheet))
    parent.add_child(card)

func _select_guardian(guardian_class: StringName, sheet: Texture2D) -> void:
    selected_class = guardian_class
    if shooting_range_option.button_pressed:
        Globals.selected_guardian = guardian_class
        var error := get_tree().change_scene_to_file("res://game/test_arena/shooting_range.tscn")
        if error != OK:
            push_error("Could not open the shooting range: %s" % error_string(error))
        return
    if combat_arena_option.button_pressed:
        guardian.configure_class(guardian_class, sheet)
        guardian.process_mode = Node.PROCESS_MODE_INHERIT
        selection_canvas.queue_free()
        return
    Globals.selected_guardian = guardian_class
    var error := get_tree().change_scene_to_file("res://core/main/Main.tscn")
    if error != OK:
        push_error("Could not open the test level: %s" % error_string(error))
