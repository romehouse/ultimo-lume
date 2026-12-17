class_name WorldKit
extends RefCounted
## Kit di costruzione della bottega: materiali condivisi e mesh primitive.
## Tutto ciò che si vede nella stanza nasce da BoxMesh, CylinderMesh, SphereMesh e TorusMesh.

var _mats: Dictionary = {}


func _init() -> void:
	_build_materials()


## Restituisce un materiale per chiave, così le mesh condividono lo stesso oggetto.
func mat(key: String) -> Material:
	var material: Material = _mats[key]
	return material


func box(parent: Node3D, size: Vector3, pos: Vector3, mat_key: String, rot_y: float = 0.0, node_name: String = "Box") -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _place(parent, mesh, mat_key, pos, Vector3(0.0, rot_y, 0.0), Vector3.ONE, node_name)


func cylinder(parent: Node3D, bottom_radius: float, height: float, pos: Vector3, mat_key: String, top_radius: float = -1.0, rot: Vector3 = Vector3.ZERO, segments: int = 20, node_name: String = "Cylinder") -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom_radius
	mesh.top_radius = bottom_radius if top_radius < 0.0 else top_radius
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 2
	return _place(parent, mesh, mat_key, pos, rot, Vector3.ONE, node_name)


func sphere(parent: Node3D, radius: float, pos: Vector3, mat_key: String, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, node_name: String = "Sphere", segments: int = 20) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = segments
	mesh.rings = maxi(segments / 2, 6)
	return _place(parent, mesh, mat_key, pos, rot, scl, node_name)


func torus(parent: Node3D, inner_radius: float, outer_radius: float, pos: Vector3, mat_key: String, rot: Vector3 = Vector3.ZERO, node_name: String = "Torus") -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner_radius
	mesh.outer_radius = outer_radius
	mesh.rings = 24
	mesh.ring_segments = 10
	return _place(parent, mesh, mat_key, pos, rot, Vector3.ONE, node_name)


## Corpo statico invisibile per far fermare il giocatore contro mobili e muri.
func collider(parent: Node3D, size: Vector3, pos: Vector3, rot_y: float = 0.0, node_name: String = "Collider") -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.rotation.y = rot_y
	var shape_node := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape_node.shape = box_shape
	body.add_child(shape_node)
	parent.add_child(body)
	return body


## Etichetta 3D in italiano, con contorno scuro per restare leggibile.
func label3d(parent: Node3D, text: String, pos: Vector3, font_size: int, color_hex: String, rot_y: float = 0.0, pixel_size: float = 0.004, outline_size: int = 8, node_name: String = "Label") -> Label3D:
	var label := Label3D.new()
	label.name = node_name
	label.text = text
	label.font_size = font_size
	label.pixel_size = pixel_size
	label.modulate = Color(color_hex)
	label.outline_modulate = Color(0.05, 0.11, 0.13)
	label.outline_size = outline_size
	label.position = pos
	label.rotation.y = rot_y
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.shaded = false
	label.double_sided = true
	parent.add_child(label)
	return label


## Anello luminoso che compare sopra la stazione più vicina al giocatore.
func focus_ring(station: Station, local_pos: Vector3) -> void:
	var ring: MeshInstance3D = torus(station, 0.16, 0.21, local_pos, "focus", Vector3.ZERO, "FocusRing")
	ring.visible = false


