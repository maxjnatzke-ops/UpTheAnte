extends MeshInstance3D
# A thrown card. Dodgeable; stops on walls.

var direction := Vector3.FORWARD
var damage: int = 1
var owner_rid: RID
var life: float = 4.0


func _ready() -> void:
	add_to_group("enemy_shots")
	var card := BoxMesh.new()
	card.size = Vector3(0.25, 0.35, 0.05)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#ff4055")
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	card.material = material
	mesh = card


func _physics_process(delta: float) -> void:
	var next := global_position + direction * 15.0 * delta
	var query := PhysicsRayQueryParameters3D.create(global_position, next)
	query.exclude = [owner_rid]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	rotation.y += delta * 10.0
	life -= delta
	if not hit.is_empty():
		if hit.collider.is_in_group("player"):
			hit.collider.take_damage(damage)
		queue_free()
		return
	global_position = next
	if life <= 0.0:
		queue_free()
