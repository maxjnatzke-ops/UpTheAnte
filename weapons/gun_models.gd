extends RefCounted
# Revolver (child 0) and shotgun (child 1). Both point along -Z.


static func build() -> Node3D:
	var root := Node3D.new()
	var steel := paint("#8f98a6", 0.9, 0.25)
	var blued := paint("#2b2f3a", 0.85, 0.3)
	var wood := paint("#5a2e17", 0.0, 0.45)
	var gold := paint("#d6a84f", 0.95, 0.2)

	var revolver := Node3D.new()
	tube(revolver, 0.022, 0.24, Vector3(0, 0.03, -0.12), steel)
	box(revolver, Vector3(0.014, 0.016, 0.22), Vector3(0, 0.058, -0.12), blued)
	box(revolver, Vector3(0.01, 0.025, 0.015), Vector3(0, 0.075, -0.22), gold)
	tube(revolver, 0.05, 0.1, Vector3(0, 0.012, 0.045), steel)
	for i in 6:
		var angle := TAU * i / 6.0
		tube(revolver, 0.012, 0.102, Vector3(cos(angle) * 0.04, 0.012 + sin(angle) * 0.04, 0.045), blued)
	box(revolver, Vector3(0.04, 0.05, 0.15), Vector3(0, -0.025, 0.06), blued)
	box(revolver, Vector3(0.045, 0.16, 0.065), Vector3(0, -0.11, 0.135), wood).rotation.x = -0.35
	box(revolver, Vector3(0.012, 0.014, 0.08), Vector3(0, -0.075, 0.055), gold)
	tube(revolver, 0.014, 0.05, Vector3(0, -0.11, 0.135), gold).rotation = Vector3(0, 0, PI / 2)
	root.add_child(revolver)

	var shotgun := Node3D.new()
	for x in [-0.024, 0.024]:
		tube(shotgun, 0.023, 0.46, Vector3(x, 0.03, -0.19), blued)
		tube(shotgun, 0.027, 0.025, Vector3(x, 0.03, -0.41), gold)
	box(shotgun, Vector3(0.07, 0.055, 0.1), Vector3(0, 0.016, 0.085), steel)
	tube(shotgun, 0.032, 0.17, Vector3(0, -0.018, -0.1), wood)
	box(shotgun, Vector3(0.045, 0.05, 0.1), Vector3(0, -0.008, 0.165), wood).rotation.x = -0.3
	box(shotgun, Vector3(0.06, 0.08, 0.22), Vector3(0, -0.05, 0.26), wood).rotation.x = -0.3
	box(shotgun, Vector3(0.074, 0.01, 0.07), Vector3(0, 0.046, 0.085), gold)
	shotgun.visible = false
	root.add_child(shotgun)
	return root


static func paint(color: String, metal: float, rough: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color)
	material.metallic = metal
	material.roughness = rough
	return material


static func place(parent: Node3D, mesh: Mesh, pos: Vector3, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	node.material_override = material
	parent.add_child(node)
	return node


static func box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return place(parent, mesh, pos, material)


static func tube(parent: Node3D, radius: float, length: float, pos: Vector3, material: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	var node := place(parent, mesh, pos, material)
	node.rotation.x = PI / 2
	return node