## Lanterna di brass e vetro luminoso, costruita con cilindri, sfere e un toro.
func add_lantern(parent: Node3D, pos: Vector3, factor: float = 1.0, with_light: bool = false) -> Node3D:
	var root := Node3D.new()
	root.name = "Lantern"
	root.position = pos
	root.scale = Vector3.ONE * factor
	parent.add_child(root)

	cylinder(root, 0.105, 0.045, Vector3(0.0, 0.0225, 0.0), "brass", 0.115, Vector3.ZERO, 16, "LanternBase")
	cylinder(root, 0.075, 0.16, Vector3(0.0, 0.165, 0.0), "glow_warm", 0.085, Vector3.ZERO, 16, "LanternGlass")
	cylinder(root, 0.11, 0.035, Vector3(0.0, 0.265, 0.0), "brass", 0.1, Vector3.ZERO, 16, "LanternCollar")
	cylinder(root, 0.115, 0.11, Vector3(0.0, 0.335, 0.0), "brass", 0.0, Vector3.ZERO, 16, "LanternRoof")
	sphere(root, 0.025, Vector3(0.0, 0.4, 0.0), "brass", Vector3.ZERO, Vector3.ONE, "LanternKnob", 12)
	torus(root, 0.07, 0.095, Vector3(0.0, 0.47, 0.0), "brass", Vector3(PI * 0.5, 0.0, 0.0), "LanternHandle")

	if with_light:
		var light := OmniLight3D.new()
		light.name = "LanternLight"
		light.position = Vector3(0.0, 0.2, 0.0)
		light.light_color = Color(1.0, 0.76, 0.45)
		light.light_energy = 0.7
		light.omni_range = 2.1
		light.omni_attenuation = 1.2
		light.shadow_enabled = false
		root.add_child(light)
	return root


## Grappolo di cristalli azzurri su un vassoio di legno.
func add_crystal_cluster(parent: Node3D, pos: Vector3, factor: float = 1.0) -> Node3D:
	var root := Node3D.new()
	root.name = "CrystalCluster"
	root.position = pos
	root.scale = Vector3.ONE * factor
	parent.add_child(root)

	cylinder(root, 0.25, 0.035, Vector3(0.0, 0.0175, 0.0), "wood_dark", 0.23, Vector3.ZERO, 20, "CrystalTray")
	cylinder(root, 0.1, 0.4, Vector3(0.0, 0.235, 0.0), "crystal", 0.0, Vector3(0.0, 0.0, 0.06), 6, "CrystalMain")
	cylinder(root, 0.075, 0.27, Vector3(-0.14, 0.17, -0.04), "crystal", 0.0, Vector3(0.0, 0.0, 0.28), 6, "CrystalLeft")
	cylinder(root, 0.07, 0.23, Vector3(0.15, 0.15, 0.03), "crystal_dark", 0.0, Vector3(0.0, 0.0, -0.32), 6, "CrystalRight")
	cylinder(root, 0.05, 0.16, Vector3(0.02, 0.115, 0.13), "crystal", 0.0, Vector3(-0.25, 0.0, 0.0), 6, "CrystalFront")
	return root


## Boccetta di essenza luminescente con tappo di sughero.
func add_essence_bottle(parent: Node3D, pos: Vector3, factor: float = 1.0) -> Node3D:
	var root := Node3D.new()
	root.name = "EssenceBottle"
	root.position = pos
	root.scale = Vector3.ONE * factor
	parent.add_child(root)

	cylinder(root, 0.07, 0.2, Vector3(0.0, 0.1, 0.0), "essence", 0.065, Vector3.ZERO, 14, "BottleBody")
	cylinder(root, 0.028, 0.1, Vector3(0.0, 0.25, 0.0), "essence", 0.025, Vector3.ZERO, 12, "BottleNeck")
	cylinder(root, 0.032, 0.035, Vector3(0.0, 0.3175, 0.0), "tape", 0.032, Vector3.ZERO, 12, "BottleCork")
	return root


## Pacchetto regalo: scatola di cartone con nastro adesivo e fettuccia.
func add_parcel(parent: Node3D, pos: Vector3, size: Vector3, rot_y: float = 0.0) -> Node3D:
	var root := Node3D.new()
	root.name = "Parcel"
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)

	box(root, size, Vector3(0.0, size.y * 0.5, 0.0), "cardboard", 0.0, "ParcelBox")
	box(root, Vector3(size.x + 0.012, size.y + 0.01, 0.07), Vector3(0.0, size.y * 0.5, 0.0), "tape", 0.0, "ParcelTape")
	box(root, Vector3(0.055, size.y + 0.018, size.z + 0.014), Vector3(0.0, size.y * 0.5, 0.0), "ribbon", 0.0, "ParcelRibbon")
	return root


