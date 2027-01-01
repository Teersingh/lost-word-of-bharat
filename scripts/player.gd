extends CharacterBody3D
class_name Hero

signal health_changed(value: int)

@export var move_speed := 6.4
@export var acceleration := 26.0
@export var jump_velocity := 8.8
var max_health := 5
var health := 5
var shards := 0
var nature_power := 0
var facing := Vector3.FORWARD
var attack_cooldown := 0.0
var attack_animation := 0.0
var invulnerable := 0.0
var game_ref: Node
var visual: Node3D
var visual_bob: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var head_pivot: Node3D
var scarf_pivot: Node3D
var camera_pivot: Node3D
var camera: Camera3D
var animation_clock := 0.0
var was_moving := false

func _ready() -> void:
	_build_body()
	_setup_camera()

func _build_body() -> void:
	var parts := CharacterArt.build_aarav(self)
	visual = parts["root"]
	visual_bob = parts["bob"]
	left_arm = parts["left_arm"]
	right_arm = parts["right_arm"]
	left_leg = parts["left_leg"]
	right_leg = parts["right_leg"]
	head_pivot = parts["head"]
	scarf_pivot = parts["scarf"]
	var shape := CollisionShape3D.new()
	shape.name = "AaravCollision"
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.34
	capsule_shape.height = 1.78
	shape.shape = capsule_shape
	shape.position.y = 0.90
	add_child(shape)

func _setup_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3(0, 1.65, 0)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.name = "AdventureCamera"
	camera.position = Vector3(0, 3.15, 7.1)
	camera.rotation_degrees.x = -20.0
	camera.fov = 62.0
	camera.current = true
	camera_pivot.add_child(camera)

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_animation = maxf(0.0, attack_animation - delta)
	invulnerable = maxf(0.0, invulnerable - delta)
	var input_vec := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	if input_vec.length() > 1.0:
		input_vec = input_vec.normalized()
	var basis := camera_pivot.global_transform.basis
	var direction := basis.x * input_vec.x + basis.z * input_vec.y
	direction.y = 0.0
	direction = direction.normalized()
	was_moving = direction.length() > 0.05
	if was_moving:
		facing = direction
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-direction.x, -direction.z), delta * 11.5)
		velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * 1.25 * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * 1.25 * delta)
	if not is_on_floor():
		velocity.y -= 22.0 * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	move_and_slide()
	if global_position.y < -12.0:
		global_position = Vector3(0, 2, 0)
		velocity = Vector3.ZERO
		_take_damage(1)

func _process(delta: float) -> void:
	animation_clock += delta
	var planar_speed := Vector2(velocity.x, velocity.z).length()
	var move_blend := clampf(planar_speed / move_speed, 0.0, 1.0)
	var swing := sin(animation_clock * 10.5) * move_blend
	var airborne := 0.0 if is_on_floor() else 1.0
	if is_instance_valid(visual_bob):
		visual_bob.position.y = lerpf(visual_bob.position.y, 0.025 + absf(sin(animation_clock * (10.5 if move_blend > 0.1 else 2.0))) * 0.035 * move_blend, delta * 12.0)
	if is_instance_valid(left_arm):
		left_arm.rotation.x = lerpf(left_arm.rotation.x, swing * 0.72 - airborne * 0.16, delta * 12.0)
	if is_instance_valid(right_arm):
		var attack_pose := 0.0
		if attack_animation > 0.0:
			attack_pose = sin((1.0 - attack_animation / 0.24) * PI) * 1.45
		right_arm.rotation.x = lerpf(right_arm.rotation.x, -swing * 0.72 - attack_pose - airborne * 0.12, delta * 16.0)
	if is_instance_valid(left_leg):
		left_leg.rotation.x = lerpf(left_leg.rotation.x, -swing * 0.72 + airborne * 0.28, delta * 12.0)
	if is_instance_valid(right_leg):
		right_leg.rotation.x = lerpf(right_leg.rotation.x, swing * 0.72 - airborne * 0.12, delta * 12.0)
	if is_instance_valid(head_pivot):
		head_pivot.rotation.z = lerpf(head_pivot.rotation.z, sin(animation_clock * 1.7) * 0.025, delta * 5.0)
	if is_instance_valid(scarf_pivot):
		scarf_pivot.rotation.x = sin(animation_clock * 7.0) * 0.12 * (0.25 + move_blend) - airborne * 0.12
		scarf_pivot.rotation.z = -0.12 + sin(animation_clock * 5.0) * 0.08 * move_blend
	if invulnerable > 0.0 and is_instance_valid(visual):
		visual.visible = int(animation_clock * 13.0) % 2 == 0
	elif is_instance_valid(visual):
		visual.visible = true

func perform_attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.55
	attack_animation = 0.24
	if game_ref:
		game_ref.call("hero_attack", global_position + Vector3.UP * 0.85, facing)

func use_ability() -> void:
	if game_ref:
		game_ref.call("use_nature_pulse")

func _take_damage(amount: int) -> void:
	if invulnerable > 0.0:
		return
	invulnerable = 1.0
	health = maxi(0, health - amount)
	health_changed.emit(health)
	if health <= 0 and game_ref:
		game_ref.call("hero_defeated")
