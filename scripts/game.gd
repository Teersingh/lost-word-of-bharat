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
var animated_props: Array[Node3D] = []
var animation_clock := 0.0
var save_path := "user://last_seed_save.json"
var story_seen: Dictionary = {}
var touch_controls: Control
var ui_root: Control
var title_panel: PanelContainer
var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var sfx_bank: Dictionary = {}
var sfx_pool_index := 0

func _ready() -> void:
	_setup_environment()
	_setup_audio()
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
	sky_mat.sky_top_color = Color("#142b3c")
	sky_mat.sky_horizon_color = Color("#c4aa83")
	sky_mat.ground_bottom_color = Color("#172b27")
	sky_mat.ground_horizon_color = Color("#879b82")
	sky_mat.sun_angle_max = 18.0
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#c6d6c5")
	environment.ambient_light_energy = 0.86
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.08
	environment.fog_enabled = true
	environment.fog_light_color = Color("#b6c4a4")
	environment.fog_light_energy = 0.72
	environment.fog_density = 0.004
	environment.glow_enabled = true
	environment.glow_intensity = 0.42
	environment.glow_bloom = 0.10
	env.environment = environment
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.name = "WarmCanopySun"
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_color = Color("#ffe0b2")
	sun.light_energy = 1.32
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 48.0
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.name = "CoolSkyFill"
	fill.rotation_degrees = Vector3(-18, 145, 0)
	fill.light_color = Color("#9edbd4")
	fill.light_energy = 0.28
	fill.shadow_enabled = false
	add_child(fill)

func _setup_audio() -> void:
	if ResourceLoader.exists("res://assets/audio/forest_theme.ogg"):
		music_player = AudioStreamPlayer.new()
		music_player.name = "AmbientMusic"
		music_player.volume_db = -19.0
		var music := load("res://assets/audio/forest_theme.ogg") as AudioStreamOggVorbis
		if music:
			music.loop = true
			music_player.stream = music
			add_child(music_player)
			music_player.play()
	for i in range(4):
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer" + str(i + 1)
		player.volume_db = -7.0
		player.max_polyphony = 2
		add_child(player)
		sfx_players.append(player)
	var sound_names := ["collect_seed", "puzzle_success", "puzzle_fail", "magic_pulse", "sword_swipe", "damage", "world_gate"]
	for sound_name in sound_names:
		var sound_path: String = "res://assets/audio/" + str(sound_name) + ".ogg"
		if ResourceLoader.exists(sound_path):
			sfx_bank[sound_name] = load(sound_path)

func _play_sfx(sound_name: String) -> void:
	if not sfx_bank.has(sound_name) or sfx_players.is_empty():
		return
	var player := sfx_players[sfx_pool_index]
	sfx_pool_index = (sfx_pool_index + 1) % sfx_players.size()
	player.stream = sfx_bank[sound_name]
	player.pitch_scale = randf_range(0.96, 1.04)
	player.play()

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
	title_panel.name = "TitleCard"
	title_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	title_panel.anchor_left = 0.5
	title_panel.anchor_right = 0.5
	title_panel.anchor_top = 0.5
	title_panel.anchor_bottom = 0.5
	title_panel.offset_left = -285
	title_panel.offset_right = 285
	title_panel.offset_top = -205
	title_panel.offset_bottom = 205
	title_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.095, 0.105, 0.96), Color("#d7b66c"), 2, 22))
	ui_root.add_child(title_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 13)
	title_panel.add_child(column)
	var eyebrow := Label.new()
	eyebrow.text = "AN ORIGINAL FANTASY ADVENTURE"
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_font_size_override("font_size", 12)
	eyebrow.add_theme_color_override("font_color", Color("#a8d8bb"))
	column.add_child(eyebrow)
	var title := Label.new()
	title.text = "LOST WORLDS\nOF BHARAT"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("#fff0c7"))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 3)
	column.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "THE LAST SEED  ·  FIVE WORLDS, ONE STORY"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color("#e8c878"))
	column.add_child(subtitle)
	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(180, 2)
	divider.color = Color("#b18f55")
	divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(divider)
	var description := Label.new()
	description.text = "Aarav and Kiri must recover the memories\nof a world that is slowly forgetting itself."
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.add_theme_font_size_override("font_size", 17)
	description.add_theme_color_override("font_color", Color("#e7e4d4"))
	column.add_child(description)
	var start := Button.new()
	start.text = "CONTINUE JOURNEY" if total_shards > 0 or world_index > 0 else "BEGIN JOURNEY"
	start.custom_minimum_size = Vector2(0, 54)
	_apply_button_style(start, Color("#c88c45"), Color("#e2ab5b"))
	start.pressed.connect(func():
		title_panel.queue_free()
		get_tree().paused = false
		game_paused = false
		_show_story("Kiri", WORLD_INTROS[world_index])
	)
	column.add_child(start)
	var controls := Label.new()
	controls.text = "MOVE  WASD / ARROWS     JUMP  SPACE     ACT  E\nATTACK  F     NATURE PULSE  Q     MOBILE: ON-SCREEN CONTROLS"
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls.add_theme_font_size_override("font_size", 11)
	controls.add_theme_color_override("font_color", Color("#aac0b9"))
	column.add_child(controls)

