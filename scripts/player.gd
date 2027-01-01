extends CharacterBody3D
class_name Hero

signal health_changed(value: int)

@export var move_speed := 7.0
@export var jump_velocity := 9.0
var max_health := 5
var health := 5
var shards := 0
var nature_power := 0
var facing := Vector3.FORWARD
var attack_cooldown := 0.0
var invulnerable := 0.0
var game_ref: Node
var visual: Node3D
var camera_pivot: Node3D
var camera: Camera3D

func _ready() -> void:
	_build_body()
	_setup_camera()

func _build_body() -> void:
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.65
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#e5a65d")
	mat.roughness = 0.85
	capsule.material = mat
	visual = MeshInstance3D.new()
	visual.name = "AaravVisual"
	visual.mesh = capsule
	visual.position.y = 0.82
	add_child(visual)
	var tunic := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.76, 0.55, 0.48)
	var tunic_mat := StandardMaterial3D.new()
	tunic_mat.albedo_color = Color("#247f72")
	box.material = tunic_mat
	tunic.mesh = box
	tunic.position.y = 0.78
	visual.add_child(tunic)
	var shape := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.38
	capsule_shape.height = 1.65
	shape.shape = capsule_shape
	shape.position.y = 0.83
	add_child(shape)

func _setup_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position.y = 2.2
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 3.5, 7.5)
	camera.rotation_degrees.x = -18
	camera.current = true
	camera_pivot.add_child(camera)

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	invulnerable = maxf(0.0, invulnerable - delta)
	var input_vec := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var basis := camera_pivot.global_transform.basis
	var direction := (basis.x * input_vec.x + basis.z * input_vec.y)
	direction.y = 0
	direction = direction.normalized()
	if direction.length() > 0.05:
		facing = direction
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-direction.x, -direction.z), delta * 12.0)
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed * 8 * delta)
		velocity.z = move_toward(velocity.z, 0, move_speed * 8 * delta)
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	move_and_slide()
	if global_position.y < -12:
		global_position = Vector3(0, 2, 0)
		_take_damage(1)

func perform_attack() -> void:
	if attack_cooldown > 0:
		return
	attack_cooldown = 0.55
	if game_ref:
		game_ref.hero_attack(global_position + Vector3.UP * 0.8, facing)

func use_ability() -> void:
	if game_ref:
		game_ref.use_nature_pulse()

func _take_damage(amount: int) -> void:
	if invulnerable > 0:
		return
	invulnerable = 1.0
	health = maxi(0, health - amount)
	health_changed.emit(health)
	if health <= 0 and game_ref:
		game_ref.hero_defeated()
