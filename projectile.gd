
extends Area3D

@export var speed: float = 35.0
@export var damage: float = 20.0
@export var lifetime: float = 8.0

var direction: Vector3 = Vector3.ZERO


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:

	global_position += direction * speed * delta

	lifetime -= delta

	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node3D) -> void:

	if body.has_method("take_damage"):
		body.take_damage(damage)

	elif body.get_parent() != null:
		if body.get_parent().has_method("take_damage"):
			body.get_parent().take_damage(damage)

	print("PROJECTILE HIT: ", body.name)

	queue_free()
