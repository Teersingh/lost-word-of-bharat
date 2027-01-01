@tool
extends RefCounted
class_name CharacterArt

# Original, self-contained stylized 3D character construction for the first production pass.
# Character parts are separate nodes so the gameplay scripts can animate the silhouette.

static func _fabric(material: StandardMaterial3D, texture_path: String, uv_scale: Vector3 = Vector3(2.0, 2.0, 1.0)) -> StandardMaterial3D:
	var texture := load(texture_path) as Texture2D
	if texture:
		material.albedo_texture = texture
		material.uv1_scale = uv_scale
	return material

static func _mat(color: Color, roughness: float = 0.78, metallic: float = 0.0, glow: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = glow
	return m

static func _add_mesh(parent: Node3D, node_name: String, mesh: Mesh, material: Material, pos: Vector3, scale: Vector3 = Vector3.ONE, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = material
	instance.position = pos
	instance.scale = scale
	instance.rotation_degrees = rot_deg
	parent.add_child(instance)
	return instance

static func _sphere(parent: Node3D, node_name: String, pos: Vector3, scale: Vector3, material: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 24
	mesh.rings = 16
	return _add_mesh(parent, node_name, mesh, material, pos, scale)

static func _capsule(parent: Node3D, node_name: String, pos: Vector3, radius: float, height: float, material: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	mesh.rings = 8
	return _add_mesh(parent, node_name, mesh, material, pos, Vector3.ONE, rot_deg)

static func _cylinder(parent: Node3D, node_name: String, pos: Vector3, top_radius: float, bottom_radius: float, height: float, material: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = 20
	return _add_mesh(parent, node_name, mesh, material, pos, Vector3.ONE, rot_deg)

static func _box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, material: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add_mesh(parent, node_name, mesh, material, pos, Vector3.ONE, rot_deg)

static func build_aarav(parent: Node3D) -> Dictionary:
	var skin := _mat(Color("#c98555"), 0.82)
	var skin_light := _mat(Color("#e2a16f"), 0.82)
	var hair := _mat(Color("#242333"), 0.88)
	var hair_light := _mat(Color("#383047"), 0.84)
	var teal := _fabric(_mat(Color("#167d78"), 0.75), "res://assets/textures/cloth_weave.png", Vector3(2.8, 2.8, 1.0))
	var teal_light := _fabric(_mat(Color("#269b91"), 0.7), "res://assets/textures/cloth_weave.png", Vector3(2.4, 2.4, 1.0))
	var teal_dark := _fabric(_mat(Color("#105b5c"), 0.82), "res://assets/textures/cloth_weave.png", Vector3(2.6, 2.6, 1.0))
	var gold := _mat(Color("#e9b956"), 0.38, 0.62)
	var gold_light := _mat(Color("#ffdb83"), 0.34, 0.45)
	var saffron := _fabric(_mat(Color("#f29a45"), 0.72), "res://assets/textures/cloth_weave.png", Vector3(2.0, 2.0, 1.0))
	var saffron_light := _fabric(_mat(Color("#ffc36b"), 0.65), "res://assets/textures/cloth_weave.png", Vector3(2.0, 2.0, 1.0))
	var leather := _fabric(_mat(Color("#754a36"), 0.92), "res://assets/textures/leather_grain.png", Vector3(3.0, 3.0, 1.0))
	var cream := _mat(Color("#f4e8cf"), 0.78)
	var pants := _mat(Color("#315b63"), 0.84)
	var boot := _mat(Color("#4d3b39"), 0.78)
	var white := _mat(Color("#fff7e8"), 0.3)
	var iris := _mat(Color("#5a3828"), 0.35)
	var pupil := _mat(Color("#171722"), 0.25)
	var blush := _mat(Color("#ce795e"), 0.85)
	var gem := _mat(Color("#8ce8a2"), 0.3, 0.18, 1.5)

	var root := Node3D.new()
	root.name = "AaravVisual"
	parent.add_child(root)
	var bob := Node3D.new()
	bob.name = "BodyBob"
	root.add_child(bob)

	# Backpack sits behind the shoulders; the warm straps make the silhouette readable.
	_box(bob, "ExplorerPack", Vector3(0.0, 1.16, 0.34), Vector3(0.48, 0.53, 0.25), leather, Vector3(0, 0, 0))
	_sphere(bob, "PackRoll", Vector3(0.0, 1.44, 0.38), Vector3(0.34, 0.15, 0.18), saffron)
	_box(bob, "PackBadge", Vector3(0.0, 1.18, 0.475), Vector3(0.16, 0.16, 0.035), gold, Vector3(0, 0, 45))

	# Legs: separate pivots allow a clear walk/run cycle.
	var left_leg := Node3D.new()
	left_leg.name = "LeftLegPivot"
	left_leg.position = Vector3(-0.17, 0.69, 0.0)
	bob.add_child(left_leg)
	var right_leg := Node3D.new()
	right_leg.name = "RightLegPivot"
	right_leg.position = Vector3(0.17, 0.69, 0.0)
	bob.add_child(right_leg)
	for leg in [left_leg, right_leg]:
		_capsule(leg, "Trousers", Vector3(0, -0.20, 0), 0.145, 0.53, pants)
		_sphere(leg, "KneeGuard", Vector3(0, -0.08, -0.105), Vector3(0.15, 0.12, 0.055), teal_dark)
		_capsule(leg, "LowerLeg", Vector3(0, -0.43, 0), 0.115, 0.34, teal_dark)
		_box(leg, "Boot", Vector3(0, -0.62, -0.075), Vector3(0.27, 0.19, 0.39), boot)
		_box(leg, "BootSole", Vector3(0, -0.715, -0.08), Vector3(0.28, 0.045, 0.40), gold)
		_box(leg, "BootCuff", Vector3(0, -0.43, -0.015), Vector3(0.25, 0.10, 0.22), leather)

	# Torso and tunic, with a shaped hem and woven-looking trim.
	_capsule(bob, "Neck", Vector3(0, 1.48, 0), 0.12, 0.25, skin)
	_cylinder(bob, "TunicBody", Vector3(0, 1.08, 0), 0.265, 0.365, 0.70, teal)
	_cylinder(bob, "TunicHem", Vector3(0, 0.75, 0), 0.37, 0.395, 0.13, teal_dark)
	_cylinder(bob, "HemGoldThread", Vector3(0, 0.79, 0), 0.376, 0.388, 0.035, gold)
	_cylinder(bob, "WaistSash", Vector3(0, 0.83, 0), 0.36, 0.36, 0.12, saffron)
	_box(bob, "ChestPanel", Vector3(0, 1.13, -0.282), Vector3(0.30, 0.40, 0.035), teal_light)
	_box(bob, "ChestEmbroidery", Vector3(0, 1.13, -0.307), Vector3(0.035, 0.28, 0.018), gold)
	_box(bob, "DiagonalSash", Vector3(-0.105, 1.11, -0.309), Vector3(0.105, 0.67, 0.055), saffron, Vector3(0, 0, -17))
	_box(bob, "SashEdge", Vector3(-0.14, 1.11, -0.342), Vector3(0.018, 0.64, 0.018), gold_light, Vector3(0, 0, -17))
	_box(bob, "ShoulderStrap", Vector3(0.27, 1.14, 0.0), Vector3(0.095, 0.74, 0.08), leather, Vector3(0, 0, 13))
	_sphere(bob, "BeltBuckle", Vector3(0, 0.84, -0.36), Vector3(0.12, 0.12, 0.045), gold)
	_sphere(bob, "BuckleGem", Vector3(0, 0.84, -0.404), Vector3(0.052, 0.07, 0.025), gem)

	# Arms with elbow and hand details.
	var left_arm := Node3D.new()
	left_arm.name = "LeftArmPivot"
	left_arm.position = Vector3(-0.34, 1.31, 0.0)
	bob.add_child(left_arm)
	var right_arm := Node3D.new()
	right_arm.name = "RightArmPivot"
	right_arm.position = Vector3(0.34, 1.31, 0.0)
	bob.add_child(right_arm)
	for arm in [left_arm, right_arm]:
		_capsule(arm, "UpperSleeve", Vector3(0, -0.20, 0), 0.145, 0.48, teal)
		_sphere(arm, "Elbow", Vector3(0, -0.42, 0), Vector3(0.12, 0.12, 0.12), skin)
		_capsule(arm, "Forearm", Vector3(0, -0.62, 0), 0.105, 0.40, skin_light)
		_cylinder(arm, "WristWrap", Vector3(0, -0.78, 0), 0.115, 0.12, 0.10, gold)
		_sphere(arm, "Hand", Vector3(0, -0.88, -0.01), Vector3(0.15, 0.14, 0.13), skin)
		_capsule(arm, "FingerDetail", Vector3(0, -0.96, -0.07), 0.035, 0.11, skin)
	    _box(arm, "SleeveTrim", Vector3(0, -0.39, -0.005), Vector3(0.255, 0.075, 0.22), saffron)

	# Scarf collar and a pair of tails that sway while running.
	_cylinder(bob, "ScarfCollar", Vector3(0, 1.46, 0), 0.19, 0.19, 0.12, saffron)
	var scarf_tail := Node3D.new()
	scarf_tail.name = "ScarfTailPivot"
	scarf_tail.position = Vector3(-0.20, 1.40, 0.16)
	bob.add_child(scarf_tail)
	_box(scarf_tail, "ScarfTail", Vector3(-0.02, -0.24, 0.12), Vector3(0.18, 0.58, 0.075), saffron, Vector3(0, 0, -13))
	_box(scarf_tail, "ScarfTailTip", Vector3(-0.02, -0.51, 0.13), Vector3(0.18, 0.10, 0.078), gold_light, Vector3(0, 0, -13))
	_box(bob, "ShoulderCloth", Vector3(0.26, 1.43, 0.10), Vector3(0.25, 0.14, 0.24), saffron)

	# Head pivot and expressive face. The character faces local -Z.
	var head := Node3D.new()
	head.name = "HeadPivot"
	head.position = Vector3(0, 1.70, -0.005)
	bob.add_child(head)
	_sphere(head, "Face", Vector3(0, 0, 0), Vector3(0.72, 0.82, 0.64), skin_light)
	_sphere(head, "LeftEar", Vector3(-0.355, -0.015, 0.0), Vector3(0.19, 0.24, 0.16), skin)
	_sphere(head, "RightEar", Vector3(0.355, -0.015, 0.0), Vector3(0.19, 0.24, 0.16), skin)
	_sphere(head, "LeftEarInner", Vector3(-0.36, -0.01, -0.103), Vector3(0.085, 0.13, 0.045), blush)
	_sphere(head, "RightEarInner", Vector3(0.36, -0.01, -0.103), Vector3(0.085, 0.13, 0.045), blush)
	# Eyes: warm whites, dark pupils and small catchlights.
	for side in [-1.0, 1.0]:
		_sphere(head, "EyeWhite", Vector3(side * 0.145, 0.055, -0.281), Vector3(0.145, 0.17, 0.075), white)
		_sphere(head, "Iris", Vector3(side * 0.145, 0.035, -0.345), Vector3(0.075, 0.105, 0.035), iris)
		_sphere(head, "Pupil", Vector3(side * 0.145, 0.035, -0.372), Vector3(0.036, 0.065, 0.022), pupil)
		_sphere(head, "EyeSparkle", Vector3(side * 0.125, 0.073, -0.391), Vector3(0.025, 0.03, 0.014), white)
		_capsule(head, "Eyebrow", Vector3(side * 0.145, 0.205, -0.286), 0.028, 0.16, hair, Vector3(0, 0, side * -8.0))
	_sphere(head, "Nose", Vector3(0, -0.065, -0.335), Vector3(0.075, 0.065, 0.06), skin)
	_capsule(head, "Smile", Vector3(0, -0.19, -0.305), 0.018, 0.105, blush, Vector3(0, 0, 90))
	_sphere(head, "LeftCheek", Vector3(-0.235, -0.12, -0.235), Vector3(0.12, 0.065, 0.035), blush)
	_sphere(head, "RightCheek", Vector3(0.235, -0.12, -0.235), Vector3(0.12, 0.065, 0.035), blush)
	# Hair cap, swept fringe and side locks.
	_sphere(head, "HairCap", Vector3(0, 0.265, 0.025), Vector3(0.79, 0.47, 0.73), hair)
	_sphere(head, "HairFringeLeft", Vector3(-0.19, 0.19, -0.255), Vector3(0.34, 0.20, 0.20), hair_light)
	_sphere(head, "HairFringeCenter", Vector3(0.015, 0.16, -0.29), Vector3(0.34, 0.19, 0.16), hair)
	_sphere(head, "HairFringeRight", Vector3(0.22, 0.20, -0.23), Vector3(0.29, 0.17, 0.18), hair_light)
	_sphere(head, "SideLockLeft", Vector3(-0.31, -0.16, 0.01), Vector3(0.16, 0.24, 0.17), hair)
	_sphere(head, "SideLockRight", Vector3(0.31, -0.16, 0.01), Vector3(0.16, 0.24, 0.17), hair)
	_sphere(head, "TopHairTuft", Vector3(0.10, 0.46, 0.04), Vector3(0.18, 0.22, 0.18), hair_light)
	_sphere(head, "HairClip", Vector3(-0.23, 0.32, -0.25), Vector3(0.075, 0.055, 0.025), gold)

	# Seed pendant: signature story symbol.
	_capsule(bob, "PendantCord", Vector3(0, 1.30, -0.33), 0.018, 0.35, gold)
	_sphere(bob, "SeedPendant", Vector3(0, 1.19, -0.37), Vector3(0.115, 0.16, 0.07), gold)
	_sphere(bob, "SeedCore", Vector3(0, 1.20, -0.432), Vector3(0.065, 0.11, 0.035), gem)

	# Soft shadow disk gives a clearer contact point on bright mobile screens.
	var shadow_mat := _mat(Color(0.035, 0.07, 0.06, 0.28), 1.0)
	shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_sphere(root, "FootShadow", Vector3(0, 0.018, 0), Vector3(0.62, 0.035, 0.48), shadow_mat)

	return {
		"root": root,
		"bob": bob,
		"left_arm": left_arm,
		"right_arm": right_arm,
		"left_leg": left_leg,
		"right_leg": right_leg,
		"head": head,
		"scarf": scarf_tail
	}

static func build_kiri(parent: Node3D) -> Dictionary:
	var body_mat := _mat(Color("#72dce0"), 0.42, 0.05, 0.7)
	var body_light := _mat(Color("#a4f4e9"), 0.38, 0.0, 0.35)
	var deep_teal := _mat(Color("#258c9d"), 0.5, 0.0, 0.3)
	var gold := _mat(Color("#f3c66b"), 0.4, 0.4, 0.5)
	var gold_light := _mat(Color("#ffe6a0"), 0.35, 0.25, 0.7)
	var white := _mat(Color("#ffffff"), 0.25)
	var pupil := _mat(Color("#203342"), 0.24)
	var nose := _mat(Color("#f1a0a0"), 0.38)
	var blush := _mat(Color("#b2f6e7"), 0.4, 0.0, 0.4)

	var root := Node3D.new()
	root.name = "KiriVisual"
	parent.add_child(root)
	var bob := Node3D.new()
	bob.name = "FloatBob"
	root.add_child(bob)

	# Main spirit body: a soft fox/leaf silhouette, not a simple sphere.
	_sphere(bob, "SpiritBody", Vector3(0, 0, 0), Vector3(0.78, 0.72, 0.72), body_mat)
	_sphere(bob, "ChestGlow", Vector3(0, -0.12, -0.245), Vector3(0.43, 0.34, 0.09), body_light)
	_sphere(bob, "Muzzle", Vector3(0, -0.10, -0.34), Vector3(0.30, 0.22, 0.18), body_light)
	_sphere(bob, "Nose", Vector3(0, -0.035, -0.49), Vector3(0.085, 0.065, 0.05), nose)
	_capsule(bob, "TinySmile", Vector3(0, -0.19, -0.49), 0.014, 0.075, deep_teal, Vector3(0, 0, 90))
	for side in [-1.0, 1.0]:
		_sphere(bob, "EyeWhite", Vector3(side * 0.16, 0.09, -0.315), Vector3(0.105, 0.13, 0.055), white)
		_sphere(bob, "EyePupil", Vector3(side * 0.16, 0.075, -0.363), Vector3(0.052, 0.075, 0.028), pupil)
		_sphere(bob, "EyeGlint", Vector3(side * 0.18, 0.115, -0.385), Vector3(0.025, 0.03, 0.015), white)
		_sphere(bob, "SpiritCheek", Vector3(side * 0.27, -0.105, -0.29), Vector3(0.09, 0.055, 0.025), blush)

	# Leaf ears: tapered, angled, with a lighter inset.
	for side in [-1.0, 1.0]:
		_cylinder(bob, "LeafEar", Vector3(side * 0.245, 0.38, 0.01), 0.018, 0.13, 0.55, body_mat, Vector3(0, 0, side * -13.0))
		_sphere(bob, "EarInner", Vector3(side * 0.245, 0.38, -0.045), Vector3(0.10, 0.18, 0.035), body_light)
		_sphere(bob, "EarTipGlow", Vector3(side * 0.31, 0.62, 0.0), Vector3(0.055, 0.085, 0.055), gold_light)

	# Three trailing leaf-plumes form the spirit's signature tail.
	var tail_left := Node3D.new()
	tail_left.name = "TailLeft"
	tail_left.position = Vector3(-0.18, -0.06, 0.23)
	bob.add_child(tail_left)
	_sphere(tail_left, "LeafPlume", Vector3(-0.20, -0.02, 0.22), Vector3(0.27, 0.20, 0.64), deep_teal)
	_sphere(tail_left, "LeafTip", Vector3(-0.23, 0.00, 0.49), Vector3(0.16, 0.12, 0.22), gold)
	var tail_center := Node3D.new()
	tail_center.name = "TailCenter"
	tail_center.position = Vector3(0, -0.13, 0.28)
	bob.add_child(tail_center)
	_sphere(tail_center, "LeafPlume", Vector3(0, 0, 0.29), Vector3(0.24, 0.22, 0.72), body_light)
	_sphere(tail_center, "LeafTip", Vector3(0, 0, 0.58), Vector3(0.13, 0.13, 0.22), gold_light)
	var tail_right := Node3D.new()
	tail_right.name = "TailRight"
	tail_right.position = Vector3(0.18, -0.06, 0.23)
	bob.add_child(tail_right)
	_sphere(tail_right, "LeafPlume", Vector3(0.20, -0.02, 0.22), Vector3(0.27, 0.20, 0.64), deep_teal)
	_sphere(tail_right, "LeafTip", Vector3(0.23, 0.00, 0.49), Vector3(0.16, 0.12, 0.22), gold)

	# Floating seed crest and a subtle halo.
	_sphere(bob, "ForeheadLeaf", Vector3(0, 0.36, -0.30), Vector3(0.12, 0.19, 0.055), gold_light)
	_sphere(bob, "ForeheadGem", Vector3(0, 0.37, -0.35), Vector3(0.055, 0.08, 0.03), _mat(Color("#e6ffae"), 0.25, 0.15, 2.0))
	var halo := TorusMesh.new()
	halo.inner_radius = 0.42
	halo.outer_radius = 0.47
	halo.rings = 32
	halo.ring_segments = 8
	_add_mesh(bob, "SpiritHalo", halo, gold, Vector3(0, 0.55, 0.0), Vector3(1.0, 0.32, 1.0), Vector3(68, 0, 0))
	for i in range(4):
		var angle := TAU * float(i) / 4.0
		_sphere(bob, "OrbitSpark", Vector3(cos(angle) * 0.58, 0.12 + sin(angle * 2.0) * 0.12, sin(angle) * 0.48), Vector3(0.055, 0.055, 0.055), gold_light)

	return {"root": root, "bob": bob, "tail_left": tail_left, "tail_center": tail_center, "tail_right": tail_right}
