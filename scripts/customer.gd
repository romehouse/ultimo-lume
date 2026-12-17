class_name Customer
extends Node3D
## Cliente stilizzato costruito con capsule, sfere e cilindri colorati.
## Arriva dalla porta, aspetta davanti al banco e se ne va felice o deluso.

const BODY_COLORS := [
	Color(0.85, 0.42, 0.37),
	Color(0.31, 0.56, 0.75),
	Color(0.55, 0.43, 0.77),
	Color(0.29, 0.64, 0.54),
	Color(0.83, 0.54, 0.27),
]
const HAT_COLORS := [
	Color(0.95, 0.84, 0.64),
	Color(0.14, 0.25, 0.29),
	Color(0.36, 0.23, 0.15),
	Color(0.91, 0.71, 0.36),
	Color(0.23, 0.42, 0.46),
]
const SKIN_COLORS := [
	Color(0.95, 0.79, 0.65),
	Color(0.79, 0.55, 0.39),
	Color(0.55, 0.35, 0.24),
	Color(0.96, 0.84, 0.73),
	Color(0.65, 0.42, 0.28),
]

var _body_mat: StandardMaterial3D
var _hat_mat: StandardMaterial3D
var _accent_mat: StandardMaterial3D
var _skin_mat: StandardMaterial3D
var _dark_mat: StandardMaterial3D

var _bubble: Label3D
var _walk_tween: Tween
var _exit_point: Vector3 = Vector3.ZERO


func _ready() -> void:
	scale = Vector3(0.92, 0.92, 0.92)
	_build_materials()
	_build_visuals()
	_apply_palette(0)


func start_visit(from: Vector3, to: Vector3, look_target: Vector3, variant: int) -> void:
	_exit_point = from
	global_position = from
	_apply_palette(variant)
	_look_at_flat(look_target)
	_set_bubble("Un Lume,\nper favore!", Color(1.0, 0.82, 0.48))
	_walk_tween = create_tween()
	_walk_tween.tween_property(self, "global_position", to, 1.35) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func leave_happy() -> void:
	_stop_walk_tween()
	_set_bubble("Grazie mille!", Color(0.73, 0.93, 0.48))
	var base_y: float = position.y
	var tw: Tween = create_tween()
	tw.tween_property(self, "position:y", base_y + 0.2, 0.15) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position:y", base_y, 0.2) \
		.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(_look_at_flat.bind(_exit_point))
	tw.tween_property(self, "global_position", _exit_point, 1.25) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "scale", Vector3.ZERO, 0.18) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(queue_free)


func leave_angry() -> void:
	_stop_walk_tween()
	_set_bubble("Uffa!", Color(1.0, 0.55, 0.48))
	var base_yaw: float = rotation.y
	var tw: Tween = create_tween()
	tw.tween_property(self, "rotation:y", base_yaw + 0.16, 0.07).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "rotation:y", base_yaw - 0.14, 0.1).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "rotation:y", base_yaw, 0.08).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(_look_at_flat.bind(_exit_point))
	tw.tween_property(self, "global_position", _exit_point, 0.95) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "scale", Vector3.ZERO, 0.16) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(queue_free)


func _stop_walk_tween() -> void:
	if _walk_tween != null and _walk_tween.is_running():
		_walk_tween.kill()


func _look_at_flat(point: Vector3) -> void:
	var target := Vector3(point.x, global_position.y, point.z)
	var direction: Vector3 = target - global_position
	if direction.length_squared() > 0.0001:
		look_at(target, Vector3.UP)


func _set_bubble(text: String, color: Color) -> void:
	if _bubble == null:
		return
	_bubble.text = text
	_bubble.modulate = color


func _build_materials() -> void:
	_body_mat = _make_mat(Color(0.85, 0.42, 0.37), 0.8, 0.0)
	_hat_mat = _make_mat(Color(0.95, 0.84, 0.64), 0.85, 0.0)
	_accent_mat = _make_mat(Color(0.9, 0.72, 0.38), 0.45, 0.35)
	_skin_mat = _make_mat(Color(0.95, 0.79, 0.65), 0.82, 0.0)
	_dark_mat = _make_mat(Color(0.1, 0.15, 0.17), 0.8, 0.0)


