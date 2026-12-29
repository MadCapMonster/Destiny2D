@tool
extends Sprite2D

const OBJECT_COUNTS := {
	"cabal": 17,
	"fallen": 15,
	"hive": 19,
	"taken": 26,
	"vex": 37,
}

@export_enum("cabal", "fallen", "hive", "taken", "vex") var faction: String = "cabal":
	set(value):
		faction = value
		if is_inside_tree():
			_update_art()

@export_range(1, 37, 1) var object_number: int = 1:
	set(value):
		object_number = value
		if is_inside_tree():
			_update_art()

func _ready() -> void:
	_update_art()

func _update_art() -> void:
	texture = null
	if not OBJECT_COUNTS.has(faction) or object_number < 1 or object_number > OBJECT_COUNTS[faction]:
		if not Engine.is_editor_hint():
			push_error("Invalid interactable artwork: %s object %d" % [faction, object_number])
		update_configuration_warnings()
		return
	var path := "res://assets/processed/interactables/%s/mechanics_atlas_concept/object_%03d.png" % [faction, object_number]
	texture = load(path) as Texture2D
	if texture == null:
		push_error("Unable to load interactable artwork: " + path)
	update_configuration_warnings()

func _get_configuration_warnings() -> PackedStringArray:
	if not OBJECT_COUNTS.has(faction) or object_number < 1 or object_number > OBJECT_COUNTS[faction]:
		return PackedStringArray(["Object number is not available for the selected faction."])
	return PackedStringArray()