func _build_world() -> void:
	if is_instance_valid(world_root):
		world_root.queue_free()
	world_root = Node3D.new()
	world_root.name = "World_" + str(world_index + 1)
	add_child(world_root)
	enemies.clear()
	enemy_health.clear()
	animated_props.clear()
	nearby_puzzle = null
	puzzle_active = false
	puzzle_step = 0
	hero.global_position = Vector3(0, 1.2, 7)
	hero.velocity = Vector3.ZERO
	var ground_mat := _material(WORLD_COLORS[world_index])
	var ground_texture_path := "res://assets/textures/forest_ground.png" if world_index == 0 else "res://assets/textures/sandstone.png"
	if ResourceLoader.exists(ground_texture_path):
		ground_mat.albedo_texture = load(ground_texture_path)
		ground_mat.uv1_scale = Vector3(13, 1, 13)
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
	var bark := _material(Color("#684735"))
	if ResourceLoader.exists("res://assets/textures/bark.png"):
		bark.albedo_texture = load("res://assets/textures/bark.png")
		bark.uv1_scale = Vector3(1.2, 1.0, 1.2)
	var stone := _material(Color("#b39a74"))
	if ResourceLoader.exists("res://assets/textures/sandstone.png"):
		stone.albedo_texture = load("res://assets/textures/sandstone.png")
		stone.uv1_scale = Vector3(2.5, 1.0, 2.5)

	# A broad, softly raised trail gives the player a readable route through every biome.
	_add_box("AncientStoneTrail", Vector3(0, 0.015, -11.5), Vector3(3.7, 0.12, 31.0), stone, false)
	for i in range(19):
		var z := -26.0 + float(i) * 1.55
		var x_offset := rng.randf_range(-0.22, 0.22)
		var tile := _add_box("TrailInlay", Vector3(x_offset, 0.092, z), Vector3(2.7, 0.018, 0.08), _material(Color("#d1b88e")), false)
		tile.rotation_degrees.y = rng.randf_range(-3.0, 3.0)

	# Layered silhouettes: trees, rocks, ferns and flowers create a more authored scene.
	for i in range(14):
		var x := rng.randf_range(-15.2, 15.2)
		var z := rng.randf_range(-26.5, 11.0)
		if absf(x) < 3.0 and z > -23.0:
			continue
		_add_stylized_tree(Vector3(x, 0, z), rng.randf_range(0.78, 1.28), rng)
	for i in range(14):
		var x := rng.randf_range(-15.0, 15.0)
		var z := rng.randf_range(-27.0, 11.0)
		if absf(x) < 2.5 and z > -23.0:
			continue
		_add_fern(Vector3(x, 0, z), rng.randf_range(0.65, 1.3), rng)
	for i in range(8):
		var x := rng.randf_range(-14.0, 14.0)
		var z := rng.randf_range(-26.0, 10.0)
		_add_rock_cluster(Vector3(x, 0, z), rng.randf_range(0.6, 1.25), rng)
	for i in range(6):
		var x := rng.randf_range(-14.0, 14.0)
		var z := rng.randf_range(-25.0, 9.0)
		_add_mushroom_cluster(Vector3(x, 0, z), rng.randf_range(0.65, 1.2), rng)

	_add_ornate_gate()
	match world_index:
		0:
			# Whispering Forest: luminous ferns, a shallow river and the ancestral banyan.
			_add_sphere("BanyanHeartCanopy", Vector3(-11.5, 5.1, -22.5), 3.4, _emission_material(Color("#5d9860")), false).scale = Vector3(1.45, 0.88, 1.2)
			_add_cylinder("BanyanHeartTrunk", Vector3(-11.5, 2.0, -22.5), 0.72, 4.2, bark, true)
			for root_i in range(5):
				var angle := TAU * float(root_i) / 5.0
				var root_mesh := _add_cylinder("BanyanRoot", Vector3(-11.5 + cos(angle) * 0.85, 0.38, -22.5 + sin(angle) * 0.85), 0.16, 1.9, bark, false)
				root_mesh.rotation_degrees = Vector3(sin(angle) * 28.0, 0, cos(angle) * 28.0)
			_add_box("ForestStream", Vector3(13.1, -0.02, -10.0), Vector3(2.2, 0.06, 35.0), _water_material(), false)
			for i in range(8):
				var z := -25.0 + i * 4.2
				_add_sphere("StreamStone", Vector3(11.9 + sin(float(i)) * 0.45, 0.08, z), 0.34, stone, false).scale = Vector3(1.2, 0.42, 0.82)
			_add_glow_lantern(Vector3(-3.0, 2.8, -14.0), Color("#f4d18a"))
			_add_glow_lantern(Vector3(3.0, 2.8, -22.5), Color("#a8f0bb"))
		1:
			# Drowned Kingdom: coral fans, pearl clusters and blue-lit ruins.
			for i in range(13):
				var x := rng.randf_range(-13.5, 13.5)
				var z := rng.randf_range(-25.0, 8.0)
				var coral := _add_cylinder("CoralSpire", Vector3(x, 1.0, z), 0.06, rng.randf_range(1.4, 2.8), _material(Color("#df8d8a")), false)
				coral.rotation_degrees = Vector3(rng.randf_range(-12, 12), 0, rng.randf_range(-16, 16))
				_add_sphere("PearlBubble", Vector3(x + 0.35, 2.1, z), 0.14, _emission_material(Color("#83eaff")), false)
			_add_box("TidePool", Vector3(-11.5, 0.02, -8.0), Vector3(3.5, 0.04, 25.0), _water_material(), false)
		2:
			# Skybound Peaks: floating rock islands and wind-bent pines.
			for i in range(9):
				var x := rng.randf_range(-13.0, 13.0)
				var z := rng.randf_range(-25.0, 8.0)
				var island := _add_sphere("CloudIsland", Vector3(x, -0.15, z), rng.randf_range(1.35, 2.1), _material(Color("#d8e5ee")), false)
				island.scale = Vector3(1.35, 0.55, 1.12)
				_add_cylinder("SkyPillar", Vector3(x, -0.95, z), 0.30, 1.8, stone, false)
				_add_sphere("CloudGlow", Vector3(x, 0.9, z), 0.16, _emission_material(Color("#c9e5ff")), false)
		3:
			# Forgotten Kingdom: sandstone pillars with worn golden inlays.
			for i in range(9):
				var x := rng.randf_range(-14.0, 14.0)
				var z := rng.randf_range(-25.0, 8.0)
				var height := rng.randf_range(1.4, 3.6)
				_add_box("ForgottenPillar", Vector3(x, height * 0.5, z), Vector3(0.75, height, 0.75), stone, false)
				_add_box("PillarCapital", Vector3(x, height + 0.12, z), Vector3(1.05, 0.22, 1.05), _material(Color("#d8b77b")), false)
				_add_sphere("MemorySigil", Vector3(x, height + 0.32, z - 0.02), 0.12, _emission_material(Color("#f5c875")), false)
		4:
			# Heart of Vriksha: enormous glowing root network and celestial seed tree.
			_add_cylinder("GreatVrikshaTrunk", Vector3(0, 4.1, -34), 2.0, 9.2, bark, true)
			_add_sphere("GreatVrikshaCrown", Vector3(0, 9.5, -34), 5.3, _emission_material(Color("#a98bdc")), false).scale = Vector3(1.25, 0.85, 1.0)
			for root_i in range(8):
				var angle := TAU * float(root_i) / 8.0
				var root_mesh := _add_cylinder("VrikshaRoot", Vector3(cos(angle) * 2.1, 0.42, -34 + sin(angle) * 2.1), 0.22, 5.0, _material(Color("#987452")), false)
				root_mesh.rotation_degrees = Vector3(sin(angle) * 30.0, 0, cos(angle) * 30.0)
			for i in range(9):
				_add_sphere("VrikshaSeedLight", Vector3(randf_range(-4.0, 4.0), randf_range(1.5, 7.0), -34 + randf_range(-4.0, 4.0)), 0.15, _emission_material(Color("#f2d47b")), false)

	# A few warm points of light guide the eye without adding expensive dynamic shadows.
	_add_soft_light(Vector3(-7, 3.1, -13), WORLD_ACCENTS[world_index], 1.25, 4.5)
	_add_soft_light(Vector3(7, 2.8, -24), WORLD_ACCENTS[world_index], 1.0, 3.8)
	for fly_i in range(18):
		var fly_pos := Vector3(rng.randf_range(-13.5, 13.5), rng.randf_range(0.8, 3.2), rng.randf_range(-25.0, 9.0))
		var fly := _add_sphere("FloatingFirefly", fly_pos, rng.randf_range(0.035, 0.065), _emission_material(Color("#d7f5a2")), false)
		_register_animated(fly, rng.randf_range(0.12, 0.42), rng.randf_range(-0.35, 0.35))

