
extends StaticBody3D

var health: float = 1.0

func take_damage(amount: float) -> void:
	health -= amount
	print("TARGET HIT!")

	if health <= 0:
		print("TARGET DESTROYED!")
		queue_free()
