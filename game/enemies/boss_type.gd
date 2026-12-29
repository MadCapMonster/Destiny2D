extends DestinyEnemyActor

@export_enum("cabal", "fallen", "hive", "taken", "vex") var faction: String = "fallen"

func load_frames() -> SpriteFrames:
	return load("res://assets/processed/bosses/%s/boss_animations.tres" % faction) as SpriteFrames