func _add_stylized_tree(pos: Vector3, scale_factor: float, rng: RandomNumberGenerator) -> void:
	var trunk_mat := _material(Color("#684735"))
	if ResourceLoader.exists("res://assets/textures/bark.png"):
		trunk_mat.albedo_texture = load("res://assets/textures/bark.png")
	var trunk := _add_cylinder("AncientTreeTrunk", pos + Vector3(0, 1.55 * scale_factor, 0), 0.23 * scale_factor, 3.1 * scale_factor, trunk_mat, true)
	trunk.rotation_degrees.z = rng.randf_range(-7.0, 7.0)
	for branch_i in range(2):
		var side := -1.0 if branch_i % 2 == 0 else 1.0
		var branch := _add_cylinder("TreeBranch", pos + Vector3(side * (0.42 + branch_i * 0.08) * scale_factor, (2.2 + branch_i * 0.23) * scale_factor, 0), 0.075 * scale_factor, 1.55 * scale_factor, trunk_mat, false, 0.13 * scale_factor)
		branch.rotation_degrees = Vector3(0, 0, side * rng.randf_range(28.0, 48.0))
	var canopy_mat := _material(Color("#477c51"))
	var canopy_colors := [Color("#4b8958"), Color("#5d9a61"), Color("#39734d")]
	for canopy_i in range(4):
		var angle := TAU * float(canopy_i) / 5.0
		var radius := 0.72 * scale_factor
		var canopy := _add_sphere("TreeCanopyCluster", pos + Vector3(cos(angle) * radius, (3.05 + rng.randf_range(-0.18, 0.26)) * scale_factor, sin(angle) * radius), 0.92 * scale_factor, _material(canopy_colors[canopy_i % canopy_colors.size()]), false)
		canopy.scale = Vector3(1.12, 0.82, 1.0)
	var crown := _add_sphere("TreeCrown", pos + Vector3(0, 3.42 * scale_factor, 0), 1.0 * scale_factor, canopy_mat, false)
	crown.scale = Vector3(1.12, 0.90, 1.0)
	for leaf_i in range(1):
		var leaf := _add_sphere("GoldenLeaf", pos + Vector3(rng.randf_range(-0.65, 0.65) * scale_factor, rng.randf_range(2.7, 3.7) * scale_factor, rng.randf_range(-0.65, 0.65) * scale_factor), 0.10 * scale_factor, _emission_material(Color("#c9e58d")), false)
		leaf.scale = Vector3(0.75, 0.42, 1.35)

