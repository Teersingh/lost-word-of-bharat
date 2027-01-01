extends Node3D
class_name KiriCompanion

var hero: Node3D
var phase := 0.0
var glow: MeshInstance3D

func _ready() -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.38
	mesh.height = 0.76
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#65d9f0")
	mat.emission_enabled = true
	mat.emission = Color("#168bb8")
	mat.emission_energy_multiplier = 1.5
	mesh.material = mat
	glow = MeshInstance3D.new()
	glow.mesh = mesh
	add_child(glow)
	var ear_mesh := SphereMesh.new()
	ear_mesh.radius = 0.13
	ear_mesh.height = 0.26
	for side in [-1.0, 1.0]:
		var ear := MeshInstance3D.new()
		ear.mesh = ear_mesh
		ear.position = Vector3(side * 0.27, 0.22, 0)
		glow.add_child(ear)

func _process(delta: float) -> void:
	phase += delta
	if is_instance_valid(hero):
		var target := hero.global_position + Vector3(1.1, 1.5 + sin(phase * 2.4) * 0.18, 1.0)
		global_position = global_position.lerp(target, minf(1.0, delta * 4.0))