## Scatola aperta con un Lume acceso dentro.
func add_open_box_with_lantern(parent: Node3D, pos: Vector3, rot_y: float = 0.0) -> Node3D:
	var root := Node3D.new()
	root.name = "OpenParcel"
	root.position = pos
	root.rotation.y = rot_y
	parent.add_child(root)

	var w: float = 0.48
	var d: float = 0.44
	var wall_h: float = 0.28
	box(root, Vector3(w, 0.035, d), Vector3(0.0, 0.0175, 0.0), "cardboard_dark", 0.0, "OpenBoxBottom")
	box(root, Vector3(w, wall_h, 0.03), Vector3(0.0, 0.035 + wall_h * 0.5, d * 0.5 - 0.015), "cardboard", 0.0, "OpenBoxFront")
	box(root, Vector3(w, wall_h, 0.03), Vector3(0.0, 0.035 + wall_h * 0.5, -d * 0.5 + 0.015), "cardboard", 0.0, "OpenBoxBack")
	box(root, Vector3(0.03, wall_h, d), Vector3(w * 0.5 - 0.015, 0.035 + wall_h * 0.5, 0.0), "cardboard", 0.0, "OpenBoxRight")
	box(root, Vector3(0.03, wall_h, d), Vector3(-w * 0.5 + 0.015, 0.035 + wall_h * 0.5, 0.0), "cardboard", 0.0, "OpenBoxLeft")
	add_lantern(root, Vector3(0.0, 0.05, 0.0), 0.72, true)
	return root


## Lampada a sospensione con cordone, paralume, bulbo e luce omnidirezionale.
func add_pendant(parent: Node3D, xz: Vector2, drop: float, energy: float, light_range: float, color: Color, shadows: bool) -> OmniLight3D:
	var x: float = xz.x
	var z: float = xz.y
	var light_y: float = 3.6 - drop
	var shade_top: float = light_y + 0.35
	var cord_len: float = maxf(3.6 - shade_top, 0.05)
	cylinder(parent, 0.018, cord_len, Vector3(x, shade_top + cord_len * 0.5, z), "brass_dark", 0.018, Vector3.ZERO, 8, "PendantCord")
	cylinder(parent, 0.36, 0.26, Vector3(x, light_y + 0.22, z), "teal_accent", 0.09, Vector3.ZERO, 24, "PendantShade")
	cylinder(parent, 0.075, 0.08, Vector3(x, shade_top, z), "brass_dark", 0.06, Vector3.ZERO, 16, "PendantCap")
	sphere(parent, 0.1, Vector3(x, light_y, z), "glow_warm", Vector3.ZERO, Vector3.ONE, "PendantBulb", 16)

	var light := OmniLight3D.new()
	light.name = "PendantLight"
	light.position = Vector3(x, light_y - 0.04, z)
	light.light_color = color
	light.light_energy = energy
	light.omni_range = light_range
	light.omni_attenuation = 1.1
	light.light_specular = 0.35
	light.shadow_enabled = shadows
	parent.add_child(light)
	return light


