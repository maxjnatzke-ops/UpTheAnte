extends Area3D

@export var card_id: String = "strength"
@export var display_name: String = "STRENGTH"

var base_height: float = 0.0
var elapsed: float = 0.0


const CATALOG = preload("res://arcana_catalog.gd")

func add_face(texture: Texture2D, color: Color, size: Vector2, z: float, flipped: bool) -> void:
	var quad := QuadMesh.new()
	quad.size = size
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_texture = texture
	material.albedo_color = color
	var face := MeshInstance3D.new()
	face.mesh = quad
	face.material_override = material
	face.position.z = z
	face.rotation.y = PI if flipped else 0.0
	add_child(face)


func build_card() -> void:
	var texture: Texture2D = CATALOG.texture_for(card_id)
	var height := 1.2
	var width := height * texture.get_width() / texture.get_height()
	var body := BoxMesh.new()
	body.size = Vector3(width + 0.06, height + 0.06, 0.03)
	var paper := StandardMaterial3D.new()
	var card_data: Dictionary = CATALOG.CARDS.get(card_id, CATALOG.CARDS.strength)
	paper.albedo_color = CATALOG.rarity_color(String(card_data.rarity)).lerp(Color("#efe4c8"), 0.72)
	$CardVisual.mesh = body
	$CardVisual.material_override = paper
	add_face(texture, Color.WHITE, Vector2(width, height), 0.017, false)
	# Card back: burgundy with a brass centre panel.
	add_face(null, Color("#5a1424"), Vector2(width, height), -0.017, true)
	add_face(null, Color("#a98243"), Vector2(width, height) * 0.7, -0.019, true)


func _ready() -> void:
	build_card()
	base_height = position.y
	body_entered.connect(_on_body_entered)

	var title := Label3D.new()
	var card_data: Dictionary = CATALOG.CARDS.get(card_id, {"name": display_name})
	title.text = String(card_data.get("name", display_name))
	title.position = Vector3(0, 0.8, 0)
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	title.font_size = 32
	title.pixel_size = 0.004
	title.modulate = Color("#f4d18a")
	title.outline_size = 6
	add_child(title)


func _process(delta: float) -> void:
	elapsed += delta
	rotation.y = sin(elapsed * 0.9) * 0.9
	position.y = base_height + sin(elapsed * 2.0) * 0.12


func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	var manager := get_tree().get_first_node_in_group("run_manager")
	if manager != null:
		manager.call("collect_arcana", card_id)
	queue_free()
