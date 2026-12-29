extends Node2D

const RANGE := preload("res://game/test_arena/shooting_range.tscn")
const CATALOG = preload("res://game/enemies/enemy_catalog.gd")
const PROJECTILE := preload("res://game/test_arena/test_projectile.tscn")

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var choices: Array[String] = []
	choices.assign(CATALOG.TYPES)
	for faction in CATALOG.BOSSES:
		choices.append("boss/" + faction)
	for choice in choices:
		var path := "res://game/test_arena/enemy_levels/%s.tscn" % choice.replace("/", "_")
		var packed := load(path) as PackedScene
		if packed == null:
			_fail("Missing enemy test level: " + choice)
			return
		var level := packed.instantiate()
		add_child(level)
		if level.selection != choice or level.remaining != (1 if choice.begins_with("boss/") else 3):
			_fail("Wrong test level configuration: " + choice)
			return
		for enemy in level.targets.get_children():
			if not enemy is DestinyEnemyActor or enemy.sprite.sprite_frames == null or enemy.get_node_or_null("Combat") == null:
				_fail("Enemy has no artwork or combat: " + choice)
				return
			if (choice.begins_with("boss/") and enemy.faction != choice.get_slice("/", 1)) or (not choice.begins_with("boss/") and enemy.enemy_type != choice):
				_fail("Incorrect enemy spawned: " + choice)
				return
		var specimen := level.targets.get_child(0) as DestinyEnemyActor
		var behavior := specimen.get_node("Combat") as DestinyEnemyCombat
		if behavior.melee_only:
			specimen.global_position = level.guardian.global_position + Vector2(30, 0)
		var observed: Array[StringName] = []
		behavior.attacked.connect(func(kind: StringName): observed.append(kind))
		behavior.cooldown = 0
		behavior._physics_process(0.01)
		if not observed.has(&"melee" if behavior.melee_only else &"ranged"):
			_fail("Enemy did not attack: " + choice)
			return
		remove_child(level)
		level.free()
	var range_scene := RANGE.instantiate()
	add_child(range_scene)
	if range_scene.selector.item_count != choices.size() + 1 or range_scene.remaining != 3:
		_fail("Range selector or initial wave is incorrect")
		return
	var vitals: DestinyGuardianVitals = range_scene.guardian.get_node("Vitals")
	var health_before := vitals.health
	var shield_before := vitals.shield
	vitals.take_damage(50)
	if vitals.health != health_before or vitals.shield != shield_before:
		_fail("Range Guardian is not invulnerable")
		return
	vitals.invulnerable = false
	vitals.take_damage(10)
	if vitals.shield != shield_before - 10:
		_fail("Ordinary Guardian damage is not preserved")
		return
	vitals.invulnerable = true
	vitals.reset()
	var first := range_scene.targets.get_child(0) as DestinyEnemyActor
	var combat := first.get_node("Combat") as DestinyEnemyCombat
	var attacks: Array[StringName] = []
	combat.attacked.connect(func(kind: StringName): attacks.append(kind))
	combat.cooldown = 0
	combat._physics_process(0.01)
	if not attacks.has(&"ranged"):
		_fail("Ranged enemy did not fire")
		return
	var hostile_projectile: Area2D
	for child in range_scene.targets.get_children():
		if child is Area2D:
			hostile_projectile = child
			break
	if hostile_projectile == null:
		_fail("Ranged attack did not spawn a projectile")
		return
	hostile_projectile.global_position = range_scene.guardian.global_position + Vector2(30, 0)
	hostile_projectile.direction = Vector2.LEFT
	for i in 30:
		await get_tree().physics_frame
		if not is_instance_valid(hostile_projectile):
			break
	if is_instance_valid(hostile_projectile) or vitals.health != health_before or vitals.shield != shield_before:
		_fail("Enemy projectile did not hit the invulnerable Guardian")
		return
	range_scene.guardian.shoot()
	if get_node_or_null("Projectile") == null:
		_fail("Guardian did not shoot")
		return
	var bullet := PROJECTILE.instantiate()
	bullet.launch(Vector2.RIGHT, range_scene.guardian)
	bullet.position = first.position - Vector2(100, 0)
	add_child(bullet)
	for i in 30:
		await get_tree().physics_frame
		if first.health.health < first.health.max_health:
			break
	if first.health.health >= first.health.max_health:
		_fail("Guardian projectile did not damage an enemy")
		return
	for child in range_scene.targets.get_children():
		if child is DestinyEnemyActor:
			child.take_damage(10000)
	if range_scene.remaining != 0 or range_scene.wave_timer.is_stopped():
		_fail("Defeating the wave did not schedule the next")
		return
	await range_scene.wave_timer.timeout
	await get_tree().process_frame
	if range_scene.wave != 2 or range_scene.rotation_index != 1 or range_scene.remaining != 3:
		_fail("Automatic wave rotation failed")
		return
	range_scene.restart_wave()
	if range_scene.wave != 2 or range_scene.rotation_index != 1 or range_scene.remaining != 3:
		_fail("Restart changed the wave or enemy")
		return
	var thrall_index := choices.find("hive/thrall")
	range_scene.selector.select(thrall_index + 1)
	range_scene.selector.item_selected.emit(thrall_index + 1)
	await get_tree().process_frame
	var thrall := range_scene.targets.get_child(0) as DestinyEnemyActor
	var melee := thrall.get_node("Combat") as DestinyEnemyCombat
	thrall.global_position = range_scene.guardian.global_position + Vector2(30, 0)
	var melee_attacks: Array[StringName] = []
	melee.attacked.connect(func(kind: StringName): melee_attacks.append(kind))
	melee.cooldown = 0
	melee._physics_process(0.01)
	if not melee_attacks.has(&"melee") or vitals.health != health_before or vitals.shield != shield_before:
		_fail("Melee attack or range invulnerability failed")
		return
	range_scene.next_wave()
	if range_scene.selection != "hive/thrall" or range_scene.remaining != 3:
		_fail("Selected waves did not retain the chosen enemy")
		return
	range_scene.selector.select(0)
	range_scene.selector.item_selected.emit(0)
	var rotation_start: int = range_scene.rotation_index
	for i in choices.size():
		await get_tree().process_frame
		var expected := (rotation_start + i) % choices.size()
		if range_scene.rotation_index != expected or range_scene.status.text.find(choices[expected].to_upper()) < 0:
			_fail("Rotation skipped enemy: " + choices[expected])
			return
		range_scene.next_wave()
	if range_scene.rotation_index != rotation_start:
		_fail("Rotation did not wrap to the start")
		return
	print("PASS: 30 test levels, combat, invulnerability, selection and wave rotation")
	get_tree().quit(0)

func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
