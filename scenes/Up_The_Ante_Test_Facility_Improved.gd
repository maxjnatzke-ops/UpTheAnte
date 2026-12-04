
extends Node3D

const TARGET_SCRIPT = preload("res://target.gd")

# --------------------------------------------------
# MATERIALS
# --------------------------------------------------

var floor_mat: StandardMaterial3D
var wall_mat: StandardMaterial3D
var dark_mat: StandardMaterial3D
var brass_mat: StandardMaterial3D
var red_mat: StandardMaterial3D
var blue_mat: StandardMaterial3D
var orange_mat: StandardMaterial3D
var light_mat: StandardMaterial3D
var glass_mat: StandardMaterial3D


func _ready() -> void:
	create_materials()

	create_main_hub()
	create_shooting_range()
	create_parkour_course()
	create_combat_course()
	create_architecture_details()
	create_course_details()
	create_course_gates()

	print("UP THE ANTE TEST FACILITY CREATED")


# --------------------------------------------------
# MATERIAL CREATION
# --------------------------------------------------

func create_materials() -> void:
	floor_mat = make_material(Color("#292a30"), 0.15)
	wall_mat = make_material(Color("#37383e"), 0.25)
	dark_mat = make_material(Color("#111216"), 0.1)
	brass_mat = make_material(Color("#a98243"), 0.7)
	red_mat = make_material(Color("#681f2c"), 0.2)
	blue_mat = make_material(Color("#17617c"), 0.25)
	orange_mat = make_material(Color("#9b5025"), 0.2)
	light_mat = make_material(Color("#ffdc9c"), 0.1, true)

	glass_mat = make_material(Color("#477b88"), 0.4)
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.albedo_color.a = 0.3


func make_material(
	color: Color,
	metallic: float = 0.0,
	emission: bool = false
) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.38

	if emission:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 1.5

	return material


# --------------------------------------------------
# MAIN HUB
# --------------------------------------------------

func create_main_hub() -> void:
	create_box(
		Vector3(0, -0.5, 0),
		Vector3(120, 1, 140),
		floor_mat
	)

	create_box(
		Vector3(0, -0.5, 90),
		Vector3(40, 1, 40),
		floor_mat
	)

	# Decorative floor panels
	for x in range(-50, 60, 20):
		for z in range(-60, 70, 20):
			create_box(
				Vector3(x, 0.015, z),
				Vector3(19.5, 0.03, 19.5),
				dark_mat,
				false
			)

	# Entrance carpet
	create_box(
		Vector3(0, 0.025, 65),
		Vector3(18, 0.05, 55),
		red_mat,
		false
	)

	for x in [-9.5, 9.5]:
		create_box(
			Vector3(x, 0.06, 65),
			Vector3(0.4, 0.04, 55),
			brass_mat,
			false
		)

	# Pillars
	for x in [-48, 48]:
		for z in [-45, -10, 25, 55]:
			create_pillar(Vector3(x, 0, z))

	# Ceiling
	create_box(
		Vector3(0, 15, 0),
		Vector3(120, 1, 140),
		dark_mat,
		false
	)

	# Ceiling beams
	for z in [-55, -25, 5, 35, 65]:
		create_box(
			Vector3(0, 14.3, z),
			Vector3(120, 0.5, 1),
			brass_mat,
			false
		)

	# Central ceiling feature
	create_box(
		Vector3(0, 14.35, 0),
		Vector3(28, 0.3, 28),
		red_mat,
		false
	)

	create_box(
		Vector3(0, 14.55, 0),
		Vector3(20, 0.15, 20),
		brass_mat,
		false
	)

	# Lighting
	create_light(Vector3(0, 12, 0), 3.0, 24)
	create_light(Vector3(-35, 11, 35), 2.0, 16)
	create_light(Vector3(35, 11, 35), 2.0, 16)

	# Signs
	create_sign("UP THE ANTE", Vector3(0, 10, 55), Color("#e5bd78"), 1.5)
	create_sign("THE HOUSE ALWAYS WINS", Vector3(0, 7, 55), Color("#c5a36a"), 0.7)

	create_sign("SHOOTING RANGE", Vector3(-48, 6, 0), Color("#e58b78"), 0.7)
	create_sign("PARKOUR", Vector3(48, 6, 0), Color("#64b5d0"), 0.7)
	create_sign("COMBAT COURSE", Vector3(0, 6, -60), Color("#e5a05a"), 0.7)