func _add_fern(pos: Vector3, scale_factor: float, rng: RandomNumberGenerator) -> void:
	var stem_mat := _material(Color("#39734b"))
	var stem := _add_cylinder("FernStem", pos + Vector3(0, 0.34 * scale_factor, 0), 0.035 * scale_factor, 0.72 * scale_factor, stem_mat, false, 0.045 * scale_factor)
	stem.rotation_degrees.z = rng.randf_range(-12.0, 12.0)
	for i in range(4):
		var side := -1.0 if i % 2 == 0 else 1.0
		var height := (0.13 + float(i) * 0.085) * scale_factor
		var leaf := _add_sphere("FernLeaf", pos + Vector3(side * (0.27 + 0.04 * i) * scale_factor, height, (i - 2.5) * 0.055 * scale_factor), 0.28 * scale_factor, _material(Color("#4d9b5d")), false)
		leaf.scale = Vector3(0.15, 0.055, 0.42)
		leaf.rotation_degrees.y = side * 34.0
		leaf.rotation_degrees.x = side * 22.0
	for i in range(1):
		_add_sphere("ForestBud", pos + Vector3(rng.randf_range(-0.18, 0.18), 0.14 * scale_factor, rng.randf_range(-0.18, 0.18)), 0.075 * scale_factor, _emission_material(Color("#b4e77b")), false)

func _add_rock_cluster(pos: Vector3, scale_factor: float, rng: RandomNumberGenerator) -> void:
	var palette := [Color("#827b6c"), Color("#9a8d76"), Color("#686f69")]
	for i in range(3):
		var rock := _add_sphere("MossyRock", pos + Vector3((i - 1) * 0.30 * scale_factor, 0.18 * scale_factor + (0.08 if i == 1 else 0.0), rng.randf_range(-0.15, 0.15)), rng.randf_range(0.27, 0.45) * scale_factor, _material(palette[i]), absf(pos.x) > 4.5)
		rock.scale = Vector3(rng.randf_range(0.9, 1.35), rng.randf_range(0.48, 0.82), rng.randf_range(0.85, 1.25))
		rock.rotation_degrees.y = rng.randf_range(0, 360)
	_add_sphere("MossPatch", pos + Vector3(0, 0.11 * scale_factor, 0), 0.34 * scale_factor, _material(Color("#54784d")), false).scale = Vector3(1.25, 0.16, 0.9)

