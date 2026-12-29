extends Node2D

const ART := preload("res://game/interactables/interactable_art.tscn")
const ORB := preload("res://game/interactables/energy_orb.tscn")
const SOCKET := preload("res://game/interactables/orb_socket.tscn")
const PLATE := preload("res://game/interactables/pressure_plate.tscn")
const ZONE := preload("res://game/interactables/capture_zone.tscn")
const CONSOLE := preload("res://game/interactables/interactive_console.tscn")
const DOOR := preload("res://game/interactables/encounter_door.tscn")
const BARRIER := preload("res://game/interactables/energy_barrier.tscn")
const DAMAGE_NODE := preload("res://game/interactables/damage_node.tscn")
const PEDESTAL := preload("res://game/interactables/relic_pedestal.tscn")
const PROJECTILE := preload("res://game/test_arena/test_projectile.tscn")
const PLAYER := preload("res://game/entities/player/Player.tscn")
const COUNTS := {"cabal": 17, "fallen": 15, "hive": 19, "taken": 26, "vex": 37}

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var art := ART.instantiate()
	add_child(art)
	for faction in COUNTS:
		art.object_number = 1
		art.faction = faction
		for number in range(1, COUNTS[faction] + 1):
			art.object_number = number
			if art.texture == null or not art.texture.resource_path.ends_with("object_%03d.png" % number):
				_fail("Artwork failed to load: %s %d" % [faction, number])
				return
	art.queue_free()
	var player := PLAYER.instantiate()
	if not player.is_in_group(&"guardian") or not InputMap.has_action(&"interact"):
		_fail("Main player group or interaction input is missing")
		return
	player.free()
	for scene in [ORB, SOCKET, PLATE, ZONE, CONSOLE, DOOR, BARRIER, DAMAGE_NODE, PEDESTAL]:
		var instance: Node = scene.instantiate()
		add_child(instance)
		if instance.get_node("Art").texture == null:
			_fail("Missing scene artwork: " + instance.name)
			return
		instance.queue_free()
	await get_tree().process_frame
	var actor := CharacterBody2D.new()
	actor.add_to_group(&"guardian")
	actor.collision_layer = 1
	actor.collision_mask = 0
	var actor_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5
	actor_shape.shape = circle
	actor.add_child(actor_shape)
	actor.position = Vector2(-200, 0)
	add_child(actor)
	var plate := PLATE.instantiate()
	add_child(plate)
	await get_tree().physics_frame
	actor.position = Vector2.ZERO
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not plate.is_active:
		_fail("Pressure plate did not detect the guardian")
		return
	actor.position = Vector2(-200, 0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	if plate.is_active:
		_fail("Pressure plate did not deactivate")
		return
	plate.queue_free()
	var zone := ZONE.instantiate()
	zone.position = actor.position
	zone.required_seconds = 0.05
	add_child(zone)
	var console := CONSOLE.instantiate()
	console.position = actor.position
	add_child(console)
	for i in 12:
		await get_tree().physics_frame
		if zone.finished and not console.nearby.is_empty():
			break
	if not zone.finished or console.nearby.is_empty():
		_fail("Capture zone or console did not detect the guardian")
		return
	Input.action_press(&"interact")
	await get_tree().process_frame
	await get_tree().process_frame
	Input.action_release(&"interact")
	if not console.used:
		_fail("Console interaction failed")
		return
	zone.queue_free()
	console.queue_free()
	var pedestal := PEDESTAL.instantiate()
	pedestal.position = Vector2(1000, 0)
	pedestal.relic_scene = ORB
	add_child(pedestal)
	pedestal.activate()
	if not pedestal.has_spawned or get_node_or_null("EnergyOrb") == null:
		_fail("Relic pedestal did not spawn its assigned scene")
		return
	get_node("EnergyOrb").queue_free()
	pedestal.queue_free()
	var orb := ORB.instantiate()
	var socket := SOCKET.instantiate()
	orb.position = Vector2(-200, 0)
	socket.position = Vector2(200, -28)
	add_child(orb)
	add_child(socket)
	await get_tree().physics_frame
	await get_tree().physics_frame
	if orb.carrier != actor:
		_fail("Orb pickup failed")
		return
	actor.position = Vector2(200, 0)
	for i in 10:
		await get_tree().physics_frame
		if socket.is_filled:
			break
	if not socket.is_filled or actor.get_meta(&"carrying_orb", true):
		_fail("Orb deposit failed: filled=%s carrying=%s" % [socket.is_filled, actor.get_meta(&"carrying_orb", true)])
		return
	socket.queue_free()
	actor.position = Vector2(-200, 0)
	var waiting_orb := ORB.instantiate()
	var waiting_socket := SOCKET.instantiate()
	waiting_orb.position = Vector2.ZERO
	add_child(waiting_orb)
	add_child(waiting_socket)
	for i in 4:
		await get_tree().physics_frame
	actor.position = Vector2.ZERO
	for i in 10:
		await get_tree().physics_frame
		if waiting_socket.is_filled:
			break
	if not waiting_socket.is_filled or actor.get_meta(&"carrying_orb", true):
		_fail("An orb already inside a socket was not deposited when picked up")
		return
	waiting_socket.queue_free()
	actor.queue_free()
	var door := DOOR.instantiate()
	var barrier := BARRIER.instantiate()
	add_child(door)
	add_child(barrier)
	door.activate()
	barrier.deactivate()
	await get_tree().process_frame
	if not door.is_open or not door.blocker.disabled or barrier.active or not barrier.blocker.disabled:
		_fail("Door or barrier did not open")
		return
	door.reset()
	barrier.reset()
	await get_tree().process_frame
	if door.is_open or door.blocker.disabled or not barrier.active or barrier.blocker.disabled:
		_fail("Door or barrier reset failed")
		return
	door.queue_free()
	barrier.queue_free()
	var target := DAMAGE_NODE.instantiate()
	target.position = Vector2(200, 0)
	add_child(target)
	var projectile := PROJECTILE.instantiate()
	projectile.position = Vector2.ZERO
	projectile.launch(Vector2.RIGHT, null)
	add_child(projectile)
	await get_tree().create_timer(0.35).timeout
	if target.health != 88.0:
		_fail("Projectile did not damage the damage node")
		return
	print("PASS: interactable artwork, scenes and gameplay")
	get_tree().quit(0)

func _fail(message: String) -> void:
	push_error(message)
	get_tree().quit(1)