func create_pillar(pos: Vector3) -> void:
	create_box(
		pos + Vector3(0, 7, 0),
		Vector3(3, 14, 3),
		wall_mat
	)

	create_box(
		pos + Vector3(0, 0.5, 0),
		Vector3(4, 1, 4),
		brass_mat
	)

	create_box(
		pos + Vector3(0, 13.5, 0),
		Vector3(4, 1, 4),
		brass_mat
	)


# --------------------------------------------------
# SHOOTING RANGE
# --------------------------------------------------

func create_shooting_range() -> void:
	create_box(
		Vector3(-160, -0.5, 0),
		Vector3(200, 1, 140),
		floor_mat
	)

	# Lane dividers
	for z in [-35, 0, 35]:
		create_box(
			Vector3(-160, 2, z),
			Vector3(180, 4, 0.5),
			wall_mat
		)

		create_box(
			Vector3(-160, 4.1, z),
			Vector3(180, 0.12, 0.25),
			red_mat,
			false
		)

	# Targets
	for x in range(-240, -70, 20):
		for z in [-55, -45, -25, -15, 15, 25, 45, 55]:
			create_target(Vector3(x, 1.2, z), PI / 2.0)

	# Raised firing platforms
	for x in [-220, -100]:
		create_box(
			Vector3(x, 3, 0),
			Vector3(12, 1, 80),
			dark_mat
		)

	# Outer walls
	create_box(Vector3(-260, 4, 0), Vector3(1, 8, 140), wall_mat)
	create_box(Vector3(-160, 4, -70), Vector3(200, 8, 1), wall_mat)
	create_box(Vector3(-160, 4, 70), Vector3(200, 8, 1), wall_mat)

	create_sign(
		"SHOOTING RANGE",
		Vector3(-160, 10, -60),
		Color("#e58b78"),
		1.0
	)


# --------------------------------------------------
# PARKOUR COURSE
# --------------------------------------------------

func create_parkour_course() -> void:
	create_box(
		Vector3(160, -0.5, 0),
		Vector3(200, 1, 140),
		floor_mat
	)

	# Main elevated route
	var platforms := [
		Vector3(85, 2, -45),
		Vector3(105, 4, -30),
		Vector3(125, 6, -45),
		Vector3(145, 8, -25),
		Vector3(165, 10, -45),
		Vector3(185, 8, -25),
		Vector3(205, 11, -45),
		Vector3(225, 8, -25),
		Vector3(240, 6, 0),
		Vector3(220, 9, 25),
		Vector3(195, 12, 45),
		Vector3(170, 9, 25),
		Vector3(145, 12, 45),
		Vector3(120, 8, 25),
		Vector3(95, 6, 45)
	]

	for p in platforms:
		create_box(p, Vector3(12, 1, 12), blue_mat)

	# Easier route
	var easy_route := [
		Vector3(85, 1, 20),
		Vector3(110, 2, 5),
		Vector3(135, 3, 20),
		Vector3(160, 4, 5),
		Vector3(185, 3, 20),
		Vector3(210, 4, 5),
		Vector3(235, 3, 20)
	]

	for p in easy_route:
		create_box(p, Vector3(15, 1, 15), wall_mat)

	# Wall-run corridor
	create_wall_run_corridor(
		Vector3(160, 7, -45),
		32,
		14,
		Color("#17617c")
	)

	# Moving platform
	create_moving_platform(
		Vector3(150, 5, 5),
		Vector3(150, 5, 17),
		Vector3(12, 1, 12),
		blue_mat,
		3.0
	)

	# Rotating obstacle
	create_rotating_bar(
		Vector3(210, 3, -5),
		14.0,
		0.5,
		4.0
	)

	# Outer walls
	create_box(Vector3(260, 4, 0), Vector3(1, 8, 140), wall_mat)
	create_box(Vector3(160, 4, -70), Vector3(200, 8, 1), wall_mat)
	create_box(Vector3(160, 4, 70), Vector3(200, 8, 1), wall_mat)

	create_sign(
		"PARKOUR COURSE",
		Vector3(160, 12, -60),
		Color("#64b5d0"),
		1.0
	)