func _add_mushroom_cluster(pos: Vector3, scale_factor: float, rng: RandomNumberGenerator) -> void:
	for i in range(2):
		var offset := Vector3(rng.randf_range(-0.22, 0.22), 0, rng.randf_range(-0.20, 0.20))
		var h := rng.randf_range(0.32, 0.55) * scale_factor
		_add_cylinder("GlowMushroomStem", pos + offset + Vector3(0, h * 0.45, 0), 0.055 * scale_factor, h, _material(Color("#d7d1b1")), false, 0.075 * scale_factor)
		var cap := _add_sphere("GlowMushroomCap", pos + offset + Vector3(0, h, 0), 0.20 * scale_factor, _emission_material(Color("#9edb89")), false)
		cap.scale = Vector3(1.2, 0.52, 1.1)
		_add_sphere("MushroomSpot", pos + offset + Vector3(0.05, h + 0.085 * scale_factor, -0.08), 0.045 * scale_factor, _material(Color("#e7f4bc")), false)

func _add_glow_lantern(pos: Vector3, tint: Color) -> void:
	_add_cylinder("LanternPost", pos + Vector3(0, -0.75, 0), 0.075, 1.5, _material(Color("#674a38")), false, 0.09)
	_add_box("LanternCrossbar", pos + Vector3(0, 0.05, 0), Vector3(0.95, 0.08, 0.08), _material(Color("#b68c58")), false)
	_add_cylinder("LanternTop", pos + Vector3(0, -0.12, 0), 0.18, 0.10, _material(Color("#cda86d")), false, 0.2)
	_add_sphere("LanternCore", pos + Vector3(0, -0.48, 0), 0.22, _emission_material(tint), false).scale = Vector3(0.72, 1.2, 0.72)
	_add_soft_light(pos + Vector3(0, -0.48, 0), tint, 0.65, 3.0)

func _add_soft_light(pos: Vector3, tint: Color, energy: float, range_value: float) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = tint
	light.light_energy = energy
	light.omni_range = range_value
	light.shadow_enabled = false
	world_root.add_child(light)

func _add_ornate_gate() -> void:
	var sandstone := _material(Color("#c5a77a"))
	var gold := _emission_material(Color("#e8c47c"))
	_add_box("GateLeftPillar", Vector3(-2.45, 1.5, -28), Vector3(0.75, 3.0, 0.85), sandstone, false)
	_add_box("GateRightPillar", Vector3(2.45, 1.5, -28), Vector3(0.75, 3.0, 0.85), sandstone, false)
	_add_box("GateLintel", Vector3(0, 3.05, -28), Vector3(5.7, 0.72, 0.9), sandstone, false)
	_add_box("GateGoldInlay", Vector3(0, 3.07, -28.48), Vector3(4.8, 0.10, 0.045), gold, false)
	for side in [-1.0, 1.0]:
		_add_cylinder("GateColumnBand", Vector3(side * 2.45, 2.35, -28), 0.47, 0.12, gold, false, 0.48)
		_add_sphere("GateCrownGem", Vector3(side * 2.45, 3.55, -28), 0.18, gold, false)
	for i in range(5):
		_add_sphere("GateRune", Vector3(-1.6 + i * 0.8, 2.95, -28.50), 0.055, gold, false)

func _water_material() -> StandardMaterial3D:
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.12, 0.46, 0.55, 0.78)
	water.metallic = 0.12
	water.roughness = 0.18
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.emission_enabled = true
	water.emission = Color("#246c84")
	water.emission_energy_multiplier = 0.28
	return water

