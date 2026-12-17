extends Node3D
# Third-person view on the same player: model, shoulder camera, animation.
# V toggles. [ and ] change camera distance.

var player: CharacterBody3D
var eyes: Camera3D
var gun: Node
var arm: SpringArm3D
var camera: Camera3D
var rig: Node3D
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
var muzzle: Marker3D
var held: Node3D
var muzzle_home: Vector3
var enabled := false
var phase := 0.0
var kick := 0.0
var flinch := 0.0
var squash := 0.0
var last := {"ammo": 0, "chips": 20, "switch": 0, "floor": true}


func _ready() -> void:
	add_to_group("view_mode")
	player = get_parent()
	eyes = player.get_node("FirstPersonCamera")
	gun = eyes.get_node("WeaponHolder")
	muzzle_home = gun.muzzle_flash.position
	arm = SpringArm3D.new()
	var probe := SphereShape3D.new()
	probe.radius = 0.2
	arm.shape = probe
	arm.spring_length = 3.2
	arm.position = Vector3(1.05, 0.3, 0)
	arm.add_excluded_object(player.get_rid())
	eyes.add_child(arm)
	camera = Camera3D.new()
	camera.fov = 70.0
	arm.add_child(camera)
	build_model()
	var config := ConfigFile.new()
	config.load("user://camera.cfg")
	set_enabled.call_deferred(config.get_value("camera", "third", false))


func part(parent: Node3D, mesh: Mesh, pos: Vector3, color: String) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color)
	material.roughness = 0.55
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	parent.add_child(node)
	return node


func capsule(radius: float, height: float) -> CapsuleMesh:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return mesh


func ball(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return mesh


func disc(radius: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	return mesh


func pivot(pos: Vector3) -> Node3D:
	var node := Node3D.new()
	node.position = pos
	rig.add_child(node)
	return node


# Heights are measured from the feet; the model faces -Z.
func build_model() -> void:
	rig = Node3D.new()
	add_child(rig)
	var fill := OmniLight3D.new()
	fill.position = Vector3(0.6, 2.2, 1.0)
	fill.omni_range = 3.5
	fill.light_energy = 0.8
	rig.add_child(fill)
	part(rig, capsule(0.27, 0.75), Vector3(0, 1.2, 0), "#17151d")
	part(rig, capsule(0.09, 0.45), Vector3(0, 1.28, -0.2), "#e8e2d4")
	part(rig, capsule(0.035, 0.38), Vector3(0, 1.26, -0.29), "#a3172b")
	var coat := disc(0.3, 0.55)
	coat.bottom_radius = 0.38
	part(rig, coat, Vector3(0, 0.82, 0.04), "#2a0d16")
	part(rig, ball(0.19), Vector3(0, 1.73, 0), "#c99573")
	for x in [-0.065, 0.065]:
		part(rig, ball(0.022), Vector3(x, 1.75, -0.175), "#120c0a")
	part(rig, disc(0.3, 0.03), Vector3(0, 1.86, 0), "#101015")
	part(rig, disc(0.18, 0.18), Vector3(0, 1.95, 0), "#101015")
	part(rig, disc(0.185, 0.045), Vector3(0, 1.89, 0), "#b8892f")
	for x in [-0.14, 0.14]:
		var leg := pivot(Vector3(x, 0.85, 0))
		part(leg, capsule(0.11, 0.8), Vector3(0, -0.37, 0), "#141319")
		part(leg, capsule(0.11, 0.34), Vector3(0, -0.76, -0.07), "#3a2214").rotation.x = PI / 2
		legs.append(leg)
	for x in [-0.34, 0.34]:
		var limb := pivot(Vector3(x, 1.45, 0))
		part(limb, capsule(0.085, 0.65), Vector3(0, -0.28, 0), "#17151d")
		part(limb, ball(0.085), Vector3(0, -0.62, 0), "#5a1020")
		arms.append(limb)
	held = preload("res://weapons/gun_models.gd").build()
	held.position = Vector3(0.03, -0.76, -0.05)
	held.rotation.x = -PI / 2
	held.scale = Vector3.ONE * 1.8
	arms[1].add_child(held)
	muzzle = Marker3D.new()
	muzzle.position = Vector3(0.03, -1.2, -0.1)
	arms[1].add_child(muzzle)


func set_enabled(value: bool) -> void:
	enabled = value
	rig.visible = value
	(camera if value else eyes).make_current()
	gun.models.visible = not value
	(player.get_node("MeshInstance3D") as Node3D).visible = false
	if not value:
		gun.muzzle_flash.position = muzzle_home
	var config := ConfigFile.new()
	config.set_value("camera", "third", value)
	config.save("user://camera.cfg")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_V:
			set_enabled(not enabled)
		elif event.keycode in [KEY_BRACKETLEFT, KEY_BRACKETRIGHT]:
			arm.spring_length = clampf(arm.spring_length + (-0.4 if event.keycode == KEY_BRACKETLEFT else 0.4), 1.6, 6.0)


func _process(delta: float) -> void:
	if not enabled:
		return
	var grounded := player.is_on_floor()
	var chips: int = player.chip_bar.chips
	if gun.ammo < last.ammo and last.switch == gun.switch_count:
		kick = 1.0
	if chips < last.chips:
		flinch = 1.0
	if grounded and not last.floor:
		squash = 1.0
	if last.switch != gun.switch_count:
		kick = -1.5
	last = {"ammo": gun.ammo, "chips": chips, "switch": gun.switch_count, "floor": grounded}
	kick = move_toward(kick, 0.0, delta * 6.0)
	flinch = move_toward(flinch, 0.0, delta * 3.0)
	squash = move_toward(squash, 0.0, delta * 5.0)

	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	phase += delta * speed * 1.4
	var stride := sin(phase) * clampf(speed / 9.0, 0.0, 1.0) if grounded else 0.0
	var idle := sin(Time.get_ticks_msec() * 0.002) * 0.015
	rig.rotation.y = eyes.global_rotation.y
	var lean: float = 0.9 if player.is_sliding else -clampf(speed / 60.0, 0.0, 0.35)
	rig.rotation.x = lerpf(rig.rotation.x, lean + flinch * 0.25, delta * 10.0)
	rig.position.y = lerpf(rig.position.y, -0.45 if player.is_sliding else idle - squash * 0.18, delta * 12.0)
	for i in 2:
		var air: float = 0.0 if grounded else (0.7 if i == 0 else -0.35)
		legs[i].rotation.x = 1.3 if player.is_sliding else stride * (1.0 if i == 0 else -1.0) + air
	# Gun arm follows the aim; reloading lowers it.
	var aim: float = PI / 2.0 + eyes.global_rotation.x + kick * 0.3
	if gun.is_reloading:
		aim = 0.6 + sin(Time.get_ticks_msec() * 0.015) * 0.2
	arms[1].rotation.x = lerpf(arms[1].rotation.x, aim, delta * 18.0)
	arms[0].rotation.x = 1.0 if gun.is_reloading else -stride * 0.8
	for i in 2:
		held.get_child(i).visible = i == gun.slot
	gun.muzzle_flash.global_position = muzzle.global_position
