extends Node3D

const WORLD_NAMES := ["The Whispering Forest", "The Drowned Kingdom", "The Skybound Peaks", "The Forgotten Kingdom", "The Heart of Vriksha"]
const WORLD_TAGLINES := ["Where every leaf remembers", "Where the last light sleeps", "Where the winds lost their song", "Where history disappeared", "Where all stories meet"]
const WORLD_COLORS := [Color("#285f46"), Color("#17647b"), Color("#647eaa"), Color("#a66b43"), Color("#684c91")]
const WORLD_ACCENTS := [Color("#9ee46d"), Color("#65e3ed"), Color("#d7eaff"), Color("#ffc16b"), Color("#f2d47b")]
const WORLD_INTROS := [
	"The Whispering Forest has forgotten the names of its creatures. A tiny fox spirit asks Aarav to recover three memory seeds hidden among the ancient trees.",
	"Beneath the waves, the Drowned Kingdom has lost its guiding light. Follow the glowing currents, help the tide-keepers, and restore the ocean's memory.",
	"The Skybound Peaks drift apart as the winds fall silent. Cross broken sky paths and return the lost song to the mountain spirits.",
	"In the Forgotten Kingdom, every statue tells a different version of history. Find the true memories hidden beneath the shifting ruins.",
	"At the Heart of Vriksha, all five roots converge. The final memory reveals the truth behind the Forgotten One and the last seed."
]

var hero: Hero
var kiri: KiriCompanion
var world_root: Node3D
var ui: CanvasLayer
var hud_label: Label
var story_label: Label
var prompt_label: Label
var health_label: Label
var shard_label: Label
var world_index := 0
var total_shards := 0
var world_shards := 0
var puzzle_solved := false
var puzzle_active := false
var puzzle_step := 0
var game_paused := false
var game_complete := false
var nearby_puzzle: Node3D
var enemies: Array[Node3D] = []
var enemy_health: Dictionary = {}
var save_path := "user://last_seed_save.json"
var story_seen: Dictionary = {}
var touch_controls: Control
var ui_root: Control
var title_panel: PanelContainer

func _ready() -> void:
	_setup_environment()
	_create_hero()
	_build_ui()
	_load_game()
	_build_world()
	_show_story("Aarav", "The Great Vriksha is fading. Its roots once connected five living worlds. Now the stories are disappearing. Find the memory seeds, restore each world's heart, and discover who is stealing the world's memories.")
	_show_title_screen()

func _setup_environment() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#142c43")
	sky_mat.sky_horizon_color = Color("#a4a99b")
	sky_mat.ground_bottom_color = Color("#172c28")
	sky_mat.ground_horizon_color = Color("#7d8e7e")
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#b8c7c9")
	environment.ambient_light_energy = 0.75
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = environment
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

func _create_hero() -> void:
	hero = Hero.new()
	hero.name = "Aarav"
	hero.game_ref = self
	add_child(hero)
	hero.global_position = Vector3(0, 1.2, 5)
	hero.health_changed.connect(_on_health_changed)
	kiri = KiriCompanion.new()
	kiri.name = "Kiri"
	kiri.hero = hero
	add_child(kiri)


func _show_title_screen() -> void:
	game_paused = true
	get_tree().paused = true
	title_panel = PanelContainer.new()
	title_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	title_panel.anchor_left = 0.5
	title_panel.anchor_right = 0.5
	title_panel.anchor_top = 0.5
	title_panel.anchor_bottom = 0.5
	title_panel.offset_left = -260
	title_panel.offset_right = 260
	title_panel.offset_top = -190
	title_panel.offset_bottom = 190
	ui_root.add_child(title_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	title_panel.add_child(column)
	var title := Label.new()
	title.text = "LOST WORLDS OF BHARAT"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 29)
	column.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "THE LAST SEED  ·  A FANTASY ADVENTURE"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	column.add_child(subtitle)
	var description := Label.new()
	description.text = "Explore forgotten worlds.
Find memory seeds. Restore the Great Vriksha."
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.add_theme_font_size_override("font_size", 17)
	column.add_child(description)
	var start := Button.new()
	start.text = "CONTINUE JOURNEY" if total_shards > 0 or world_index > 0 else "BEGIN JOURNEY"
	start.custom_minimum_size = Vector2(0, 54)
	start.pressed.connect(func():
		title_panel.queue_free()
		get_tree().paused = false
		game_paused = false
		_show_story("Kiri", WORLD_INTROS[world_index])
	)
	column.add_child(start)
	var controls := Label.new()
	controls.text = "MOVE: WASD / ARROWS   JUMP: SPACE   INTERACT: E\nATTACK: F   NATURE PULSE: Q   On mobile, use the on-screen buttons."
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls.add_theme_font_size_override("font_size", 13)
	column.add_child(controls)