# --------------------------------------------------
# COMBAT PARKOUR
# --------------------------------------------------

func create_combat_course() -> void:
	create_box(
		Vector3(0, -0.5, -185),
		Vector3(120, 1, 230),
		floor_mat
	)

	var platforms := [
		Vector3(-35, 2, -100),
		Vector3(-15, 4, -115),
		Vector3(10, 6, -100),
		Vector3(35, 4, -125),
		Vector3(20, 8, -145),
		Vector3(0, 10, -160),
		Vector3(-25, 7, -180),
		Vector3(-40, 5, -200),
		Vector3(-15, 9, -215),
		Vector3(15, 12, -230),
		Vector3(40, 8, -245),
		Vector3(20, 13, -265),
		Vector3(-5, 10, -280)
	]

	for p in platforms:
		create_box(p, Vector3(12, 1, 12), orange_mat)

	# Side obstacles
	for z in [-125, -165, -205, -245]:
		create_box(
			Vector3(-48, 2, z),
			Vector3(5, 4, 8),
			wall_mat
		)

		create_box(
			Vector3(48, 2, z - 15),
			Vector3(5, 4, 8),
			wall_mat
		)

	# Wall-run corridor
	create_wall_run_corridor(
		Vector3(0, 7, -190),
		35,
		14,
		Color("#9b5025")
	)

	# Targets
	var targets := [
		Vector3(-35, 2.8, -100),
		Vector3(-15, 4.8, -115),
		Vector3(10, 6.8, -100),
		Vector3(35, 4.8, -125),
		Vector3(20, 8.8, -145),
		Vector3(0, 10.8, -160),
		Vector3(-25, 7.8, -180),
		Vector3(-40, 5.8, -200),
		Vector3(-15, 9.8, -215),
		Vector3(15, 12.8, -230),
		Vector3(40, 8.8, -245),
		Vector3(20, 13.8, -265),
		Vector3(-5, 10.8, -280)
	]

	for p in targets:
		create_target(p)

	create_sign(
		"COMBAT PARKOUR",
		Vector3(0, 10, -80),
		Color("#e5a05a"),
		1.0
	)


# --------------------------------------------------
# MOVING PLATFORM
# --------------------------------------------------

