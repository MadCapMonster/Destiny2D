extends DestinyEnemyActor

@export_enum(
	"cabal/centurion", "cabal/colossus", "cabal/legionary", "cabal/phalanx", "cabal/psion",
	"fallen/captain", "fallen/dreg", "fallen/servitor", "fallen/shank", "fallen/vandal",
	"hive/acolyte", "hive/knight", "hive/ogre", "hive/thrall", "hive/wizard",
	"taken/captain", "taken/knight", "taken/thrall", "taken/vandal", "taken/wizard",
	"vex/goblin", "vex/harpy", "vex/hobgoblin", "vex/hydra", "vex/minotaur"
) var enemy_type: String = "fallen/dreg"

func load_frames() -> SpriteFrames:
	var parts := enemy_type.split("/")
	if parts.size() != 2:
		push_error("Invalid enemy type: %s" % enemy_type)
		return null
	var filename := parts[1] + "_sprite_frames.tres" if parts[0] == "fallen" else "sprite_frames.tres"
	var path := "res://assets/processed/enemies/%s/%s" % [enemy_type, filename]
	return load(path) as SpriteFrames