func _build_world() -> void:
	if is_instance_valid(world_root):
		world_root.queue_free()
	world_root = Node3D.new()
	world_root.name = "World_" + str(world_index + 1)
	add_child(world_root)
	enemies.clear()
	enemy_health.clear()
	nearby_puzzle = null
	puzzle_active = false
	puzzle_step = 0
	hero.global_position = Vector3(0, 1.2, 7)
	hero.velocity = Vector3.ZERO
	var ground_mat := _material(WORLD_COLORS[world_index])
	_add_box("Ground", Vector3(0, -0.65, -8), Vector3(34, 1.2, 50), ground_mat, true)
	_add_box("NorthPlatform", Vector3(0, 0.1, -25), Vector3(12, 1, 5), _material(WORLD_COLORS[world_index].darkened(0.16)), true)
	_add_box("WestPath", Vector3(-10, 0.0, -8), Vector3(5, 0.8, 18), ground_mat, true)
	_add_box("EastPath", Vector3(10, 0.0, -15), Vector3(5, 0.8, 16), ground_mat, true)
	_add_decorations()
	_add_shards()
	_add_puzzle()
	_add_enemies()
	_add_portal()
	_update_hud()

func _add_decorations() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 900 + world_index * 71
	for i in range(26):
		var x := rng.randf_range(-15, 15)
		var z := rng.randf_range(-26, 12)
		if absf(x) < 2.2 and z > -22:
			continue
		var trunk := _add_cylinder("AncientTree", Vector3(x, 1.0, z), 0.35, 2.4, _material(Color("#65452f")), false)
		var crown := _add_sphere("TreeCanopy", Vector3(x, 2.9, z), 1.25, _material(WORLD_ACCENTS[world_index].darkened(0.25)), false)
		crown.scale = Vector3(1.0, 1.2, 1.0)
	for i in range(13):
		var x := rng.randf_range(-14, 14)
		var z := rng.randf_range(-24, 10)
		_add_sphere("GlowMushroom", Vector3(x, 0.15, z), 0.22, _emission_material(WORLD_ACCENTS[world_index]), false)
	match world_index:
		1:
			for i in range(9):
				var x := rng.randf_range(-13, 13)
				var z := rng.randf_range(-25, 8)
				_add_cylinder("CoralSpire", Vector3(x, 0.8, z), 0.45, rng.randf_range(1.0, 2.8), _material(Color("#e58c87")), false)
				_add_sphere("OceanBubble", Vector3(x + 0.5, 2.0, z), 0.18, _emission_material(Color("#7cecff")), false)
		2:
			for i in range(7):
				var x := rng.randf_range(-13, 13)
				var z := rng.randf_range(-25, 8)
				_add_sphere("CloudIsland", Vector3(x, -0.2, z), rng.randf_range(1.2, 2.2), _material(Color("#d8e5ee")), false)
				_add_cylinder("SkyPillar", Vector3(x, 1.0, z), 0.28, 2.0, _material(Color("#a8b8ce")), false)
		3:
			for i in range(10):
				var x := rng.randf_range(-14, 14)
				var z := rng.randf_range(-25, 8)
				_add_box("ForgottenRuin", Vector3(x, 0.6, z), Vector3(1.2, rng.randf_range(1.0, 3.2), 1.2), _material(Color("#a77d58")), false)
		4:
			_add_cylinder("GreatVrikshaTrunk", Vector3(0, 4.0, -34), 2.0, 9.0, _material(Color("#8b6445")), false)
			_add_sphere("GreatVrikshaCrown", Vector3(0, 9.0, -34), 5.0, _emission_material(Color("#a98bdc")), false)
	_add_box("AncientArchLeft", Vector3(-2.4, 1.5, -28), Vector3(0.8, 3.0, 0.8), _material(Color("#c5a77a")), false)
	_add_box("AncientArchRight", Vector3(2.4, 1.5, -28), Vector3(0.8, 3.0, 0.8), _material(Color("#c5a77a")), false)
	_add_box("AncientArchTop", Vector3(0, 3.0, -28), Vector3(5.5, 0.8, 0.8), _material(Color("#c5a77a")), false)

