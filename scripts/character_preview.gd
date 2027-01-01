@tool
extends Node3D

@export_enum("Aarav", "Kiri") var character_kind := "Aarav":
	set(value):
		character_kind = value
		if Engine.is_editor_hint() and is_inside_tree():
			_rebuild()

var built_visual: Node3D

func _ready() -> void:
	_rebuild()
	if Engine.is_editor_hint():
		_create_preview_stage()

func _rebuild() -> void:
	if is_instance_valid(built_visual):
		built_visual.queue_free()
		built_visual = null
	if character_kind == "Kiri":
		var parts := CharacterArt.build_kiri(self)
		built_visual = parts["root"]
	else:
		var parts := CharacterArt.build_aarav(self)
		built_visual = parts["root"]

func _create_preview_stage() -> void:
	if get_node_or_null("PreviewCamera") == null:
		var camera := Camera3D.new()
		camera.name = "PreviewCamera"
		camera.position = Vector3(0, 1.25, 5.8)
		camera.look_at(Vector3(0, 1.0, 0), Vector3.UP)
		camera.current = true
		add_child(camera)
		camera.owner = get_tree().edited_scene_root
	if get_node_or_null("PreviewSun") == null:
		var sun := DirectionalLight3D.new()
		sun.name = "PreviewSun"
		sun.rotation_degrees = Vector3(-42, -28, 0)
		sun.light_color = Color("#ffe0b4")
		sun.light_energy = 1.3
		sun.shadow_enabled = true
		add_child(sun)
		sun.owner = get_tree().edited_scene_root
	if get_node_or_null("PreviewFill") == null:
		var fill := OmniLight3D.new()
		fill.name = "PreviewFill"
		fill.position = Vector3(2.5, 2.5, 2.0)
		fill.light_color = Color("#8de4d3")
		fill.light_energy = 0.7
		fill.omni_range = 7.0
		add_child(fill)
		fill.owner = get_tree().edited_scene_root
	if get_node_or_null("PreviewFloor") == null:
		var floor := MeshInstance3D.new()
		floor.name = "PreviewFloor"
		var plane := PlaneMesh.new()
		plane.size = Vector2(8, 8)
		floor.mesh = plane
		var material := StandardMaterial3D.new()
		material.albedo_color = Color("#203b37")
		material.roughness = 0.95
		floor.material_override = material
		floor.position.y = -0.04
		add_child(floor)
		floor.owner = get_tree().edited_scene_root
