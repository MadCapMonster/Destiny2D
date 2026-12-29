extends CharacterBody2D
class_name DestinyGuardianController
signal fired
signal grenade_used
signal super_used
@export var run_speed: float = 240.0
@export var jump_velocity: float = -430.0
@export var gravity: float = 1100.0
@export var max_jumps: int = 2
@export var projectile_scene: PackedScene
@export var grenade_scene: PackedScene
@export var muzzle_offset: Vector2 = Vector2(20, -12)
@export var shots_per_second: float = 8.0
@export var grenade_cooldown: float = 8.0
@export var super_cost: float = 100.0
@export var super_energy: float = 0.0
var jumps_used: int = 0
var shot_timer: float = 0.0
var grenade_timer: float = 0.0
var facing: int = 1
func _ready() -> void:
    add_to_group(&"guardian")
func _physics_process(delta: float) -> void:
    if is_on_floor(): jumps_used = 0
    else: velocity.y += gravity * delta
    var horizontal := Input.get_axis(&"move_left", &"move_right")
    velocity.x = horizontal * run_speed
    if horizontal != 0.0: facing = 1 if horizontal > 0.0 else -1
    if Input.is_action_just_pressed(&"jump") and jumps_used < max_jumps:
        velocity.y = jump_velocity
        jumps_used += 1
    move_and_slide()
    shot_timer = maxf(0.0, shot_timer - delta)
    grenade_timer = maxf(0.0, grenade_timer - delta)
    if Input.is_action_pressed(&"fire") and shot_timer <= 0.0: shoot()
    if Input.is_action_just_pressed(&"grenade") and grenade_timer <= 0.0: throw_grenade()
    if Input.is_action_just_pressed(&"super") and super_energy >= super_cost:
        super_energy -= super_cost
        super_used.emit()
func aim_direction() -> Vector2:
    var direction := get_global_mouse_position() - (global_position + Vector2(muzzle_offset.x * facing, muzzle_offset.y))
    if direction.length_squared() < 1.0: return Vector2(facing, 0)
    return direction.normalized()
func shoot() -> void:
    if projectile_scene == null: return
    shot_timer = 1.0 / maxf(shots_per_second, 0.01)
    var bullet := projectile_scene.instantiate()
    get_tree().current_scene.add_child(bullet)
    if bullet is Node2D:
        bullet.global_position = global_position + Vector2(muzzle_offset.x * facing, muzzle_offset.y)
    if bullet.has_method(&"launch"): bullet.launch(aim_direction(), self)
    fired.emit()
func throw_grenade() -> void:
    if grenade_scene == null: return
    grenade_timer = grenade_cooldown
    var grenade := grenade_scene.instantiate()
    get_tree().current_scene.add_child(grenade)
    if grenade is Node2D: grenade.global_position = global_position
    if grenade.has_method(&"launch"): grenade.launch(aim_direction(), self)
    grenade_used.emit()
func add_super_energy(amount: float) -> void:
    super_energy = clampf(super_energy + amount, 0.0, super_cost)
