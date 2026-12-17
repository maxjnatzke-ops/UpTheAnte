extends CharacterBody3D
# One script, four enemy types. Gold head = weak point (2x damage).

const TYPES := {
	"security": {"name": "SECURITY", "hp": 60, "speed": 6.0, "range": 2.0, "damage": 1, "wait": 1.2, "shots": 0, "color": "#1d2a4a", "size": 1.0, "points": 100},
	"dealer": {"name": "DEALER", "hp": 45, "speed": 3.5, "range": 18.0, "damage": 2, "wait": 1.8, "shots": 1, "color": "#6b1f2c", "size": 1.0, "points": 125},
	"slot": {"name": "SLOT MACHINE", "hp": 140, "speed": 2.0, "range": 12.0, "damage": 1, "wait": 2.6, "shots": 5, "color": "#a98243", "size": 1.25, "points": 175},
	"bouncer": {"name": "BOUNCER", "hp": 85, "speed": 9.5, "range": 2.2, "damage": 2, "wait": 1.0, "shots": 0, "color": "#54203d", "size": 1.15, "points": 160},
	"elite": {"name": "PIT BOSS", "hp": 420, "speed": 3.8, "range": 16.0, "damage": 3, "wait": 1.5, "shots": 3, "color": "#2a0a33", "size": 1.7, "points": 600}
}

var type: String = "security"
var power: float = 1.0
var bonus: int = 1
var data: Dictionary
var health: float
var max_health: float
var cooldown: float = 1.5
var bar: Label3D
var hit_react_timer: float = 0.0
var death_started := false


func _ready() -> void:
	data = TYPES[type]
	max_health = data.hp * power
	health = max_health
	add_to_group("enemies")
	var s: float = data.size
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.5 * s
	capsule.height = 2.0 * s
	shape.shape = capsule
	shape.position.y = s
	add_child(shape)
	dress(s)
	var head := SphereMesh.new()
	head.radius = 0.27 * s
	head.height = 0.54 * s
	add_mesh(head, Color("#ffc94d"), 1.75 * s)
	bar = Label3D.new()
	bar.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bar.position.y = 2.4 * s
	bar.pixel_size = 0.0035
	bar.outline_size = 8
	add_child(bar)
	update_bar()


func add_mesh(mesh: Mesh, color: Color, height: float) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color * 0.35
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position.y = height
	add_child(node)
	return node


# Each type has its own silhouette. The model faces -Z.
func dress(s: float) -> void:
	var coat: String = data.color
	if type == "slot":
		block(Vector3(1.0, 1.35, 0.7), Vector3(0, 0.78, 0), "#b3202e", s)
		block(Vector3(1.1, 0.14, 0.8), Vector3(0, 0.07, 0), "#d6a84f", s)
		block(Vector3(0.82, 0.42, 0.04), Vector3(0, 1.08, -0.36), "#f4ead0", s)
		for x in [-0.26, 0.0, 0.26]:
			block(Vector3(0.2, 0.3, 0.03), Vector3(x, 1.08, -0.39), "#c9962c", s)
		block(Vector3(0.6, 0.1, 0.22), Vector3(0, 0.55, -0.42), "#d6a84f", s)
		rod(0.04, 0.65, Vector3(0.62, 1.15, 0), "#c8ccd4", s)
		block(Vector3(0.18, 0.18, 0.18), Vector3(0.62, 1.5, 0), "#ff3048", s)
		return
	for x in [-0.19, 0.19]:
		rod(0.12, 0.75, Vector3(x, 0.38, 0), "#101014", s)
		block(Vector3(0.22, 0.12, 0.36), Vector3(x, 0.06, -0.07), "#2a170e", s)
		rod(0.1, 0.7, Vector3(x * 2.7, 1.1, 0), coat, s)
	var shoulders := 0.82 if type != "dealer" else 0.62
	block(Vector3(shoulders, 0.4, 0.46), Vector3(0, 1.28, 0), coat, s)
	rod(0.28, 0.5, Vector3(0, 0.95, 0), coat, s)
	if type == "security":
		block(Vector3(0.4, 0.07, 0.07), Vector3(0, 1.8, -0.26), "#050507", s)
		rod(0.29, 0.14, Vector3(0, 2.02, 0), "#0c1430", s)
		block(Vector3(0.36, 0.04, 0.22), Vector3(0, 1.96, -0.3), "#050507", s)
		block(Vector3(0.12, 0.14, 0.03), Vector3(-0.2, 1.32, -0.25), "#ffd35a", s)
		rod(0.05, 0.7, Vector3(0.52, 0.7, -0.15), "#0a0a0c", s)
	elif type == "bouncer":
		block(Vector3(0.5, 0.07, 0.07), Vector3(0, 1.8, -0.26), "#050507", s)
		block(Vector3(0.14, 0.2, 0.03), Vector3(0, 1.22, -0.25), "#f2eee2", s)
		block(Vector3(0.2, 0.08, 0.04), Vector3(0, 1.38, -0.26), "#ffd35a", s)
		for x in [-0.55, 0.55]:
			rod(0.15, 0.3, Vector3(x, 1.28, 0), "#101014", s)
	elif type == "dealer":
		block(Vector3(0.2, 0.5, 0.03), Vector3(0, 1.2, -0.28), "#f2eee2", s)
		block(Vector3(0.22, 0.09, 0.04), Vector3(0, 1.44, -0.31), "#101014", s)
		block(Vector3(0.52, 0.04, 0.3), Vector3(0, 1.94, -0.2), "#1f9d62", s)
		for i in 3:
			block(Vector3(0.14, 0.22, 0.02), Vector3(0.42 + i * 0.1, 0.9 + i * 0.03, -0.25), "#f2eee2", s)
	else:
		rod(0.38, 0.04, Vector3(0, 1.98, 0), "#0a0a0c", s)
		rod(0.24, 0.38, Vector3(0, 2.18, 0), "#0a0a0c", s)
		block(Vector3(0.16, 0.8, 0.04), Vector3(0, 1.1, -0.3), "#b3202e", s).rotation.z = 0.6
		for x in [-0.47, 0.47]:
			block(Vector3(0.26, 0.1, 0.4), Vector3(x, 1.52, 0), "#ffd35a", s)
		rod(0.04, 1.2, Vector3(0.55, 0.6, -0.2), "#d6a84f", s)