func _add_shards() -> void:
	var positions := [Vector3(-8, 1.0, -4), Vector3(8, 1.0, -13), Vector3(0, 1.2, -23)]
	for i in range(3):
		if i < world_shards:
			continue
		var shard := Area3D.new()
		shard.name = "MemorySeed_" + str(i + 1)
		shard.position = positions[i]
		var mesh := _add_sphere_child(shard, 0.48, _emission_material(WORLD_ACCENTS[world_index]))
		mesh.rotation_degrees = Vector3(0, 45, 45)
		var collision := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = 1.25
		collision.shape = shape
		shard.add_child(collision)
		shard.body_entered.connect(_on_shard_collected.bind(shard))
		world_root.add_child(shard)

func _add_puzzle() -> void:
	var puzzle := Area3D.new()
	puzzle.name = "AncientMemoryPuzzle"
	puzzle.position = Vector3(0, 0.6, -17)
	var plinth := _add_box_child(puzzle, Vector3(0, 0, 0), Vector3(2.8, 1.1, 2.8), _material(Color("#9a8060")))
	var orb := _add_sphere_child(puzzle, 0.55, _emission_material(WORLD_ACCENTS[world_index]))
	orb.position.y = 1.1
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 3.0
	collision.shape = shape
	puzzle.add_child(collision)
	puzzle.body_entered.connect(func(body):
		if body == hero:
			nearby_puzzle = puzzle
			_update_prompt()
	)
	puzzle.body_exited.connect(func(body):
		if body == hero:
			nearby_puzzle = null
			_update_prompt()
	)
	world_root.add_child(puzzle)

func _add_enemies() -> void:
	var positions := [Vector3(-6, 0.9, -12), Vector3(7, 0.9, -4)]
	if world_index == 4:
		positions = [Vector3(-5, 0.9, -12), Vector3(5, 0.9, -12), Vector3(0, 0.9, -23)]
	for i in range(positions.size()):
		var enemy := Area3D.new()
		enemy.name = "MemoryWisp_" + str(i + 1)
		enemy.position = positions[i]
		var is_boss := world_index == 4 and i == positions.size() - 1
		var size := 1.35 if is_boss else (0.65 if world_index < 4 else 0.9)
		_add_sphere_child(enemy, size, _emission_material(Color("#512b78") if is_boss else Color("#a64bba")))
		if is_boss:
			var crown := _add_torus_child(enemy, 1.0, 0.12, _emission_material(Color("#f2d47b")))
			crown.position.y = 0.9
		var collision := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = 1.25
		collision.shape = shape
		enemy.add_child(collision)
		enemy.body_entered.connect(_on_enemy_touch.bind(enemy))
		world_root.add_child(enemy)
		enemies.append(enemy)
		enemy_health[enemy.get_instance_id()] = 8 if (world_index == 4 and i == positions.size() - 1) else (2 if world_index < 4 else 4)

func _add_portal() -> void:
	var portal := Area3D.new()
	portal.name = "WorldGate"
	portal.position = Vector3(0, 1.2, -29)
	var ring := _add_torus_child(portal, 1.6, 0.18, _emission_material(WORLD_ACCENTS[world_index]))
	ring.rotation_degrees.x = 90
	var core := _add_sphere_child(portal, 0.8, _emission_material(Color("#e7f3ff")))
	core.scale = Vector3(0.7, 1.5, 0.25)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 2.0
	shape.height = 4.0
	collision.shape = shape
	portal.add_child(collision)
	portal.body_entered.connect(_on_portal_entered)
	world_root.add_child(portal)

func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var root := Control.new()
	ui_root = root
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	ui.add_child(root)
	var top := PanelContainer.new()
	top.position = Vector2(18, 16)
	top.custom_minimum_size = Vector2(410, 92)
	root.add_child(top)
	var top_box := VBoxContainer.new()
	top.add_child(top_box)
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 21)
	top_box.add_child(hud_label)
	var line := HBoxContainer.new()
	top_box.add_child(line)
	health_label = Label.new()
	health_label.add_theme_font_size_override("font_size", 17)
	line.add_child(health_label)
	shard_label = Label.new()
	shard_label.add_theme_font_size_override("font_size", 17)
	line.add_child(shard_label)
	story_label = Label.new()
	story_label.position = Vector2(18, 124)
	story_label.size = Vector2(560, 100)
	story_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_label.add_theme_font_size_override("font_size", 18)
	story_label.add_theme_color_override("font_color", Color("#fff1d2"))
	root.add_child(story_label)
	prompt_label = Label.new()
	prompt_label.anchor_left = 0.5
	prompt_label.anchor_right = 0.5
	prompt_label.anchor_top = 0.78
	prompt_label.anchor_bottom = 0.78
	prompt_label.offset_left = -220
	prompt_label.offset_right = 220
	prompt_label.offset_top = -22
	prompt_label.offset_bottom = 22
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 20)
	prompt_label.add_theme_color_override("font_color", Color("#fff2b4"))
	root.add_child(prompt_label)
	_build_touch_controls(root)
	var pause := Button.new()
	pause.text = "Ⅱ"
	pause.position = Vector2(-72, 18)
	pause.anchor_left = 1.0
	pause.anchor_right = 1.0
	pause.custom_minimum_size = Vector2(54, 48)
	pause.pressed.connect(_toggle_pause)
	root.add_child(pause)
	_update_hud()

