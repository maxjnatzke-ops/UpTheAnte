
extends Area3D

@export var speed: float = 50.0
@export var damage: float = 20.0
@export var lifetime: float = 8.0

var direction: Vector3 = Vector3.ZERO


func _ready() -> void:
	monitoring = false


func _physics_process(delta: float) -> void:

	var next := global_position + direction * speed * delta
	var query := PhysicsRayQueryParameters3D.create(global_position, next)
	var player := get_tree().get_first_node_in_group("player") as CollisionObject3D
	if player != null:
		query.exclude = [player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		_on_hit(hit.collider, hit.position)
		return
	global_position = next

	lifetime -= delta

	if lifetime <= 0.0:
		queue_free()


func _on_hit(body: Node3D, point: Vector3) -> void:
	set_physics_process(false)

	var critical := false
	if body.has_method("take_hit"):
		critical = body.take_hit(damage, point)
		get_tree().call_group("weapon", "show_hit", critical)

	elif body.has_method("take_damage"):
		body.take_damage(damage)

	elif body.get_parent() != null:
		if body.get_parent().has_method("take_damage"):
			body.get_parent().take_damage(damage)

	spawn_impact_burst(point, critical)
	print("PROJECTILE HIT: ", body.name)

	queue_free()


func spawn_impact_burst(point: Vector3, critical: bool) -> void:
	var root := Node3D.new()
	root.name = "ImpactBurst"
	get_tree().current_scene.add_child(root)
	root.global_position = point
	var tint := Color("#ffd35a") if critical else Color("#f3e4c5")
	for i in 7:
		var spark := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.035 if critical else 0.025
		mesh.height = mesh.radius * 2.0
		spark.mesh = mesh
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = tint
		material.emission_enabled = true
		material.emission = tint * 2.0
		spark.material_override = material
		root.add_child(spark)
		var direction := Vector3(randf_range(-1.0, 1.0), randf_range(-0.3, 1.0), randf_range(-1.0, 1.0)).normalized()
		var destination := direction * randf_range(0.25, 0.65)
		var tween := spark.create_tween()
		tween.set_parallel(true)
		tween.tween_property(spark, "position", destination, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(spark, "scale", Vector3.ZERO, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	var cleanup := root.create_tween()
	cleanup.tween_interval(0.28)
	cleanup.tween_callback(root.queue_free)
