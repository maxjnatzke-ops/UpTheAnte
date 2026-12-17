extends StaticBody3D

var health: float = 1.0

func take_damage(amount: float) -> void:
	health -= amount
	print("TARGET HIT! Remaining: ", health)
	if health <= 0.0:
		print("TARGET DESTROYED!")
		var run_manager := get_tree().get_first_node_in_group("run_manager")
		if run_manager != null:
			run_manager.call("target_destroyed")
		queue_free()
