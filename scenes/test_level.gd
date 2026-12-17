extends Node3D
# The casino: Lobby (spawn), Gaming Floor (north, combat), Shooting Gallery
# (east), High Roller parkour (west), Lounge and Vault (south). -Z is north.

const TARGET_SCRIPT = preload("res://target.gd")
var mats: Dictionary = {}
var gate: StaticBody3D


func _enter_tree() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var index := AudioServer.bus_count
			AudioServer.add_bus(index)
			AudioServer.set_bus_name(index, bus_name)
			AudioServer.set_bus_send(index, "Master")


func _ready() -> void:
	add_to_group("level")
	var colors := {"carpet": "#4a0f1c", "felt": "#0f5b3a", "wall": "#2b1c24", "brass": "#a98243", "dark": "#141217", "red": "#8e1420", "blue": "#17617c"}
	for key in colors:
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(colors[key])
		material.roughness = 0.5
		material.metallic = 0.6 if key == "brass" else 0.1
		mats[key] = material
	build_shell()
	build_lobby()
	build_gaming_floor()
	build_gallery()
	build_high_roller()
	build_lounge()
	create_arcana_pickups()
	add_child(preload("res://casino_decor.gd").new())
	print("UP THE ANTE CASINO CREATED")


func box(pos: Vector3, size: Vector3, mat: String, solid: bool = true) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = mats[mat]
	body.add_child(visual)
	if solid:
		var shape := BoxShape3D.new()
		shape.size = size
		var collision := CollisionShape3D.new()
		collision.shape = shape
		body.add_child(collision)
	add_child(body)
	return body


func sign_text(text: String, pos: Vector3, yaw: float = 0.0, size: int = 160) -> void:
	var label := Label3D.new()
	label.text = text
	label.position = pos
	label.rotation.y = yaw
	label.font_size = size
	label.pixel_size = 0.01
	label.modulate = Color("#ffd27a")
	add_child(label)


func lamp(pos: Vector3, color: Color = Color("#ffd9a0")) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = 0.7
	light.omni_range = 32.0
	add_child(light)


# Wall from a to b along one axis, 12 m tall.
func wall(a: Vector2, b: Vector2) -> void:
	var mid := (a + b) / 2.0
	var size := Vector3(absf(b.x - a.x) + 1.0, 12, absf(b.y - a.y) + 1.0)
	box(Vector3(mid.x, 6, mid.y), size, "wall")
	box(Vector3(mid.x, 3.5, mid.y), Vector3(size.x + 0.1, 0.25, size.z + 0.1), "brass", false)