func _build_touch_controls(root: Control) -> void:
	touch_controls = Control.new()
	touch_controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_controls.mouse_filter = Control.MOUSE_FILTER_PASS
	root.add_child(touch_controls)
	var base := Vector2(34, -180)
	var keys := [["◀", "move_left", Vector2(0, 0)], ["▶", "move_right", Vector2(126, 0)], ["▲", "move_forward", Vector2(63, -66)], ["▼", "move_back", Vector2(63, 66)]]
	for item in keys:
		var b := _make_hold_button(item[0], item[1])
		b.anchor_left = 0
		b.anchor_right = 0
		b.anchor_top = 1
		b.anchor_bottom = 1
		b.position = base + item[2]
		b.custom_minimum_size = Vector2(58, 58)
		touch_controls.add_child(b)
	var jump_btn := _make_hold_button("JUMP", "jump")
	jump_btn.anchor_left = 1
	jump_btn.anchor_right = 1
	jump_btn.anchor_top = 1
	jump_btn.anchor_bottom = 1
	jump_btn.position = Vector2(-92, -188)
	jump_btn.custom_minimum_size = Vector2(78, 70)
	touch_controls.add_child(jump_btn)
	var attack_btn := _make_hold_button("HIT", "attack")
	attack_btn.anchor_left = 1
	attack_btn.anchor_right = 1
	attack_btn.anchor_top = 1
	attack_btn.anchor_bottom = 1
	attack_btn.position = Vector2(-188, -112)
	attack_btn.custom_minimum_size = Vector2(72, 64)
	touch_controls.add_child(attack_btn)
	var power_btn := _make_hold_button("PULSE", "ability")
	power_btn.anchor_left = 1
	power_btn.anchor_right = 1
	power_btn.anchor_top = 1
	power_btn.anchor_bottom = 1
	power_btn.position = Vector2(-188, -190)
	power_btn.custom_minimum_size = Vector2(82, 64)
	touch_controls.add_child(power_btn)
	var interact_btn := Button.new()
	interact_btn.text = "ACT"
	interact_btn.anchor_left = 1
	interact_btn.anchor_right = 1
	interact_btn.anchor_top = 1
	interact_btn.anchor_bottom = 1
	interact_btn.position = Vector2(-285, -112)
	interact_btn.custom_minimum_size = Vector2(72, 64)
	interact_btn.pressed.connect(_interact)
	touch_controls.add_child(interact_btn)

func _make_hold_button(caption: String, action: String) -> Button:
	var b := Button.new()
	b.text = caption
	b.button_down.connect(func(): Input.action_press(action))
	b.button_up.connect(func(): Input.action_release(action))
	return b

func _process(_delta: float) -> void:
	if puzzle_active:
		_handle_puzzle_input()
		return
	if Input.is_action_just_pressed("interact"):
		_interact()
	if Input.is_action_just_pressed("attack"):
		hero.perform_attack()
	if Input.is_action_just_pressed("ability"):
		hero.use_ability()
	if nearby_puzzle and is_instance_valid(nearby_puzzle):
		_update_prompt()

func _interact() -> void:
	if game_paused or game_complete:
		return
	if nearby_puzzle and is_instance_valid(nearby_puzzle):
		if world_shards < 3:
			_show_story("Kiri", "The memory altar is still dim. We need all three memory seeds before we can awaken it.")
		elif not puzzle_solved:
			puzzle_active = true
			puzzle_step = 0
			_show_puzzle_prompt()
		else:
			_show_story("Aarav", "The altar is glowing. The path to the next world is open!")