func _make_mat(color: Color, roughness: float, metallic: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material


func _apply_palette(variant: int) -> void:
	var count: int = BODY_COLORS.size()
	var index: int = absi(variant)
	var body_color: Color = BODY_COLORS[index % count]
	var hat_color: Color = HAT_COLORS[(index * 2 + 1) % HAT_COLORS.size()]
	var skin_color: Color = SKIN_COLORS[(index * 3 + 2) % SKIN_COLORS.size()]
	_body_mat.albedo_color = body_color
	_hat_mat.albedo_color = hat_color
	_skin_mat.albedo_color = skin_color


func _build_visuals() -> void:
	# Stivali
	for side in [-1.0, 1.0]:
		var boot := CapsuleMesh.new()
		boot.radius = 0.105
		boot.height = 0.3
		boot.radial_segments = 14
		boot.rings = 5
		_add_part(boot, _dark_mat, Vector3(side * 0.16, 0.16, -0.03), "Boot")

	# Corpo a capsula
	var body := CapsuleMesh.new()
	body.radius = 0.36
	body.height = 1.25
	body.radial_segments = 20
	body.rings = 6
	_add_part(body, _body_mat, Vector3(0.0, 0.88, 0.0), "Body")

	# Cintura e fibbia
	var belt := CylinderMesh.new()
	belt.top_radius = 0.376
	belt.bottom_radius = 0.376
	belt.height = 0.075
	belt.radial_segments = 24
	_add_part(belt, _dark_mat, Vector3(0.0, 0.9, 0.0), "Belt")

	var buckle := BoxMesh.new()
	buckle.size = Vector3(0.11, 0.09, 0.035)
	_add_part(buckle, _accent_mat, Vector3(0.0, 0.9, -0.374), "Buckle")

	# Collo e testa
	var collar := TorusMesh.new()
	collar.inner_radius = 0.17
	collar.outer_radius = 0.31
	collar.rings = 20
	collar.ring_segments = 8
	_add_part(collar, _hat_mat, Vector3(0.0, 1.49, 0.0), "Collar")

	var head := SphereMesh.new()
	head.radius = 0.235
	head.height = 0.47
	head.radial_segments = 24
	head.rings = 12
	_add_part(head, _skin_mat, Vector3(0.0, 1.72, 0.0), "Head")

	for side in [-1.0, 1.0]:
		var ear := SphereMesh.new()
		ear.radius = 0.05
		ear.height = 0.1
		ear.radial_segments = 12
		ear.rings = 6
		_add_part(ear, _skin_mat, Vector3(side * 0.235, 1.71, 0.0), "Ear")

		var eye := SphereMesh.new()
		eye.radius = 0.032
		eye.height = 0.064
		eye.radial_segments = 12
		eye.rings = 6
		_add_part(eye, _dark_mat, Vector3(side * 0.085, 1.755, -0.215), "Eye")

	# Cappello a cilindro
	var brim := CylinderMesh.new()
	brim.top_radius = 0.34
	brim.bottom_radius = 0.37
	brim.height = 0.05
	brim.radial_segments = 24
	_add_part(brim, _hat_mat, Vector3(0.0, 1.92, 0.0), "HatBrim")

	var crown := CylinderMesh.new()
	crown.top_radius = 0.21
	crown.bottom_radius = 0.25
	crown.height = 0.28
	crown.radial_segments = 24
	_add_part(crown, _hat_mat, Vector3(0.0, 2.075, 0.0), "HatCrown")

	var band := CylinderMesh.new()
	band.top_radius = 0.257
	band.bottom_radius = 0.257
	band.height = 0.06
	band.radial_segments = 24
	_add_part(band, _accent_mat, Vector3(0.0, 1.985, 0.0), "HatBand")

	# Fumetto di richiesta, sempre rivolto verso la camera
	_bubble = Label3D.new()
	_bubble.name = "Bubble"
	_bubble.position = Vector3(0.0, 2.42, 0.0)
	_bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_bubble.font_size = 46
	_bubble.pixel_size = 0.0036
	_bubble.outline_size = 9
	_bubble.outline_modulate = Color(0.05, 0.11, 0.13)
	_bubble.modulate = Color(1.0, 0.82, 0.48)
	_bubble.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bubble.text = "Un Lume,\nper favore!"
	add_child(_bubble)


func _add_part(mesh: PrimitiveMesh, material: Material, pos: Vector3, part_name: String) -> MeshInstance3D:
	mesh.material = material
	var part := MeshInstance3D.new()
	part.name = part_name
	part.mesh = mesh
	part.position = pos
	add_child(part)
	return part
