extends SubViewportContainer
# 3D card shelf: hover to lift a card, drag to rotate it.

signal hovered(card_id: String)

const CATALOG = preload("res://arcana_catalog.gd")
const TINTS := {"strength":"#b3262f", "the_chariot":"#2563a8", "wheel_of_fortune":"#c9962c", "the_magician":"#2563a8", "the_empress":"#c9962c", "the_devil":"#b3262f", "death":"#b3262f", "the_sun":"#c9962c", "the_world":"#2563a8", "temperance":"#b3262f", "the_tower":"#c9962c", "justice":"#2563a8"}

var view: SubViewport
var camera: Camera3D
var cards: Dictionary = {}
var current := ""
var last_mouse := Vector2.ZERO


func _ready() -> void:
	stretch = true
	view = SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	add_child(view)
	camera = Camera3D.new()
	camera.position.z = 6.0
	camera.fov = 40.0
	view.add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.5, -0.5, 0)
	sun.shadow_enabled = true
	view.add_child(sun)


func solid(color: Color, metal: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metal
	material.roughness = 0.3
	return material


func rounded(size: Vector2, depth: float, material: Material) -> CSGPolygon3D:
	var points := PackedVector2Array()
	var corners := [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]
	for c in 4:
		for step in 6:
			var angle := (c + step / 5.0) * PI / 2.0
			points.append(corners[c] * (size / 2.0 - Vector2.ONE * 0.09) + Vector2.from_angle(angle) * 0.09)
	var shape := CSGPolygon3D.new()
	shape.polygon = points
	shape.depth = depth
	shape.position.z = depth / 2.0
	shape.material = material
	return shape


func build(card_id: String, level: int) -> Node3D:
	var card := Node3D.new()
	# The frame color communicates rarity; the lower-right pip communicates stack level.
	var border := CATALOG.rarity_color(String(CATALOG.CARDS[card_id].rarity))
	card.add_child(rounded(Vector2(1.05, 1.7), 0.07, solid(border, 0.7)))
	var quad := QuadMesh.new()
	quad.size = Vector2(0.92, 1.53)
	var art := StandardMaterial3D.new()
	art.albedo_texture = CATALOG.texture_for(card_id)
	art.roughness = 0.35
	var front := MeshInstance3D.new()
	front.mesh = quad
	front.material_override = art
	front.position.z = 0.04
	card.add_child(front)
	var back := rounded(Vector2(0.92, 1.55), 0.01, solid(Color("#43101c")))
	back.position.z = -0.035
	card.add_child(back)
	for radius in [0.3, 0.18]:
		var torus := TorusMesh.new()
		torus.inner_radius = radius - 0.03
		torus.outer_radius = radius
		var ring := MeshInstance3D.new()
		ring.mesh = torus
		ring.material_override = solid(Color("#d6ad60"), 0.9)
		ring.rotation.x = PI / 2.0
		ring.position.z = -0.045
		card.add_child(ring)
	var count := Label3D.new()
	count.text = "x%d" % level if level > 0 else "USE"
	count.position = Vector3(0.36, 0.66, 0.07)
	count.outline_size = 10
	card.add_child(count)
	return card


func show_cards(owned: Dictionary) -> void:
	for card in cards.values():
		card.queue_free()
	cards.clear()
	current = ""
	var ids := owned.keys()
	for i in ids.size():
		var card := build(ids[i], owned[ids[i]])
		var row := i / 6
		var in_row := mini(ids.size() - row * 6, 6)
		var home := Vector3((i % 6 - (in_row - 1) / 2.0) * 1.3, -row * 1.9 + (ids.size() - 1) / 6 * 0.95, 0)
		card.position = home
		card.set_meta("home", home)
		view.add_child(card)
		cards[ids[i]] = card


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var mouse := get_local_mouse_position()
	var dragging := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if not dragging:
		for card_id in cards:
			var home: Vector3 = cards[card_id].get_meta("home")
			var low := camera.unproject_position(home + Vector3(-0.55, 0.85, 0))
			var high := camera.unproject_position(home + Vector3(0.55, -0.85, 0))
			if Rect2(low, high - low).has_point(mouse) and current != card_id:
				current = card_id
				hovered.emit(card_id)
	for card_id in cards:
		var card: Node3D = cards[card_id]
		var lifted: bool = card_id == current
		var home: Vector3 = card.get_meta("home")
		card.position = card.position.lerp(home + Vector3(0, 0, 0.8 if lifted else 0.0), delta * 10.0)
		card.scale = card.scale.lerp(Vector3.ONE * (1.12 if lifted else 1.0), delta * 10.0)
		if lifted and dragging:
			card.rotation.y += (mouse.x - last_mouse.x) * 0.012
		elif not lifted:
			card.rotation.y = lerp_angle(card.rotation.y, 0.0, delta * 6.0)
	last_mouse = mouse
