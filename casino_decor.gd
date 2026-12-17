extends Node3D
# Visual layer: textures, chandeliers, rounded furniture, neon, glow and fog.

var level: Node3D


func _ready() -> void:
	level = get_parent()
	texture(level.mats.carpet, Color("#2a0610"), Color("#6e1830"), FastNoiseLite.TYPE_CELLULAR, 0.08, 0.2, 0.95)
	texture(level.mats.wall, Color("#1c0d12"), Color("#4a2418"), FastNoiseLite.TYPE_PERLIN, 0.02, 0.12, 0.45)
	texture(level.mats.dark, Color("#08080a"), Color("#3a3640"), FastNoiseLite.TYPE_PERLIN, 0.012, 0.1, 0.12)
	level.mats.brass.metallic = 0.9
	level.mats.brass.roughness = 0.22
	var gold := glow(Color("#ffcf73"), 2.5)
	for spot in [Vector3(0, 10, 0), Vector3(-22, 10, -75), Vector3(22, 10, -75), Vector3(0, 10, -100), Vector3(0, 10, 55)]:
		chandelier(spot, gold)
	for x in [-18, 18]:
		for z in [-18, 18]:
			for y in [0.4, 9.6]:
				cylinder(Vector3(x, y, z), 1.8, 0.8, level.mats.brass)
			cylinder(Vector3(x, 5, z), 1.5, 9.0, level.mats.dark)
	# Floor-edge neon along the Gaming Floor and lobby.
	var red := glow(Color("#ff2d55"), 2.0)
	for x in [-49.3, 49.3]:
		cylinder(Vector3(x, 0.2, -75), 0.12, 88.0, red).rotation.x = PI / 2
	for x in [-29.3, 29.3]:
		cylinder(Vector3(x, 8.0, 36), 0.1, 56.0, gold).rotation.x = PI / 2
	# Rounded stools around the card tables.
	for table in [Vector2(-20, -55), Vector2(20, -55), Vector2(-20, -95), Vector2(20, -95), Vector2(0, -75)]:
		for offset in [-2.4, 0.0, 2.4]:
			for side in [-3.2, 3.2]:
				cylinder(Vector3(table.x + offset, 0.75, table.y + side), 0.55, 0.25, level.mats.red)
				cylinder(Vector3(table.x + offset, 0.35, table.y + side), 0.1, 0.7, level.mats.brass)
	light_gallery()
	atmosphere.call_deferred()


func light_gallery() -> void:
	var face := glow(Color("#ff5a3c"), 1.2)
	for target in get_tree().get_nodes_in_group("targets"):
		(target.get_child(0) as MeshInstance3D).material_override = face
		var spot := SpotLight3D.new()
		spot.light_color = Color("#fff0d0")
		spot.light_energy = 6.0
		spot.spot_range = 14.0
		spot.spot_angle = 28.0
		add_child(spot)
		spot.look_at_from_position(target.position + Vector3(-5, 6, 0), target.position)
	# Cyan lane strips and overhead fill so the room reads clearly.
	var cyan := glow(Color("#35d6ff"), 1.8)
	for lane in 6:
		cylinder(Vector3(65, 0.05, -27 + lane * 18), 0.08, 66.0, cyan).rotation.z = PI / 2
	for z in [-9, 27, 63]:
		var fill := OmniLight3D.new()
		fill.position = Vector3(55, 9, z)
		fill.omni_range = 30.0
		fill.light_energy = 1.4
		add_child(fill)


func texture(material: StandardMaterial3D, low: Color, high: Color, type: int, frequency: float, scale_uv: float, rough: float) -> void:
	var noise := FastNoiseLite.new()
	noise.noise_type = type
	noise.frequency = frequency
	var ramp := Gradient.new()
	ramp.set_color(0, low)
	ramp.set_color(1, high)
	var image := NoiseTexture2D.new()
	image.noise = noise
	image.seamless = true
	image.color_ramp = ramp
	material.albedo_color = Color.WHITE
	material.albedo_texture = image
	material.uv1_triplanar = true
	material.uv1_scale = Vector3.ONE * scale_uv
	material.roughness = rough


func glow(color: Color, energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	return material


func place(mesh: Mesh, pos: Vector3, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	node.material_override = material
	add_child(node)
	return node


func cylinder(pos: Vector3, radius: float, height: float, material: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	return place(mesh, pos, material)


func chandelier(pos: Vector3, gold: Material) -> void:
	cylinder(pos + Vector3(0, 2, 0), 0.08, 4.0, level.mats.brass)
	for tier in [[3.0, 0.0], [1.8, 1.0]]:
		var ring := TorusMesh.new()
		ring.inner_radius = tier[0] - 0.12
		ring.outer_radius = tier[0]
		place(ring, pos + Vector3(0, tier[1], 0), level.mats.brass)
		for i in 10:
			var bulb := SphereMesh.new()
			bulb.radius = 0.18
			bulb.height = 0.45
			place(bulb, pos + Vector3(cos(TAU * i / 10) * tier[0], tier[1] + 0.25, sin(TAU * i / 10) * tier[0]), gold)
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = Color("#ffc470")
	light.light_energy = 1.6
	light.omni_range = 26.0
	light.shadow_enabled = true
	add_child(light)


func atmosphere() -> void:
	var found := get_tree().current_scene.find_children("*", "WorldEnvironment", true, false)
	var world: WorldEnvironment = found[0] if found else WorldEnvironment.new()
	if not found:
		add_child(world)
	if world.environment == null:
		world.environment = Environment.new()
	var env := world.environment
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.08
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#6b4a4f")
	env.ambient_light_energy = 0.6
	env.fog_enabled = true
	env.fog_light_color = Color("#1a0a10")
	env.fog_density = 0.004