func create_moving_platform(
	start_pos: Vector3,
	end_pos: Vector3,
	dimensions: Vector3,
	material: Material,
	move_time: float
) -> void:
	var platform := AnimatableBody3D.new()
	platform.position = start_pos
	platform.sync_to_physics = true
	add_child(platform)

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	platform.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	platform.add_child(collision)

	var tween := create_tween()
	tween.set_loops()

	tween.tween_property(
		platform,
		"position",
		end_pos,
		move_time
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(
		platform,
		"position",
		start_pos,
		move_time
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# --------------------------------------------------
# ROTATING OBSTACLE
# --------------------------------------------------

func create_rotating_bar(
	pos: Vector3,
	bar_length: float,
	bar_thickness: float,
	rotation_time: float
) -> void:
	var pivot := Node3D.new()
	pivot.position = pos
	add_child(pivot)

	var bar := AnimatableBody3D.new()
	bar.sync_to_physics = true
	pivot.add_child(bar)

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(bar_length, bar_thickness, bar_thickness)
	mesh_instance.mesh = mesh
	mesh_instance.material_override = brass_mat
	bar.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	collision.shape = shape
	bar.add_child(collision)

	var tween := create_tween()
	tween.set_loops()

	tween.tween_property(
		pivot,
		"rotation:y",
		TAU,
		rotation_time
	).from(0.0)


# --------------------------------------------------
# WALL RUN CORRIDOR
# --------------------------------------------------

func create_wall_run_corridor(
	center: Vector3,
	length: float,
	height: float,
	block_color: Color
) -> void:
	var corridor_material := make_material(block_color)

	create_box(
		center + Vector3(-7, 0, 0),
		Vector3(1, height, length),
		corridor_material
	)

	create_box(
		center + Vector3(7, 0, 0),
		Vector3(1, height, length),
		corridor_material
	)


# --------------------------------------------------
# ARCHITECTURE DETAILS
# --------------------------------------------------

func create_architecture_details() -> void:
	# Brass floor borders
	for x in [-58, 58]:
		create_box(
			Vector3(x, 0.08, 0),
			Vector3(0.3, 0.12, 130),
			brass_mat,
			false
		)

	# Decorative ceiling lights
	for x in [-40, -20, 20, 40]:
		for z in [-45, -15, 15, 45]:
			create_box(
				Vector3(x, 14.2, z),
				Vector3(5, 0.15, 5),
				brass_mat,
				false
			)

			create_light(
				Vector3(x, 12.5, z),
				1.5,
				12
			)

	# Burgundy wall panels
	for z in [-45, -15, 15, 45]:
		create_box(
			Vector3(-58.5, 5, z),
			Vector3(0.3, 8, 12),
			red_mat,
			false
		)

		create_box(
			Vector3(58.5, 5, z),
			Vector3(0.3, 8, 12),
			red_mat,
			false
		)

	# Glass railing around selected parkour platforms
	create_box(
		Vector3(160, 2, 67),
		Vector3(80, 4, 0.25),
		glass_mat,
		false
	)

	create_box(
		Vector3(160, 2, 67.2),
		Vector3(80, 0.15, 0.35),
		brass_mat,
		false
	)


# --------------------------------------------------
# TARGETS
# --------------------------------------------------

func create_target(pos: Vector3, rotation_y: float = 0.0) -> void:
	var target := StaticBody3D.new()
	target.set_script(TARGET_SCRIPT)
	target.position = pos
	target.rotation.y = rotation_y
	add_child(target)

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.5, 1.6, 0.3)
	mesh_instance.mesh = mesh

	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#c63b35")
	material.emission_enabled = true
	material.emission = Color("#59120f")
	mesh_instance.material_override = material

	target.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.5, 1.6, 0.3)
	collision.shape = shape
	target.add_child(collision)

	target.add_to_group("targets")


# --------------------------------------------------
# LIGHTING AND SIGNS
# --------------------------------------------------

func create_light(
	pos: Vector3,
	energy: float,
	range_value: float
) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = Color("#ffdb9e")
	light.light_energy = energy
	light.omni_range = range_value
	add_child(light)


func create_sign(
	text_value: String,
	pos: Vector3,
	color: Color,
	size: float
) -> void:
	var label := Label3D.new()
	label.text = text_value
	label.position = pos
	label.modulate = color
	label.font_size = int(64 * size)
	label.outline_size = 12
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)


# --------------------------------------------------
# GENERAL BOX CREATION
# --------------------------------------------------

func create_box(
	pos: Vector3,
	dimensions: Vector3,
	material: Material,
	collision_enabled: bool = true
) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	add_child(body)

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	body.add_child(mesh_instance)

	if collision_enabled:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		body.add_child(collision)
	else:
		body.collision_layer = 0
		body.collision_mask = 0



# --------------------------------------------------
# COURSE PRESENTATION
# --------------------------------------------------

