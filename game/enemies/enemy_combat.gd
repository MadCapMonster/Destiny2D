extends Node
class_name DestinyEnemyCombat

signal attacked(kind: StringName)

const PROJECTILE := preload("res://game/enemies/enemy_projectile.tscn")

@export var target: Node2D
@export var melee_only := false
@export var attack_interval := 2.0
@export var move_speed := 65.0
@export var melee_range := 75.0

@onready var actor: DestinyEnemyActor = get_parent() as DestinyEnemyActor
var cooldown := 0.8
var attack_time := 0.0
var attack_animation: StringName

func _ready() -> void:
	if actor == null:
		push_error("Enemy combat must be a child of a DestinyEnemyActor")
		set_physics_process(false)
	elif target == null:
		push_warning("Enemy combat has no target assigned")

func _physics_process(delta: float) -> void:
	if actor == null or actor.defeated or not is_instance_valid(target):
		return
	var distance := target.global_position.x - actor.global_position.x
	actor.sprite.flip_h = distance < 0.0
	cooldown -= delta
	if attack_time > 0.0:
		attack_time -= delta
		if attack_time <= 0.0 and actor.sprite.animation == attack_animation:
			actor.sprite.play(&"idle")
		return
	if actor.sprite.animation == &"hit":
		return
	if melee_only and absf(distance) > melee_range:
		actor.global_position.x = move_toward(actor.global_position.x, target.global_position.x, move_speed * delta)
		_play_first([&"run", &"walk", &"move", &"idle"])
	elif cooldown <= 0.0:
		if absf(distance) <= melee_range:
			_melee()
		elif not melee_only:
			_shoot()

func _melee() -> void:
	_play_first([&"melee", &"attack", &"primary_attack", &"shoot"])
	var vitals := target.get_node_or_null("Vitals") as DestinyGuardianVitals
	if vitals != null and actor.global_position.distance_to(target.global_position) <= melee_range:
		vitals.take_damage(20.0)
	_finish_attack(&"melee")

func _shoot() -> void:
	_play_first([&"shoot", &"ranged", &"blast", &"attack", &"primary_attack"])
	var projectile := PROJECTILE.instantiate()
	projectile.direction = actor.global_position.direction_to(target.global_position)
	actor.get_parent().add_child(projectile)
	projectile.global_position = actor.global_position + projectile.direction * 30.0
	_finish_attack(&"ranged")

func _finish_attack(kind: StringName) -> void:
	attack_animation = actor.sprite.animation
	attack_time = 0.6
	cooldown = attack_interval
	attacked.emit(kind)

func _play_first(names: Array) -> void:
	for animation in names:
		if actor.sprite.sprite_frames.has_animation(animation):
			if actor.sprite.animation != animation or not actor.sprite.is_playing():
				actor.sprite.play(animation)
			return