## Pianta da interno in vaso di terracotta, tutta a base di sfere e cilindri.
func add_potted_plant(parent: Node3D, pos: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "Plant"
	root.position = pos
	parent.add_child(root)

	cylinder(root, 0.22, 0.42, Vector3(0.0, 0.21, 0.0), "terracotta", 0.29, Vector3.ZERO, 20, "Pot")
	cylinder(root, 0.305, 0.06, Vector3(0.0, 0.42, 0.0), "terracotta", 0.31, Vector3.ZERO, 20, "PotRim")
	cylinder(root, 0.25, 0.03, Vector3(0.0, 0.46, 0.0), "wood_dark", 0.25, Vector3.ZERO, 20, "Soil")
	cylinder(root, 0.035, 0.55, Vector3(0.0, 0.72, 0.0), "wood_mid", 0.028, Vector3.ZERO, 10, "Trunk")
	sphere(root, 0.2, Vector3(0.0, 1.22, 0.0), "leaf", Vector3.ZERO, Vector3(0.55, 1.8, 0.34), "LeafCenter", 16)
	sphere(root, 0.19, Vector3(-0.19, 1.08, 0.03), "leaf_dark", Vector3(0.0, 0.0, 0.6), Vector3(0.42, 1.6, 0.3), "LeafLeft", 16)
	sphere(root, 0.19, Vector3(0.2, 1.1, -0.02), "leaf", Vector3(0.0, 0.0, -0.55), Vector3(0.42, 1.55, 0.3), "LeafRight", 16)
	sphere(root, 0.18, Vector3(0.02, 1.04, 0.2), "leaf_dark", Vector3(0.55, 0.0, 0.0), Vector3(0.4, 1.5, 0.3), "LeafFront", 16)
	sphere(root, 0.18, Vector3(-0.02, 1.06, -0.2), "leaf", Vector3(-0.55, 0.0, 0.1), Vector3(0.4, 1.5, 0.3), "LeafBack", 16)
	return root


func _place(parent: Node3D, mesh: PrimitiveMesh, mat_key: String, pos: Vector3, rot: Vector3, scl: Vector3, node_name: String) -> MeshInstance3D:
	mesh.material = mat(mat_key)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.rotation = rot
	mesh_instance.scale = scl
	parent.add_child(mesh_instance)
	return mesh_instance


func _add_mat(key: String, color: Color, roughness: float, metallic: float = 0.0, emission: Color = Color(0.0, 0.0, 0.0), emission_energy: float = 0.0) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	_mats[key] = material


func _build_materials() -> void:
	_add_mat("floor_a", Color(0.33, 0.235, 0.18), 0.84)
	_add_mat("floor_b", Color(0.38, 0.275, 0.205), 0.84)
	_add_mat("wall", Color(0.145, 0.27, 0.29), 0.95)
	_add_mat("ceiling", Color(0.11, 0.2, 0.22), 0.95)
	_add_mat("wood_dark", Color(0.28, 0.18, 0.12), 0.8)
	_add_mat("wood_mid", Color(0.36, 0.23, 0.15), 0.78)
	_add_mat("wood_light", Color(0.54, 0.36, 0.22), 0.72)
	_add_mat("wood_top", Color(0.6, 0.415, 0.26), 0.68)
	_add_mat("trim_cream", Color(0.88, 0.78, 0.63), 0.8)
	_add_mat("brass", Color(0.85, 0.65, 0.29), 0.32, 0.75)
	_add_mat("brass_dark", Color(0.52, 0.39, 0.2), 0.45, 0.6)
	_add_mat("teal_accent", Color(0.17, 0.4, 0.43), 0.7)
	_add_mat("teal_deep", Color(0.1, 0.24, 0.27), 0.8)
	_add_mat("chalkboard", Color(0.07, 0.2, 0.18), 0.95)
	_add_mat("pegboard", Color(0.24, 0.35, 0.35), 0.9)
	_add_mat("metal", Color(0.37, 0.43, 0.45), 0.45, 0.65)
	_add_mat("cardboard", Color(0.69, 0.5, 0.31), 0.92)
	_add_mat("cardboard_dark", Color(0.52, 0.37, 0.21), 0.92)
	_add_mat("tape", Color(0.86, 0.74, 0.5), 0.55)
	_add_mat("ribbon", Color(0.82, 0.37, 0.29), 0.6)
	_add_mat("crystal", Color(0.44, 0.84, 0.87), 0.22, 0.0, Color(0.3, 0.82, 0.88), 1.2)
	_add_mat("crystal_dark", Color(0.2, 0.54, 0.59), 0.3, 0.0, Color(0.18, 0.56, 0.62), 0.35)
	_add_mat("essence", Color(0.68, 0.9, 0.39), 0.28, 0.0, Color(0.58, 0.85, 0.3), 0.85)
	_add_mat("glow_warm", Color(1.0, 0.82, 0.5), 0.35, 0.0, Color(1.0, 0.74, 0.36), 2.4)
	_add_mat("glow_soft", Color(1.0, 0.9, 0.72), 0.4, 0.0, Color(1.0, 0.82, 0.54), 1.4)
	_add_mat("leaf", Color(0.3, 0.54, 0.34), 0.85)
	_add_mat("leaf_dark", Color(0.19, 0.4, 0.26), 0.85)
	_add_mat("terracotta", Color(0.69, 0.36, 0.25), 0.88)
	_add_mat("rug", Color(0.1, 0.26, 0.29), 0.98)
	_add_mat("rug_gold", Color(0.79, 0.6, 0.31), 0.9)
	_add_mat("focus", Color(1.0, 0.74, 0.34), 0.4, 0.2, Color(1.0, 0.68, 0.28), 0.9)