func _get_puzzle_sequence() -> Array:
	var sequences := [
		["jump", "ability", "attack"],
		["ability", "jump", "attack"],
		["attack", "ability", "jump"],
		["jump", "attack", "ability"],
		["ability", "attack", "jump"]
	]
	return sequences[world_index]

func _show_puzzle_prompt() -> void:
	var names := {"jump": "JUMP", "ability": "PULSE", "attack": "HIT"}
	var parts: Array[String] = []
	for action in _get_puzzle_sequence():
		parts.append(names[action])
	prompt_label.text = "MEMORY RIDDLE: " + "  →  ".join(parts)
	_show_story("Kiri", "The altar remembers a rhythm. Repeat the three symbols in order using JUMP, PULSE and HIT.")

func _handle_puzzle_input() -> void:
	var pressed := ""
	if Input.is_action_just_pressed("jump"):
		pressed = "jump"
	elif Input.is_action_just_pressed("ability"):
		pressed = "ability"
	elif Input.is_action_just_pressed("attack"):
		pressed = "attack"
	if pressed == "":
		return
	var sequence := _get_puzzle_sequence()
	if pressed == sequence[puzzle_step]:
		puzzle_step += 1
		if puzzle_step >= sequence.size():
			puzzle_active = false
			puzzle_solved = true
			hero.nature_power += 1
			_show_story("Kiri", "You remembered the rhythm! The altar awakens and Nature Pulse grows stronger. The gate is open!")
			_update_hud()
			_save_game()
		else:
			prompt_label.text = "MEMORY RIDDLE: " + str(puzzle_step) + "/3 correct — keep going!"
	else:
		puzzle_step = 0
		_show_puzzle_prompt()
		_show_story("Kiri", "Not quite. Listen to the memory again and follow the symbols in order.")

func _on_shard_collected(body: Node3D, shard: Area3D) -> void:
	if body != hero or not is_instance_valid(shard):
		return
	world_shards += 1
	total_shards += 1
	shard.queue_free()
	_show_story("Kiri", "A memory seed! The forest remembers a little more. Find the remaining seeds.")
	_update_hud()
	_save_game()

func _on_enemy_touch(body: Node3D, enemy: Node3D) -> void:
	if body == hero and is_instance_valid(enemy):
		hero._take_damage(1)

func hero_attack(origin: Vector3, direction: Vector3) -> void:
	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var offset := enemy.global_position - origin
		if offset.length() < 3.2 and direction.dot(offset.normalized()) > -0.15:
			var id := enemy.get_instance_id()
			enemy_health[id] = int(enemy_health.get(id, 1)) - 1
			if int(enemy_health[id]) <= 0:
				enemy.queue_free()
				enemies.erase(enemy)
				_show_story("Aarav", "The memory wisp fades. The world feels a little safer.")
			else:
				enemy.scale *= 0.82

func use_nature_pulse() -> void:
	var hit_count := 0
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.global_position.distance_to(hero.global_position) < 7.0:
			var id := enemy.get_instance_id()
			enemy_health[id] = int(enemy_health.get(id, 1)) - 2
			if int(enemy_health[id]) <= 0:
				enemy.queue_free()
				enemies.erase(enemy)
			else:
				enemy.scale *= 0.7
			hit_count += 1
	if hit_count == 0:
		_show_story("Kiri", "Nature Pulse reveals the hidden energy around you. Get closer to a memory wisp!")
	else:
		_show_story("Kiri", "Nature Pulse! The light pushes back the forgotten shadows.")

func _on_portal_entered(body: Node3D) -> void:
	if body != hero:
		return
	if world_shards < 3 or not puzzle_solved:
		_show_story("Kiri", "The gate is sleeping. Collect all three memory seeds and awaken the altar first.")
		return
	if world_index < WORLD_NAMES.size() - 1:
		world_index += 1
		world_shards = 0
		puzzle_solved = false
		_build_world()
		_show_story("Kiri", WORLD_INTROS[world_index])
		_save_game()
	else:
		game_complete = true
		_show_ending()

func hero_defeated() -> void:
	hero.health = hero.max_health
	hero.global_position = Vector3(0, 1.2, 7)
	hero.velocity = Vector3.ZERO
	_show_story("Kiri", "Take a breath, Aarav. The memories we found are safe. Let's try again.")
	_update_hud()