func _add_shards() -> void:
	var positions := [Vector3(-8, 1.0, -4), Vector3(8, 1.0, -13), Vector3(0, 1.2, -23)]
	for i in range(3):
		if i < world_shards:
			continue
		var shard := Area3D.new()
		shard.name = "MemorySeed_" + str(i + 1)
		shard.position = positions[i]
		var mesh := _add_gem_child(shard, _emission_material(WORLD_ACCENTS[world_index]))
		mesh.rotation_degrees = Vector3(8, 45, 28)
		var halo := _add_torus_child(shard, 0.72, 0.035, _emission_material(WORLD_ACCENTS[world_index]))
		halo.rotation_degrees.x = 72
		halo.position.y = -0.08
		_register_animated(mesh, 0.14, 1.1)
		_register_animated(halo, 0.03, -0.8)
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
	_add_box_child(puzzle, Vector3(0, -0.02, 0), Vector3(3.0, 0.46, 3.0), _material(Color("#77674f")))
	_add_box_child(puzzle, Vector3(0, 0.28, 0), Vector3(2.55, 0.22, 2.55), _material(Color("#b29a72")))
	_add_cylinder_child(puzzle, Vector3(0, 0.73, 0), 0.72, 0.82, 0.72, _material(Color("#c2a77b")))
	_add_cylinder_child(puzzle, Vector3(0, 1.12, 0), 0.92, 0.92, 0.10, _emission_material(WORLD_ACCENTS[world_index]))
	var orb := _add_sphere_child(puzzle, 0.48, _emission_material(WORLD_ACCENTS[world_index]))
	orb.position.y = 1.55
	orb.scale = Vector3(0.82, 1.18, 0.82)
	var ring := _add_torus_child(puzzle, 1.08, 0.045, _emission_material(WORLD_ACCENTS[world_index]))
	ring.position.y = 1.48
	ring.rotation_degrees.x = 72
	for glyph_i in range(3):
		var angle := TAU * float(glyph_i) / 3.0
		var glyph := _add_sphere_child(puzzle, 0.095, _emission_material(Color("#fff0b2")))
		glyph.position = Vector3(cos(angle) * 1.15, 1.35, sin(angle) * 1.15)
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
		var wisp_mat := _emission_material(Color("#512b78") if is_boss else Color("#a64bba"))
		var wisp_body := _add_sphere_child(enemy, size, wisp_mat)
		wisp_body.scale = Vector3(0.82, 1.12, 0.72)
		_register_animated(enemy, 0.16 if not is_boss else 0.25, 0.42)
		var core := _add_sphere_child(enemy, size * 0.46, _emission_material(Color("#f3a7e8")))
		core.position = Vector3(0, -0.05, -size * 0.55)
		core.scale = Vector3(0.72, 0.86, 0.34)
		for eye_side in [-1.0, 1.0]:
			var eye := _add_sphere_child(enemy, size * 0.12, _emission_material(Color("#fff0bf")))
			eye.position = Vector3(eye_side * size * 0.25, size * 0.12, -size * 0.70)
			var pupil := _add_sphere_child(enemy, size * 0.055, _material(Color("#342742")))
			pupil.position = eye.position + Vector3(0, -0.01, -size * 0.09)
		for wing_side in [-1.0, 1.0]:
			var wing := _add_sphere_child(enemy, size * 0.43, _emission_material(Color("#683d90")))
			wing.position = Vector3(wing_side * size * 0.73, 0.0, 0.12)
			wing.scale = Vector3(0.48, 0.72, 0.25)
		if is_boss:
			var crown := _add_torus_child(enemy, 1.0, 0.12, _emission_material(Color("#f2d47b")))
			crown.position.y = 1.35
			for spike_i in range(5):
				var spike := _add_cylinder_child(enemy, Vector3(-0.72 + spike_i * 0.36, 1.65, 0.0), 0.02, 0.15, 0.38, _emission_material(Color("#f2d47b")))
				spike.rotation_degrees.z = -18.0 + spike_i * 8.0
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
	var ring := _add_torus_child(portal, 1.6, 0.13, _emission_material(WORLD_ACCENTS[world_index]))
	ring.rotation_degrees.x = 90
	_register_animated(ring, 0.0, 0.26)
	var inner_ring := _add_torus_child(portal, 1.35, 0.035, _emission_material(Color("#fff0c2")))
	inner_ring.rotation_degrees.x = 90
	_register_animated(inner_ring, 0.0, -0.42)
	var core := _add_sphere_child(portal, 0.8, _emission_material(Color("#e7f3ff")))
	core.scale = Vector3(0.48, 1.35, 0.16)
	_register_animated(core, 0.10, 0.22)
	for side in [-1.0, 1.0]:
		_add_cylinder_child(portal, Vector3(side * 1.72, 0, 0), 0.16, 0.22, 2.7, _material(Color("#bea17b")))
		_add_sphere_child(portal, 0.16, _emission_material(WORLD_ACCENTS[world_index])).position = Vector3(side * 1.72, 1.43, 0)
	for spark_i in range(8):
		var angle := TAU * float(spark_i) / 8.0
		var spark := _add_sphere_child(portal, 0.07, _emission_material(Color("#fff2c7")))
		spark.position = Vector3(cos(angle) * 1.45, sin(angle) * 1.45, 0.06)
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
	ui.layer = 5
	add_child(ui)
	var root := Control.new()
	ui_root = root
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	ui.add_child(root)

	var top := PanelContainer.new()
	top.name = "AdventureHUD"
	top.position = Vector2(18, 16)
	top.custom_minimum_size = Vector2(430, 96)
	top.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.085, 0.09, 0.86), Color("#9eaa79"), 1, 15))
	root.add_child(top)
	var top_box := VBoxContainer.new()
	top_box.add_theme_constant_override("separation", 4)
	top.add_child(top_box)
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 20)
	hud_label.add_theme_color_override("font_color", Color("#fff0c8"))
	top_box.add_child(hud_label)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 16)
	top_box.add_child(line)
	health_label = Label.new()
	health_label.add_theme_font_size_override("font_size", 15)
	health_label.add_theme_color_override("font_color", Color("#f5b0a0"))
	line.add_child(health_label)
	shard_label = Label.new()
	shard_label.add_theme_font_size_override("font_size", 15)
	shard_label.add_theme_color_override("font_color", Color("#d7e6a6"))
	line.add_child(shard_label)

	var story_panel := PanelContainer.new()
	story_panel.name = "StoryCaption"
	story_panel.position = Vector2(18, 124)
	story_panel.custom_minimum_size = Vector2(510, 92)
	story_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.065, 0.075, 0.78), Color("#8ea88b"), 1, 13))
	root.add_child(story_panel)
	story_label = Label.new()
	story_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_label.add_theme_font_size_override("font_size", 16)
	story_label.add_theme_color_override("font_color", Color("#fff1d2"))
	story_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	story_panel.add_child(story_label)

	prompt_label = Label.new()
	prompt_label.anchor_left = 0.5
	prompt_label.anchor_right = 0.5
	prompt_label.anchor_top = 0.78
	prompt_label.anchor_bottom = 0.78
	prompt_label.offset_left = -290
	prompt_label.offset_right = 290
	prompt_label.offset_top = -25
	prompt_label.offset_bottom = 25
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 17)
	prompt_label.add_theme_color_override("font_color", Color("#fff0b6"))
	prompt_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	prompt_label.add_theme_constant_override("shadow_offset_x", 1)
	prompt_label.add_theme_constant_override("shadow_offset_y", 2)
	root.add_child(prompt_label)
	_build_touch_controls(root)
	var pause := Button.new()
	pause.text = "Ⅱ"
	pause.position = Vector2(-72, 18)
	pause.anchor_left = 1.0
	pause.anchor_right = 1.0
	pause.custom_minimum_size = Vector2(54, 48)
	_apply_button_style(pause, Color("#23494a"), Color("#3b6861"))
	pause.pressed.connect(_toggle_pause)
	root.add_child(pause)
	_update_hud()