func block(size: Vector3, pos: Vector3, color: String, s: float) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size * s
	return piece(mesh, pos * s, color)


func rod(radius: float, height: float, pos: Vector3, color: String, s: float) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * s
	mesh.bottom_radius = radius * s
	mesh.height = height * s
	return piece(mesh, pos * s, color)


func piece(mesh: Mesh, pos: Vector3, color: String) -> MeshInstance3D:
	var node := add_mesh(mesh, Color(color), pos.y)
	node.position = pos
	return node


func update_bar() -> void:
	var filled := ceili(10.0 * maxf(health, 0.0) / max_health)
	bar.text = "%s\n%s%s" % [data.name, "█".repeat(filled), "░".repeat(10 - filled)]


# Returns true on a critical (weak point) hit.
func take_hit(amount: float, point: Vector3) -> bool:
	var critical: bool = point.y - global_position.y > 1.5 * data.size
	var dealt: float = amount * (2.0 if critical else 1.0)
	damage_number(dealt, point, critical)
	take_damage(dealt)
	return critical


# Floating number: gold and larger on a critical hit.
func damage_number(amount: float, point: Vector3, critical: bool) -> void:
	var label := Label3D.new()
	label.text = str(roundi(amount)) + ("!" if critical else "")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.pixel_size = 0.006 if critical else 0.0045
	label.modulate = Color("#ffd35a") if critical else Color.WHITE
	label.outline_size = 10
	label.top_level = true
	get_tree().current_scene.add_child(label)
	label.global_position = point + Vector3(randf_range(-0.2, 0.2), 0.3, 0)
	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "global_position:y", label.global_position.y + 1.1, 0.7)
	tween.tween_property(label, "modulate:a", 0.0, 0.7).set_delay(0.25)
	tween.chain().tween_callback(label.queue_free)


func take_damage(amount: float) -> void:
	if health <= 0.0 or death_started:
		return
	health -= amount
	hit_react_timer = 0.12
	bar.modulate = Color("#ff7777")
	update_bar()
	if health <= 0.0:
		death_started = true
		remove_from_group("enemies")
		var manager := get_tree().get_first_node_in_group("run_manager")
		if manager != null:
			manager.target_destroyed(data.points * bonus)
		var shape := get_node_or_null("CollisionShape3D") as CollisionShape3D
		if shape != null:
			shape.set_deferred("disabled", true)
		var death_tween := create_tween()
		death_tween.set_parallel(true)
		death_tween.tween_property(self, "scale", Vector3(0.05, 0.05, 0.05), 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		death_tween.tween_property(self, "rotation:z", 0.8, 0.24)
		death_tween.chain().tween_callback(queue_free)
	else:
		var hit_tween := create_tween()
		hit_tween.tween_property(self, "scale", Vector3.ONE * 0.92, 0.045)
		hit_tween.tween_property(self, "scale", Vector3.ONE, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _physics_process(delta: float) -> void:
	if death_started:
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var offset := player.global_position - global_position
	var flat := Vector3(offset.x, 0, offset.z)
	var eye: Vector3 = global_position + Vector3.UP * 1.4 * data.size
	var query := PhysicsRayQueryParameters3D.create(eye, player.global_position + Vector3.UP)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var sees: bool = hit.is_empty() or hit.collider == player
	var in_range: bool = flat.length() <= data.range and sees
	var move: Vector3 = Vector3.ZERO if in_range else flat.normalized() * data.speed
	# Slide around cover instead of pushing into it.
	if is_on_wall() and not in_range:
		move += get_wall_normal().cross(Vector3.UP) * data.speed
	rotation.y = atan2(-flat.x, -flat.z)
	velocity.x = move.x
	velocity.z = move.z
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif is_on_wall() and not in_range:
		velocity.y = 6.0
	move_and_slide()
	cooldown -= delta
	# Telegraph before attacks; brief hit reaction overrides the telegraph.
	if hit_react_timer > 0.0:
		hit_react_timer -= delta
		if hit_react_timer <= 0.0:
			bar.modulate = Color.WHITE
	else:
		scale = Vector3.ONE * (1.1 if cooldown < 0.35 and in_range else 1.0)
	if cooldown <= 0.0 and in_range:
		cooldown = data.wait
		attack(player, eye)
	if global_position.y < -30.0:
		take_damage(health)


func attack(player: Node3D, eye: Vector3) -> void:
	if data.shots == 0:
		if absf(player.global_position.y - global_position.y) < 2.5:
			player.take_damage(roundi(data.damage * power))
		return
	var aim := (player.global_position + Vector3.UP * 0.9 - eye).normalized()
	for i in data.shots:
		var shot := preload("res://enemy_shot.gd").new()
		shot.direction = aim.rotated(Vector3.UP, (i - (data.shots - 1) / 2.0) * 0.12)
		shot.damage = roundi(data.damage * power)
		shot.owner_rid = get_rid()
		get_parent().add_child(shot)
		shot.global_position = eye