func _show_ending() -> void:
	_show_story("The Last Seed", "At the heart of the Vriksha, Aarav discovers the Forgotten One was its first guardian. He gave up his memories to save the worlds. Aarav chooses to return those memories, not erase the guardian. The roots glow again. Every world remembers its stories — joy, sorrow, courage and kindness. And a new seed begins to grow.")
	var panel := AcceptDialog.new()
	panel.title = "The Last Seed"
	panel.dialog_text = "You restored the five worlds!\n\nThe Great Vriksha blooms once more.\n\nThank you for playing Lost Worlds of Bharat."
	ui_root.add_child(panel)
	panel.confirmed.connect(func(): panel.queue_free())
	panel.popup_centered()
	_save_game()

func _show_story(speaker: String, message: String) -> void:
	if is_instance_valid(story_label):
		story_label.text = speaker + ": " + message

func _update_prompt() -> void:
	if not is_instance_valid(prompt_label):
		return
	if puzzle_active:
		return
	if nearby_puzzle and is_instance_valid(nearby_puzzle):
		prompt_label.text = "Tap ACT / Press E — Awaken the Memory Altar"
	else:
		prompt_label.text = "WASD / Arrow keys to move • Space to jump • F to attack • Q for Nature Pulse"

func _update_hud() -> void:
	if not is_instance_valid(hud_label):
		return
	hud_label.text = "WORLD " + str(world_index + 1) + " / 5  ·  " + WORLD_NAMES[world_index] + "\n" + WORLD_TAGLINES[world_index]
	health_label.text = "♥ " + str(hero.health) + "/" + str(hero.max_health) + "     "
	shard_label.text = "✦ Seeds " + str(world_shards) + "/3     Total " + str(total_shards)
	_update_prompt()

func _on_health_changed(_value: int) -> void:
	_update_hud()

func _toggle_pause() -> void:
	game_paused = not game_paused
	get_tree().paused = game_paused
	if game_paused:
		var dialog := ConfirmationDialog.new()
		dialog.title = "Journey paused"
		dialog.dialog_text = "Continue your journey through the Lost Worlds?"
		dialog.ok_button_text = "Resume"
		dialog.cancel_button_text = "Save & quit"
		ui_root.add_child(dialog)
		dialog.confirmed.connect(func():
			get_tree().paused = false
			game_paused = false
			dialog.queue_free()
		)
		dialog.canceled.connect(func():
			_save_game()
			get_tree().paused = false
			game_paused = false
			dialog.queue_free()
		)
		dialog.popup_centered()

func _save_game() -> void:
	var data := {"world_index": world_index, "total_shards": total_shards, "world_shards": world_shards, "puzzle_solved": puzzle_solved, "health": hero.health}
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

func _load_game() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		world_index = clampi(int(parsed.get("world_index", 0)), 0, 4)
		total_shards = maxi(0, int(parsed.get("total_shards", 0)))
		world_shards = clampi(int(parsed.get("world_shards", 0)), 0, 3)
		puzzle_solved = bool(parsed.get("puzzle_solved", false))
		hero.health = clampi(int(parsed.get("health", 5)), 1, 5)

func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.92
	return m

func _emission_material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = 1.6
	m.roughness = 0.35
	return m

func _add_box(label: String, pos: Vector3, size: Vector3, mat: Material, collision: bool) -> Node3D:
	var body: Node3D = StaticBody3D.new() if collision else Node3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	box.material = mat
	mesh.mesh = box
	body.add_child(mesh)
	if collision:
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		body.add_child(shape_node)
	world_root.add_child(body)
	return body

func _add_cylinder(label: String, pos: Vector3, radius: float, height: float, mat: Material, collision: bool) -> Node3D:
	var body: Node3D = StaticBody3D.new() if collision else Node3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius * 1.2
	cylinder.height = height
	cylinder.material = mat
	mesh.mesh = cylinder
	body.add_child(mesh)
	world_root.add_child(body)
	return body

func _add_sphere(label: String, pos: Vector3, radius: float, mat: Material, collision: bool) -> Node3D:
	var body: Node3D = StaticBody3D.new() if collision else Node3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2
	sphere.material = mat
	mesh.mesh = sphere
	body.add_child(mesh)
	world_root.add_child(body)
	return body

func _add_box_child(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	box.material = mat
	mesh.mesh = box
	mesh.position = pos
	parent.add_child(mesh)
	return mesh

func _add_sphere_child(parent: Node3D, radius: float, mat: Material) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2
	sphere.material = mat
	mesh.mesh = sphere
	parent.add_child(mesh)
	return mesh

func _add_torus_child(parent: Node3D, outer: float, inner: float, mat: Material) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = outer - inner
	torus.outer_radius = outer
	torus.material = mat
	mesh.mesh = torus
	parent.add_child(mesh)
	return mesh