func create_course_details() -> void:
	# Main hub floor inlays
	for x in [-52, -36, -20, 20, 36, 52]:
		create_box(
			Vector3(x, 0.025, 0),
			Vector3(0.12, 0.04, 118),
			brass_mat,
			false
		)

	# Shooting range lane markings
	for z in [-55, -45, -25, -15, 15, 25, 45, 55]:
		create_box(
			Vector3(-160, 0.025, z),
			Vector3(180, 0.035, 0.16),
			brass_mat,
			false
		)

	# Shooting range firing line
	create_box(
		Vector3(-245, 0.04, 0),
		Vector3(0.35, 0.06, 126),
		red_mat,
		false
	)

	# Small illuminated lane indicators
	for x in [-235, -195, -155, -115, -75]:
		for z in [-62, 62]:
			create_box(
				Vector3(x, 0.08, z),
				Vector3(2.5, 0.12, 0.5),
				light_mat,
				false
			)

	# Parkour floor guide lines
	for z in [-55, -35, -15, 5, 25, 45, 65]:
		create_box(
			Vector3(160, 0.025, z),
			Vector3(184, 0.035, 0.12),
			blue_mat,
			false
		)

	# Combat course floor guide lines
	for z in [-105, -135, -165, -195, -225, -255, -285]:
		create_box(
			Vector3(0, 0.025, z),
			Vector3(108, 0.035, 0.12),
			orange_mat,
			false
		)

	# Subtle industrial support columns in the shooting range
	for x in [-245, -205, -165, -125, -85]:
		for z in [-66, 66]:
			create_box(
				Vector3(x, 4, z),
				Vector3(1.2, 8, 1.2),
				dark_mat
			)
			create_box(
				Vector3(x, 7.8, z),
				Vector3(1.8, 0.35, 1.8),
				brass_mat,
				false
			)

	# Parkour side lighting
	for x in [72, 248]:
		for z in [-50, -20, 10, 40]:
			create_light(Vector3(x, 5, z), 0.8, 10)

	# Combat course side lighting
	for z in [-110, -150, -190, -230, -270]:
		create_light(Vector3(-52, 5, z), 0.65, 9)
		create_light(Vector3(52, 5, z), 0.65, 9)


func create_course_gates() -> void:
	# Shooting range entrance frame
	create_gate(
		Vector3(-65, 0, 0),
		12.0,
		8.0,
		red_mat,
		brass_mat
	)
	create_sign(
		"RANGE ENTRY",
		Vector3(-65, 9, 0),
		Color("#e5bd78"),
		0.55
	)

	# Parkour start and finish frames
	create_gate(
		Vector3(78, 0, 0),
		16.0,
		9.0,
		blue_mat,
		brass_mat
	)
	create_sign(
		"START",
		Vector3(78, 10, 0),
		Color("#64b5d0"),
		0.75
	)

	create_gate(
		Vector3(246, 0, 0),
		16.0,
		9.0,
		blue_mat,
		brass_mat
	)
	create_sign(
		"FINISH",
		Vector3(246, 10, 0),
		Color("#ffdc9c"),
		0.75
	)

	# Combat parkour start and finish frames
	create_gate(
		Vector3(0, 0, -82),
		16.0,
		9.0,
		orange_mat,
		brass_mat
	)
	create_sign(
		"COMBAT START",
		Vector3(0, 10, -82),
		Color("#e5a05a"),
		0.65
	)

	create_gate(
		Vector3(0, 0, -292),
		16.0,
		9.0,
		orange_mat,
		brass_mat
	)
	create_sign(
		"COURSE COMPLETE",
		Vector3(0, 10, -292),
		Color("#ffdc9c"),
		0.6
	)


func create_gate(
	center: Vector3,
	width: float,
	height: float,
	frame_material: Material,
	accent_material: Material
) -> void:
	var post_width := 0.8

	# Left and right structural posts
	for side in [-1.0, 1.0]:
		create_box(
			center + Vector3(side * (width / 2.0), height / 2.0, 0),
			Vector3(post_width, height, 1.0),
			frame_material
		)

		create_box(
			center + Vector3(side * (width / 2.0), 0.25, 0),
			Vector3(1.2, 0.5, 1.4),
			accent_material,
			false
		)

	# Header beam
	create_box(
		center + Vector3(0, height, 0),
		Vector3(width + post_width, 1.0, 1.2),
		frame_material
	)

	# Thin illuminated header strip
	create_box(
		center + Vector3(0, height - 0.65, -0.62),
		Vector3(width - 1.0, 0.12, 0.08),
		light_mat,
		false
	)

	# Small floor threshold
	create_box(
		center + Vector3(0, 0.035, 0),
		Vector3(width, 0.07, 1.8),
		accent_material,
		false
	)
