extends Node3D
class_name KiriCompanion

var hero: Node3D
var phase := 0.0
var visual: Node3D
var bob: Node3D
var tail_left: Node3D
var tail_center: Node3D
var tail_right: Node3D

func _ready() -> void:
	var parts := CharacterArt.build_kiri(self)
	visual = parts["root"]
	bob = parts["bob"]
	tail_left = parts["tail_left"]
	tail_center = parts["tail_center"]
	tail_right = parts["tail_right"]
	global_position = Vector3(1.0, 2.1, 6.0)

func _process(delta: float) -> void:
	phase += delta
	if is_instance_valid(hero):
		var side := hero.global_transform.basis.x
		var behind := hero.global_transform.basis.z
		var target := hero.global_position + side * 1.0 + Vector3.UP * (1.55 + sin(phase * 2.4) * 0.16) + behind * 0.55
		global_position = global_position.lerp(target, minf(1.0, delta * 3.8))
		var look_dir := hero.global_position - global_position
		look_dir.y = 0.0
		if look_dir.length_squared() > 0.02:
			visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-look_dir.x, -look_dir.z), delta * 3.0)
	if is_instance_valid(bob):
		bob.position.y = sin(phase * 2.4) * 0.08
		bob.rotation.z = sin(phase * 1.4) * 0.045
	if is_instance_valid(tail_left):
		tail_left.rotation.x = sin(phase * 3.0) * 0.20
		tail_left.rotation.y = sin(phase * 2.0) * 0.12
	if is_instance_valid(tail_center):
		tail_center.rotation.x = cos(phase * 2.6) * 0.15
	if is_instance_valid(tail_right):
		tail_right.rotation.x = -sin(phase * 3.0 + 0.7) * 0.20
		tail_right.rotation.y = -sin(phase * 2.0) * 0.12
