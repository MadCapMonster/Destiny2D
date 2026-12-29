extends Node2D

const Catalog = preload("res://game/enemies/enemy_catalog.gd")
const CombatInput = preload("res://game/guardian/combat_input.gd")
const ENEMY_COMBAT := preload("res://game/enemies/enemy_combat.tscn")
const ENEMY := preload("res://game/enemies/enemy.tscn")
const BOSS := preload("res://game/enemies/boss.tscn")

@export var initial_selection: String = ""
@onready var guardian: DestinyGuardianController = $Guardian
@onready var targets: Node2D = $Targets
@onready var selector: OptionButton = $HUD/Controls/EnemySelector
@onready var status: Label = $HUD/Controls/Status
@onready var wave_timer: Timer = $WaveTimer

var choices: Array[String] = []
var selection := ""
var rotation_index := 0
var wave := 0
var remaining := 0

func _ready() -> void:
	CombatInput.setup()
	var guardian_class := Globals.selected_guardian
	if guardian_class == &"":
		guardian_class = &"hunter"
	var sheet := load("res://assets/source_sheets/guardian/%s.png" % guardian_class) as Texture2D
	if sheet == null:
		push_error("Missing Guardian artwork for shooting range: %s" % guardian_class)
		return
	guardian.configure_class(guardian_class, sheet)
	guardian.get_node("Vitals").invulnerable = true
	choices.assign(Catalog.TYPES)
	for faction in Catalog.BOSSES:
		choices.append("boss/" + faction)
	selector.add_item("AUTO ROTATE: ALL")
	for choice in choices:
		selector.add_item(choice.replace("/", " / ").to_upper())
	selector.item_selected.connect(_on_selection_changed)
	$HUD/Controls/NextWave.pressed.connect(next_wave)
	$HUD/Controls/Restart.pressed.connect(restart_wave)
	wave_timer.timeout.connect(next_wave)
	if initial_selection != "":
		var index := choices.find(initial_selection)
		if index < 0:
			push_error("Unknown shooting range selection: " + initial_selection)
			return
		selector.select(index + 1)
		selection = initial_selection
		rotation_index = index
	_start_wave()

func _on_selection_changed(index: int) -> void:
	selection = "" if index == 0 else choices[index - 1]
	if index > 0:
		rotation_index = index - 1
	wave = 0
	_start_wave()

func next_wave() -> void:
	if selection == "" and wave > 0:
		rotation_index = (rotation_index + 1) % choices.size()
	_start_wave()

func restart_wave() -> void:
	_start_wave(false)

func _start_wave(advance_number: bool = true) -> void:
	wave_timer.stop()
	for child in targets.get_children():
		child.queue_free()
	if advance_number:
		wave += 1
	var current := choices[rotation_index] if selection == "" else selection
	var boss := current.begins_with("boss/")
	remaining = 1 if boss else 3
	for i in remaining:
		var enemy: DestinyEnemyActor = BOSS.instantiate() if boss else ENEMY.instantiate()
		if boss:
			enemy.faction = current.get_slice("/", 1)
			enemy.get_node("Health").max_health = 300.0
			enemy.scale = Vector2(0.65, 0.65)
		else:
			enemy.enemy_type = current
		enemy.position = Vector2(410 + i * 120, 472)
		targets.add_child(enemy)
		var combat := ENEMY_COMBAT.instantiate()
		combat.target = guardian
		combat.melee_only = current.ends_with("/thrall")
		enemy.add_child(combat)
		enemy.health.died.connect(_on_enemy_died)
	_update_status(current)

func _on_enemy_died() -> void:
	remaining -= 1
	_update_status(choices[rotation_index] if selection == "" else selection)
	if remaining == 0:
		wave_timer.start()

func _update_status(current: String) -> void:
	status.text = "WAVE %d  |  %s  |  LEFT %d\nINVULNERABLE  |  A/D MOVE  SPACE JUMP  MOUSE FIRE  G GRENADE" % [wave, current.to_upper(), remaining]
