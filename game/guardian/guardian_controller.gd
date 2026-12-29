extends CharacterBody2D
class_name DestinyGuardianController
const GuardianFrames = preload("res://game/guardian/guardian_sprite_frames.gd")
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
@export var visual_sprite: AnimatedSprite2D
var jumps_used: int = 0
var shot_timer: float = 0.0
var grenade_timer: float = 0.0
var facing: int = 1
var shoot_animation_timer: float = 0.0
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
    shoot_animation_timer = maxf(0.0, shoot_animation_timer - delta)
    _update_animation(horizontal)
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
    shoot_animation_timer = 0.25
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

func configure_class(guardian_class: StringName, sheet: Texture2D) -> void:
    match guardian_class:
        &"hunter":
            run_speed = 280.0
            jump_velocity = -455.0
            gravity = 1050.0
        &"titan":
            run_speed = 210.0
            jump_velocity = -410.0
            gravity = 1180.0
        &"warlock":
            run_speed = 230.0
            jump_velocity = -470.0
            gravity = 980.0

    var vitals := get_node_or_null("Vitals")
    if vitals != null:
        if guardian_class == &"titan":
            vitals.max_health = 120.0
            vitals.max_shield = 140.0
        else:
            vitals.max_health = 100.0
            vitals.max_shield = 100.0
        vitals.reset()

    if visual_sprite != null:
        visual_sprite.sprite_frames = GuardianFrames.create(guardian_class, sheet)
        visual_sprite.scale = Vector2(0.4, 0.4)
        visual_sprite.play("idle")

func _update_animation(horizontal: float) -> void:
    if visual_sprite == null or visual_sprite.sprite_frames == null:
        return
    if horizontal != 0.0:
        facing = 1 if horizontal > 0.0 else -1
    visual_sprite.flip_h = facing < 0

    var animation := "idle"
    if shoot_animation_timer > 0.0:
        animation = "shoot"
    elif not is_on_floor():
        animation = "double_jump" if jumps_used > 1 else "jump"
    elif horizontal != 0.0:
        animation = "run"

    if visual_sprite.animation != animation:
        visual_sprite.play(animation)
