extends Node

const ENEMY_SCENE := preload("res://game/enemies/enemy.tscn")
const BOSS_SCENE := preload("res://game/enemies/boss.tscn")
const PROJECTILE_SCENE := preload("res://game/test_arena/test_projectile.tscn")
const GRENADE_SCENE := preload("res://game/test_arena/test_grenade.tscn")
const ENEMY_TYPES := [
	"cabal/centurion", "cabal/colossus", "cabal/legionary", "cabal/phalanx", "cabal/psion",
	"fallen/captain", "fallen/dreg", "fallen/servitor", "fallen/shank", "fallen/vandal",
	"hive/acolyte", "hive/knight", "hive/ogre", "hive/thrall", "hive/wizard",
	"taken/captain", "taken/knight", "taken/thrall", "taken/vandal", "taken/wizard",
	"vex/goblin", "vex/harpy", "vex/hobgoblin", "vex/hydra", "vex/minotaur",
]
const FACTIONS := ["cabal", "fallen", "hive", "taken", "vex"]

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	for type in ENEMY_TYPES:
		var enemy := ENEMY_SCENE.instantiate()
		enemy.enemy_type = type
		add_child(enemy)
		if not _check_actor(enemy, type):
			return
		enemy.take_damage(10.0)
		if enemy.health.health != 90.0:
			_fail("Enemy damage failed: " + type)
			return
		if enemy.sprite.sprite_frames.has_animation(&"hit") and enemy.sprite.animation != &"hit":
			_fail("Enemy hit animation failed: " + type)
			return
		enemy.take_damage(90.0)
		if not enemy.defeated or enemy.sprite.animation != &"death":
			_fail("Enemy death animation failed: " + type)
			return
		enemy.sprite.animation_finished.emit()
		if not enemy.is_queued_for_deletion():
			_fail("Enemy was not removed after death: " + type)
			return
	for faction in FACTIONS:
		var boss := BOSS_SCENE.instantiate()
		boss.faction = faction
		add_child(boss)
		if not _check_actor(boss, faction):
			return
		var phases: DestinyBossPhaseController = boss.get_node("BossPhaseController")
		boss.take_damage(400.0)
		if phases.phase != 2:
			_fail("Boss phase two failed: " + faction)
			return
		boss.take_damage(300.0)
		if phases.phase != 3:
			_fail("Boss phase three failed: " + faction)
			return
		boss.take_damage(300.0)
		if not boss.defeated or boss.is_in_group(&"enemies"):
			_fail("Boss defeat failed: " + faction)
			return
		if boss.sprite.animation != &"death":
			_fail("Boss death animation failed: " + faction)
			return
		boss.sprite.animation_finished.emit()
		if not boss.is_queued_for_deletion():
			_fail("Boss was not removed after death: " + faction)
			return
	await get_tree().process_frame
	var target := ENEMY_SCENE.instantiate()
	target.position = Vector2(200, 0)
	add_child(target)
	var projectile := PROJECTILE_SCENE.instantiate()
	projectile.position = Vector2.ZERO
	projectile.launch(Vector2.RIGHT, null)
	add_child(projectile)
	await get_tree().create_timer(0.35).timeout
	if target.health.health != 88.0:
		_fail("Projectile did not damage the enemy")
		return
	var grenade := GRENADE_SCENE.instantiate()
	grenade.position = target.position
	add_child(grenade)
	grenade.explode()
	if target.health.health != 23.0:
		_fail("Grenade did not damage the enemy")
		return
	print("PASS: 25 enemy types and 5 boss factions")
	get_tree().quit(0)

func _check_actor(actor: DestinyEnemyActor, label: String) -> bool:
	if not actor.is_in_group(&"enemies") or actor.sprite.sprite_frames == null:
		_fail("Missing enemy group or sprites: " + label)
		return false
	var frames := actor.sprite.sprite_frames
	if actor.sprite.animation != &"idle" or not actor.sprite.is_playing():
		_fail("Idle animation is not playing: " + label)
		return false
	for animation in frames.get_animation_names():
		if frames.get_frame_count(animation) == 0:
			_fail("Animation has no frames: " + label + "/" + animation)
			return false
		for i in frames.get_frame_count(animation):
			if frames.get_frame_texture(animation, i) == null:
				_fail("Animation has a missing texture: " + label + "/" + animation)
				return false
	return true

func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