func _panel_style(background: Color, border_color: Color, border_width: int = 1, radius: int = 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border_color
	style.border_width_left = border_width
	style.border_width_top = border_width
	style.border_width_right = border_width
	style.border_width_bottom = border_width
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.content_margin_left = 16
	style.content_margin_top = 11
	style.content_margin_right = 16
	style.content_margin_bottom = 11
	style.shadow_color = Color(0, 0, 0, 0.22)
	style.shadow_size = 7
	return style

func _apply_button_style(button: Button, base_color: Color, hover_color: Color) -> void:
	var normal := _panel_style(base_color, Color("#edcb85"), 1, 12)
	var hover := _panel_style(hover_color, Color("#fff0c1"), 2, 12)
	var pressed := _panel_style(base_color.darkened(0.22), Color("#edcb85"), 1, 12)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color("#fff8e9"))
	button.add_theme_color_override("font_hover_color", Color("#ffffff"))
	button.add_theme_font_size_override("font_size", 14)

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
	_apply_button_style(interact_btn, Color("#9a6636"), Color("#c88c45"))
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
	_apply_button_style(b, Color(0.06, 0.19, 0.20, 0.82), Color(0.13, 0.34, 0.31, 0.94))
	b.button_down.connect(func(): Input.action_press(action))
	b.button_up.connect(func(): Input.action_release(action))
	return b

func _process(delta: float) -> void:
	animation_clock += delta
	_animate_world(delta)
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
	var parts := PackedStringArray()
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
			_play_sfx("puzzle_success")
			puzzle_active = false
			puzzle_solved = true
			hero.nature_power += 1
			_show_story("Kiri", "You remembered the rhythm! The altar awakens and Nature Pulse grows stronger. The gate is open!")
			_update_hud()
			_save_game()
		else:
			prompt_label.text = "MEMORY RIDDLE: " + str(puzzle_step) + "/3 correct — keep going!"
	else:
		_play_sfx("puzzle_fail")
		puzzle_step = 0
		_show_puzzle_prompt()
		_show_story("Kiri", "Not quite. Listen to the memory again and follow the symbols in order.")

func _on_shard_collected(body: Node3D, shard: Area3D) -> void:
	if body != hero or not is_instance_valid(shard):
		return
	world_shards += 1
	total_shards += 1
	_play_sfx("collect_seed")
	shard.queue_free()
	_show_story("Kiri", "A memory seed! The forest remembers a little more. Find the remaining seeds.")
	_update_hud()
	_save_game()

func _on_enemy_touch(body: Node3D, enemy: Node3D) -> void:
	if body == hero and is_instance_valid(enemy):
		if hero.invulnerable <= 0.0:
			_play_sfx("damage")
		hero._take_damage(1)

func hero_attack(origin: Vector3, direction: Vector3) -> void:
	_play_sfx("sword_swipe")
	_spawn_attack_arc(origin, direction)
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
	_play_sfx("magic_pulse")
	_spawn_nature_pulse()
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
	_play_sfx("world_gate")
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
		dialog.cancel_button_text = "Save & continue"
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

func _register_animated(prop: Node3D, amplitude: float = 0.08, spin_speed: float = 0.0) -> void:
	if not is_instance_valid(prop):
		return
	prop.set_meta("rest_position", prop.position)
	prop.set_meta("rest_rotation", prop.rotation)
	prop.set_meta("float_amplitude", amplitude)
	prop.set_meta("spin_speed", spin_speed)
	prop.set_meta("phase", randf() * TAU)
	animated_props.append(prop)