func build_shell() -> void:
	# Floors. The High Roller wing is left open over a pit.
	box(Vector3(0, -0.5, -75), Vector3(100, 1, 90), "carpet")
	box(Vector3(0, -0.5, 25), Vector3(60, 1, 110), "carpet")
	box(Vector3(65, -0.5, 25), Vector3(70, 1, 110), "dark")
	box(Vector3(-35, -0.5, 25), Vector3(10, 1, 110), "dark")
	# Outer walls
	for line in [[-50, -120, 50, -120], [-50, -120, -50, -30], [50, -120, 50, -30],
			[-100, -30, -50, -30], [50, -30, 100, -30], [-100, -30, -100, 80],
			[100, -30, 100, 80], [-100, 80, 100, 80]]:
		wall(Vector2(line[0], line[1]), Vector2(line[2], line[3]))
	# Inner walls with 16 m doorways
	for line in [[-50, -30, -8, -30], [8, -30, 50, -30],
			[-30, -30, -30, -8], [-30, 8, -30, 80], [30, -30, 30, -8], [30, 8, 30, 80]]:
		wall(Vector2(line[0], line[1]), Vector2(line[2], line[3]))
	# Ceiling lets the sun through so rooms stay readable.
	var roof := box(Vector3(0, 14, -20), Vector3(202, 0.5, 202), "dark", false)
	(roof.get_child(0) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in [-75, -25, 25, 75]:
		for z in [-100, -60, -15, 25, 62]:
			lamp(Vector3(x, 10, z))


func build_lobby() -> void:
	sign_text("UP THE ANTE", Vector3(0, 9, -29))
	sign_text("GAMING FLOOR", Vector3(0, 6, -29), 0.0, 90)
	sign_text("SHOOTING GALLERY", Vector3(29, 6, 0), -PI / 2, 90)
	sign_text("HIGH ROLLER", Vector3(-29, 6, 0), PI / 2, 90)
	for x in [-18, 18]:
		for z in [-18, 18]:
			box(Vector3(x, 5, z), Vector3(2, 10, 2), "brass")


func build_gaming_floor() -> void:
	# Slot machine rows give cover; gaps let enemies and players through.
	for x in [-42, 42]:
		for z in range(-108, -40, 9):
			box(Vector3(x, 1.6, z), Vector3(2, 3.2, 3), "red")
			box(Vector3(x - signf(x) * 1.05, 2.2, z), Vector3(0.1, 1, 2), "brass", false)
	# Card tables: low enough to jump onto.
	for pos in [Vector2(-20, -55), Vector2(20, -55), Vector2(-20, -95), Vector2(20, -95), Vector2(0, -75)]:
		box(Vector3(pos.x, 0.55, pos.y), Vector3(7, 1.1, 4), "felt")
		box(Vector3(pos.x, 1.15, pos.y), Vector3(7.4, 0.15, 4.4), "brass")
	sign_text("THE HOUSE ALWAYS WINS", Vector3(0, 8, -119))
	for x in [-25, 25]:
		lamp(Vector3(x, 8, -80), Color("#ff3048"))
	gate = box(Vector3(0, 6, -30), Vector3(16, 12, 1), "brass")
	set_locked(false)


# The doors seal while a floor is being fought.
func set_locked(locked: bool) -> void:
	gate.visible = locked
	(gate.get_child(1) as CollisionShape3D).set_deferred("disabled", not locked)


func build_gallery() -> void:
	for lane in 5:
		var z := -18 + lane * 18
		box(Vector3(42, 0.6, z), Vector3(1.2, 1.2, 8), "felt")
		for distance in [58, 74, 92]:
			create_target(Vector3(distance, 2.0 + lane % 3, z + (distance % 3) * 3 - 3), PI / 2)


func build_high_roller() -> void:
	# Stepping platforms over the pit, plus two wall-run walls.
	var path := [Vector3(-46, 0, 0), Vector3(-54, 1, -6), Vector3(-62, 2, -12), Vector3(-72, 2, -10),
		Vector3(-82, 3, -2), Vector3(-90, 3, 12), Vector3(-86, 4, 26), Vector3(-76, 4, 36),
		Vector3(-66, 5, 46), Vector3(-76, 5, 58), Vector3(-90, 6, 68)]
	for point in path:
		box(point - Vector3(0, 0.5, 0), Vector3(6, 1, 6), "blue")
		box(point + Vector3(0, 0.03, 0), Vector3(3, 0.05, 3), "brass", false)
		# Glowing underside so the next landing is easy to spot in the dark.
		lamp(point + Vector3(0, 2.5, 0), Color("#4fdcff"))
	box(Vector3(-67, 4, -17), Vector3(18, 9, 1), "red")
	box(Vector3(-93, 6, 20), Vector3(1, 10, 18), "red")
	var challenge := preload("res://high_roller.gd").new()
	challenge.path = path
	add_child(challenge)
	sign_text("JACKPOT", Vector3(-90, 10, 70), PI / 2)


func build_lounge() -> void:
	box(Vector3(-18, 0.7, 55), Vector3(3, 1.4, 24), "felt")
	for z in range(46, 68, 4):
		box(Vector3(-14, 0.5, z), Vector3(1.2, 1, 1.2), "red")
	wall(Vector2(8, 55), Vector2(30, 55))
	sign_text("THE VAULT", Vector3(19, 6, 54), PI)
	for x in [14, 19, 24]:
		box(Vector3(x, 1, 70), Vector3(3, 2, 3), "brass")


func create_target(pos: Vector3, rotation_y: float = 0.0) -> void:
	var target := StaticBody3D.new()
	target.set_script(TARGET_SCRIPT)
	target.position = pos
	target.rotation.y = rotation_y
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.5, 1.6, 0.3)
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = mats["red"]
	target.add_child(visual)
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	target.add_child(collision)
	target.add_to_group("targets")
	add_child(target)


# --------------------------------------------------
# ARCANA PICKUPS
# --------------------------------------------------

# Three different cards sit in the lobby; which ones changes every launch.
# Rarer cards are less likely to appear.
func create_arcana_pickups() -> void:
	var catalog := preload("res://arcana_catalog.gd")
	var pickup_scene: PackedScene = preload("res://arcana_pickup.tscn")
	var odds := {"COMMON": 5.0, "RARE": 3.0, "EPIC": 1.5, "LEGENDARY": 0.5}
	var pool: Array = catalog.CARDS.keys()
	var spots := [Vector3(-5, 1.4, -6), Vector3(0, 1.4, -8), Vector3(5, 1.4, -6)]
	for spot in spots:
		var total := 0.0
		for id in pool:
			total += odds[catalog.CARDS[id].rarity]
		var roll := randf() * total
		var chosen: String = pool[0]
		for id in pool:
			roll -= odds[catalog.CARDS[id].rarity]
			if roll <= 0.0:
				chosen = id
				break
		pool.erase(chosen)
		var pickup := pickup_scene.instantiate()
		pickup.card_id = chosen
		pickup.display_name = catalog.CARDS[chosen].name
		pickup.position = spot
		add_child(pickup)
