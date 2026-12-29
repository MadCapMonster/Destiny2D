extends Area2D

@export var speed := 240.0
@export var damage := 15.0
@export var lifetime := 4.0
var direction := Vector2.LEFT

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(&"guardian"):
		var vitals := body.get_node_or_null("Vitals") as DestinyGuardianVitals
		if vitals != null:
			vitals.take_damage(damage)
	queue_free()