func _animate_world(delta: float) -> void:
	for i in range(animated_props.size() - 1, -1, -1):
		var prop := animated_props[i]
		if not is_instance_valid(prop):
			animated_props.remove_at(i)
			continue
		var rest_position: Vector3 = prop.get_meta("rest_position", prop.position)
		var rest_rotation: Vector3 = prop.get_meta("rest_rotation", prop.rotation)
		var amplitude := float(prop.get_meta("float_amplitude", 0.08))
		var spin_speed := float(prop.get_meta("spin_speed", 0.0))
		var phase := float(prop.get_meta("phase", 0.0))
		prop.position = rest_position + Vector3(0, sin(animation_clock * 2.1 + phase) * amplitude, 0)
		prop.rotation = Vector3(rest_rotation.x, rest_rotation.y + animation_clock * spin_speed, rest_rotation.z)

func _spawn_attack_arc(origin: Vector3, direction: Vector3) -> void:
	var arc := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.60
	torus.outer_radius = 0.78
	torus.rings = 24
	torus.ring_segments = 6
	arc.mesh = torus
	var mat := _emission_material(Color("#ffd889"))
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var arc_color := mat.albedo_color
	arc_color.a = 0.82
	mat.albedo_color = arc_color
	arc.material_override = mat
	arc.position = origin + direction.normalized() * 0.85
	arc.rotation_degrees.x = 90
	arc.rotation.y = atan2(-direction.x, -direction.z)
	arc.scale = Vector3(0.82, 0.82, 0.82)
	world_root.add_child(arc)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(arc, "scale", Vector3(1.65, 1.65, 1.65), 0.22)
	tween.tween_property(mat, "albedo_color:a", 0.0, 0.22)
	tween.chain().tween_callback(arc.queue_free)

func _spawn_nature_pulse() -> void:
	var pulse := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.88
	torus.outer_radius = 1.02
	torus.rings = 32
	torus.ring_segments = 8
	pulse.mesh = torus
	var mat := _emission_material(Color("#9ee46d"))
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var pulse_color := mat.albedo_color
	pulse_color.a = 0.9
	mat.albedo_color = pulse_color
	pulse.material_override = mat
	pulse.position = hero.global_position + Vector3.UP * 0.14
	pulse.scale = Vector3(0.24, 0.24, 0.24)
	world_root.add_child(pulse)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(pulse, "scale", Vector3(7.5, 7.5, 7.5), 0.58)
	tween.tween_property(mat, "albedo_color:a", 0.0, 0.58)
	tween.chain().tween_callback(pulse.queue_free)
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var mote := _add_sphere("PulseMote", hero.global_position + Vector3(cos(angle), 0.3, sin(angle)) * 0.65, 0.07, _emission_material(Color("#e7ffba")), false)
		var mote_tween := create_tween()
		mote_tween.tween_property(mote, "position", hero.global_position + Vector3(cos(angle), 0.6, sin(angle)) * 3.0, 0.42)
		mote_tween.tween_callback(mote.queue_free)

func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.84
	m.metallic = 0.02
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

func _add_cylinder(label: String, pos: Vector3, radius: float, height: float, mat: Material, collision: bool, bottom_radius: float = -1.0) -> Node3D:
	var body: Node3D = StaticBody3D.new() if collision else Node3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	var actual_bottom_radius := radius * 1.2 if bottom_radius <= 0.0 else bottom_radius
	cylinder.top_radius = radius
	cylinder.bottom_radius = actual_bottom_radius
	cylinder.height = height
	cylinder.material = mat
	mesh.mesh = cylinder
	body.add_child(mesh)
	if collision:
		var shape_node := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = maxf(radius, actual_bottom_radius)
		shape.height = height
		shape_node.shape = shape
		body.add_child(shape_node)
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
	if collision:
		var shape_node := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = radius
		shape_node.shape = shape
		body.add_child(shape_node)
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


func _add_cylinder_child(parent: Node3D, pos: Vector3, top_radius: float, bottom_radius: float, height: float, mat: Material) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = top_radius
	cylinder.bottom_radius = bottom_radius
	cylinder.height = height
	cylinder.radial_segments = 20
	mesh.mesh = cylinder
	mesh.material_override = mat
	mesh.position = pos
	parent.add_child(mesh)
	return mesh

func _add_gem_child(parent: Node3D, mat: Material) -> Node3D:
	var root := Node3D.new()
	root.name = "MemorySeedGem"
	parent.add_child(root)
	_add_cylinder_child(root, Vector3(0, 0.19, 0), 0.0, 0.28, 0.42, mat)
	_add_cylinder_child(root, Vector3(0, -0.19, 0), 0.28, 0.0, 0.42, mat)
	var core := _add_sphere_child(root, 0.10, _emission_material(Color("#fff1c6")))
	core.scale = Vector3(0.75, 1.25, 0.75)
	return root
