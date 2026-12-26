extends Node3D

# --- Room & Player Constants ---
const ROOM_SIZE := 14.0
const ROOM_CENTER := Vector3(ROOM_SIZE / 2.0, 0.0, ROOM_SIZE / 2.0)
const PLAYER_RADIUS := 0.4
const PLAYER_SPEED := 5.8
const PLAYER_DODGE_SPEED := 14.5
const PLAYER_DODGE_DURATION := 0.22
const PLAYER_DODGE_COOLDOWN := 0.60
const PLAYER_MAX_HP := 5
const PLAYER_INVULN_DURATION := 0.85
const SAVE_PATH := "user://save.cfg"

# --- Combat ("Differentiate" & "Integrate") ---
const DIFF_COOLDOWN := 0.18
const DIFF_DAMAGE := 10.0
const INT_COOLDOWN := 0.72
const INT_DAMAGE := 40.0

# --- Shared Assets ---
const PLAYER_MODEL := "res://assets/models/environment/character-human.glb"
const FLOOR_MODEL := "res://assets/models/environment/floor.glb"
const FLOOR_DETAIL_MODEL := "res://assets/models/environment/floor-detail.glb"
const WALL_MODEL := "res://assets/models/environment/wall.glb"
const COLUMN_MODEL := "res://assets/models/environment/column.glb"
const CHEST_MODEL := "res://assets/models/environment/chest.glb"
const COIN_MODEL := "res://assets/models/environment/coin.glb"
const KEY_MODEL := "res://assets/models/environment/key.glb"
const POT_MODEL := "res://assets/models/environment/pot.glb"
const BANNER_MODEL := "res://assets/models/environment/banner.glb"
const SHIELD_MODEL := "res://assets/models/environment/shield-rectangle.glb"
const SWORD_MODEL := "res://assets/models/environment/weapon-sword.glb"
const BARREL_MODEL := "res://assets/models/environment/barrel.glb"
const ROCKS_MODEL := "res://assets/models/environment/rocks.glb"
const TRAP_MODEL := "res://assets/models/environment/trap.glb"
const SPEAR_MODEL := "res://assets/models/environment/weapon-spear.glb"
const POTION_MODEL := "res://assets/models/environment/potion.glb"
const STONES_MODEL := "res://assets/models/environment/stones.glb"
const WALL_HALF_MODEL := "res://assets/models/environment/wall-half.glb"
const WALL_OPEN_MODEL := "res://assets/models/environment/wall-opening.glb"
const WOOD_MODEL := "res://assets/models/environment/wood-support.glb"
const GATE_MODEL := "res://assets/models/environment/gate.glb"
const STAIRS_MODEL := "res://assets/models/environment/stairs.glb"
const TITLE_LOGO_PATH := "res://assets/ui/title_logo.png"

enum GamePhase { TITLE, INTRO, PLAYING, PEACE }
enum DemonState { CHASE, TELEGRAPH, LUNGE, RECOVER, AWARENESS, ABSORBED }

# --- Six Bosses (matched directly to existing assets) ---
const BOSSES := [
	{
		"numeral": "I",
		"name": "GREED",
		"model": "res://assets/models/characters/Skeleton_Minion.glb",
		"scale": 0.78,
		"hp": 300.0,
		"chase_speed": 2.7,
		"lunge_speed": 10.5,
		"attack_range": 3.6,
		"telegraph": 0.55,
		"lunge_time": 0.30,
		"recover": 0.65,
		"mode": "lunge",
		"bg_color": Color(0.06, 0.05, 0.07),
		"ambient": Color(0.32, 0.27, 0.20),
		"key_light": Color(1.0, 0.78, 0.30),
		"bar_color": Color(0.95, 0.68, 0.22),
		"tint": Color(1.0, 1.0, 1.0),
		"anims": {"idle": "Idle", "combat": "Idle_Combat", "move": "Running_A", "attack": "1H_Melee_Attack_Chop", "death": "Death_A"},
		"props": [
			[CHEST_MODEL, Vector3(3.2, 0, 1.1), 20.0, Vector3.ONE * 1.4],
			[CHEST_MODEL, Vector3(10.8, 0, 1.1), -25.0, Vector3.ONE * 1.4],
			[CHEST_MODEL, Vector3(7.0, 0, 0.9), 0.0, Vector3.ONE * 1.6],
			[POT_MODEL, Vector3(2.2, 0, 1.8), 10.0, Vector3.ONE * 1.3],
			[POT_MODEL, Vector3(11.7, 0, 1.9), -35.0, Vector3.ONE * 1.25],
			[COIN_MODEL, Vector3(4.2, 0, 1.7), 15.0, Vector3.ONE * 1.1],
			[COIN_MODEL, Vector3(9.7, 0, 1.6), -40.0, Vector3.ONE * 1.1],
			[COIN_MODEL, Vector3(5.9, 0, 1.6), 5.0, Vector3.ONE * 1.2],
			[KEY_MODEL, Vector3(8.1, 0, 1.7), 45.0, Vector3.ONE * 1.1],
		],
	},
	{
		"numeral": "II",
		"name": "PRIDE",
		"model": "res://assets/models/characters/Skeleton_Warrior.glb",
		"scale": 0.86,
		"hp": 420.0,
		"chase_speed": 2.4,
		"lunge_speed": 11.8,
		"attack_range": 4.2,
		"telegraph": 0.58,
		"lunge_time": 0.34,
		"recover": 0.62,
		"mode": "lunge",
		"bg_color": Color(0.08, 0.04, 0.05),
		"ambient": Color(0.36, 0.24, 0.20),
		"key_light": Color(1.0, 0.50, 0.28),
		"bar_color": Color(0.95, 0.38, 0.24),
		"tint": Color(1.0, 0.92, 0.82),
		"anims": {"idle": "Idle", "combat": "Idle_Combat", "move": "Running_A", "attack": "1H_Melee_Attack_Slice_Horizontal", "death": "Death_A"},
		"props": [
			[BANNER_MODEL, Vector3(3.0, 0.5, 0.6), 0.0, Vector3.ONE * 1.5],
			[BANNER_MODEL, Vector3(7.0, 0.5, 0.6), 0.0, Vector3.ONE * 1.6],
			[BANNER_MODEL, Vector3(11.0, 0.5, 0.6), 0.0, Vector3.ONE * 1.5],
			[SHIELD_MODEL, Vector3(2.4, 0, 1.6), 25.0, Vector3.ONE * 1.3],
			[SHIELD_MODEL, Vector3(11.6, 0, 1.6), -25.0, Vector3.ONE * 1.3],
			[SWORD_MODEL, Vector3(5.2, 0, 1.4), 15.0, Vector3.ONE * 1.2],
			[SWORD_MODEL, Vector3(8.8, 0, 1.4), -15.0, Vector3.ONE * 1.2],
		],
	},
	{
		"numeral": "III",
		"name": "ANGER",
		"model": "res://assets/models/environment/character-orc.glb",
		"scale": 1.65,
		"hp": 520.0,
		"chase_speed": 3.5,
		"lunge_speed": 13.5,
		"attack_range": 4.4,
		"telegraph": 0.44,
		"lunge_time": 0.32,
		"recover": 0.48,
		"mode": "lunge",
		"bg_color": Color(0.10, 0.03, 0.03),
		"ambient": Color(0.40, 0.18, 0.16),
		"key_light": Color(1.0, 0.28, 0.22),
		"bar_color": Color(0.95, 0.22, 0.18),
		"tint": Color(1.0, 0.85, 0.82),
		"anims": {"idle": "idle", "combat": "idle", "move": "sprint", "attack": "attack-melee-right", "death": "die"},
		"props": [
			[BARREL_MODEL, Vector3(2.2, 0, 1.5), 10.0, Vector3.ONE * 1.3],
			[BARREL_MODEL, Vector3(11.8, 0, 1.5), -20.0, Vector3.ONE * 1.3],
			[ROCKS_MODEL, Vector3(4.0, 0, 1.2), 35.0, Vector3.ONE * 1.4],
			[ROCKS_MODEL, Vector3(10.0, 0, 1.2), -15.0, Vector3.ONE * 1.4],
			[TRAP_MODEL, Vector3(2.2, 0, 7.0), 0.0, Vector3.ONE * 1.2],
			[TRAP_MODEL, Vector3(11.8, 0, 7.0), 0.0, Vector3.ONE * 1.2],
			[SPEAR_MODEL, Vector3(7.0, 0, 1.2), 0.0, Vector3.ONE * 1.4],
		],
	},
	{
		"numeral": "IV",
		"name": "DELUSION",
		"model": "res://assets/models/characters/Skeleton_Mage.glb",
		"scale": 0.82,
		"hp": 580.0,
		"chase_speed": 2.3,
		"lunge_speed": 7.5,
		"attack_range": 9.5,
		"telegraph": 0.52,
		"lunge_time": 0.22,
		"recover": 0.85,
		"mode": "ranged",
		"projectile_color": Color(0.75, 0.40, 1.0),
		"projectile_count": 3,
		"bg_color": Color(0.06, 0.04, 0.10),
		"ambient": Color(0.28, 0.22, 0.40),
		"key_light": Color(0.72, 0.42, 1.0),
		"bar_color": Color(0.72, 0.42, 1.0),
		"tint": Color(0.92, 0.82, 1.0),
		"anims": {"idle": "Idle", "combat": "Idle_Combat", "move": "Running_A", "attack": "Spellcast_Shoot", "death": "Death_A"},
		"props": [
			[POTION_MODEL, Vector3(3.0, 0, 1.4), 0.0, Vector3.ONE * 1.6],
			[POTION_MODEL, Vector3(11.0, 0, 1.4), 15.0, Vector3.ONE * 1.6],
			[STONES_MODEL, Vector3(5.0, 0, 1.2), 25.0, Vector3.ONE * 1.5],
			[STONES_MODEL, Vector3(9.0, 0, 1.2), -20.0, Vector3.ONE * 1.5],
			[COLUMN_MODEL, Vector3(4.0, 0, 4.5), 0.0, Vector3(0.9, 1.8, 0.9)],
			[COLUMN_MODEL, Vector3(10.0, 0, 4.5), 0.0, Vector3(0.9, 1.8, 0.9)],
		],
	},
	{
		"numeral": "V",
		"name": "SUSPICION",
		"model": "res://assets/models/characters/Skeleton_Rogue.glb",
		"scale": 0.80,
		"hp": 650.0,
		"chase_speed": 4.0,
		"lunge_speed": 14.0,
		"attack_range": 4.6,
		"telegraph": 0.36,
		"lunge_time": 0.28,
		"recover": 0.45,
		"mode": "lunge",
		"bg_color": Color(0.03, 0.07, 0.08),
		"ambient": Color(0.18, 0.32, 0.32),
		"key_light": Color(0.32, 0.92, 0.82),
		"bar_color": Color(0.28, 0.88, 0.78),
		"tint": Color(0.80, 1.0, 0.96),
		"anims": {"idle": "Idle", "combat": "Idle_Combat", "move": "Running_A", "attack": "1H_Melee_Attack_Stab", "death": "Death_A"},
		"props": [
			[WALL_HALF_MODEL, Vector3(3.2, 0, 5.2), 0.0, Vector3(1.1, 1.6, 1.0)],
			[WALL_HALF_MODEL, Vector3(10.8, 0, 5.2), 0.0, Vector3(1.1, 1.6, 1.0)],
			[WALL_OPEN_MODEL, Vector3(7.0, 0, 1.0), 0.0, Vector3(1.4, 1.8, 1.0)],
			[WOOD_MODEL, Vector3(2.5, 0, 1.8), 15.0, Vector3.ONE * 1.4],
			[WOOD_MODEL, Vector3(11.5, 0, 1.8), -15.0, Vector3.ONE * 1.4],
		],
	},
	{
		"numeral": "VI",
		"name": "KARMA",
		"model": "res://assets/models/environment/character-human.glb",
		"scale": 1.85,
		"hp": 800.0,
		"chase_speed": 3.0,
		"lunge_speed": 12.2,
		"attack_range": 6.8,
		"telegraph": 0.45,
		"lunge_time": 0.28,
		"recover": 0.58,
		"mode": "hybrid",
		"projectile_color": Color(0.92, 0.95, 1.0),
		"projectile_count": 3,
		"bg_color": Color(0.11, 0.11, 0.13),
		"ambient": Color(0.45, 0.45, 0.50),
		"key_light": Color(0.95, 0.96, 1.0),
		"bar_color": Color(0.92, 0.94, 0.98),
		"tint": Color(0.28, 0.28, 0.34),
		"anims": {"idle": "idle", "combat": "holding-both", "move": "sprint", "attack": "holding-both-shoot", "death": "die"},
		"props": [
			[GATE_MODEL, Vector3(7.0, 0, 0.6), 0.0, Vector3.ONE * 2.0],
			[STAIRS_MODEL, Vector3(7.0, 0, 1.6), 0.0, Vector3(1.8, 0.9, 1.2)],
		],
	},
]

const INTRO_BEATS := [
	{
		"duration": 4.2,
		"text": "He was taught that pain is something you lock away.\nSo he never cried.",
		"cam_pos": Vector3(7.0, 3.0, 11.8),
		"look_at": Vector3(7.0, 0.8, 7.0),
	},
	{
		"duration": 4.8,
		"text": "What should have broken him grew teeth in the dark.\nGreed. Pride. Anger. Delusion. Suspicion. Karma.",
		"cam_pos": Vector3(11.0, 6.2, 12.6),
		"look_at": Vector3(7.0, 0.8, 6.5),
	},
	{
		"duration": 5.0,
		"text": "To pass through, he uses two shots:\nDifferentiate (Left-Click) to chip the dark apart.\nIntegrate (Right-Click) to strike hard and take it back.",
		"cam_pos": Vector3(4.2, 3.4, 11.0),
		"look_at": Vector3(7.0, 0.8, 4.8),
	},
	{
		"duration": 4.4,
		"text": "Reach each demon's Awareness and walk inside to absorb it.\nAt the end of the sixth room, there is no victory — only peace.",
		"cam_pos": Vector3(7.0, 14.5, 17.2),
		"look_at": Vector3(7.0, 0.3, 6.6),
	},
]

const PEACE_BEATS := [
	{
		"text": "When the last shadow fell, the noise stopped.\nThe gate was no longer locked.",
		"cam_pos": Vector3(7.0, 4.2, 13.0),
		"look_at": Vector3(7.0, 0.9, 3.0),
	},
	{
		"text": "Standing in the stillness was someone he had forgotten how to meet.\nA gentle woman bathed in warm light. Her name was Peace.",
		"cam_pos": Vector3(9.4, 2.5, 6.8),
		"look_at": Vector3(7.0, 0.9, 3.0),
	},
	{
		"text": "He didn't have to fight her. He didn't have to hold it in.\nFor the first time, he stepped close — and let himself cry.",
		"cam_pos": Vector3(4.6, 2.4, 6.2),
		"look_at": Vector3(7.0, 0.85, 3.6),
	},
	{
		"text": "Now they stay together in the quiet that remains.\nMAN MAY CRY — Forever in Peace.",
		"cam_pos": Vector3(7.0, 6.8, 12.2),
		"look_at": Vector3(7.0, 0.8, 3.6),
	},
]

# --- Persistent Nodes ---
var world_env: Environment
var camera: Camera3D
var camera_base_pos: Vector3
var room_root: Node3D
var player: CharacterBody3D
var player_model: Node3D
var player_anim: AnimationPlayer

# --- Per-Room Nodes ---
var demon: CharacterBody3D
var demon_model: Node3D
var demon_anim: AnimationPlayer
var telegraph_ring: MeshInstance3D
var awareness_orb: Node3D

# --- Intro & Peace Nodes ---
var intro_orbs: Array[Node3D] = []
var intro_beam_fired_left := false
var intro_beam_fired_right := false
var intro_beat_index := 0
var intro_beat_timer := 0.0
var intro_total_time := 0.0

var peace_character: Node3D
var peace_anim: AnimationPlayer
var peace_halo: MeshInstance3D
var peace_beat_index := 0
var peace_time := 0.0

# --- HUD / Overlays ---
var title_panel: Control
var continue_btn: Button
var intro_ui: Control
var intro_label: Label
var intro_next_btn: Button
var intro_beat_index_label: Label
var boss_box: VBoxContainer
var boss_name_label: Label
var boss_hp_bar: ProgressBar
var player_hud_box: VBoxContainer
var hp_label: Label
var stats_label: Label
var controls_label: Label
var status_panel: PanelContainer
var status_label: Label

# --- Progression / Save State ---
var game_phase := GamePhase.TITLE
var current_boss_index := 0
var saved_boss_index := 0
var saved_damage_mult := 1.0
var has_save := false
var transition_timer := 0.0
var damage_multiplier := 1.0
var title_time := 0.0

# --- Player State ---
var player_hp := PLAYER_MAX_HP
var player_alive := true
var aim_dir := Vector3(0, 0, -1)
var fire_cooldown := 0.0
var action_anim_timer := 0.0
var dodge_timer := 0.0
var dodge_cooldown_timer := 0.0
var dodge_dir := Vector3.ZERO
var invuln_timer := 0.0
var hit_flash_timer := 0.0

# --- Demon State ---
var boss_cfg: Dictionary = {}
var demon_hp := 300.0
var demon_state := DemonState.CHASE
var demon_state_timer := 0.0
var demon_lunge_dir := Vector3.ZERO
var demon_hit_flash_timer := 0.0
var demon_dealt_damage := false
var hybrid_turn := 0

# --- Feel / FX ---
var shake_strength := 0.0
var active_tracers: Array[Dictionary] = []
var active_projectiles: Array[Dictionary] = []
var orb_bob_time := 0.0
var status_timer := 0.0


func _ready() -> void:
	_load_save()
	build_environment()
	build_floor_and_wall_colliders()
	build_camera()
	build_player()
	build_hud()
	enter_title_screen()


func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		saved_boss_index = int(cfg.get_value("progress", "boss_index", 0))
		saved_damage_mult = float(cfg.get_value("progress", "damage_multiplier", 1.0))
		has_save = saved_boss_index > 0 and saved_boss_index < BOSSES.size()
	else:
		has_save = false


func _write_save(boss_index: int, mult: float) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "boss_index", boss_index)
	cfg.set_value("progress", "damage_multiplier", mult)
	cfg.save(SAVE_PATH)
	saved_boss_index = boss_index
	saved_damage_mult = mult
	has_save = boss_index > 0 and boss_index < BOSSES.size()


func build_environment() -> void:
	var we := WorldEnvironment.new()
	world_env = Environment.new()
	world_env.background_mode = Environment.BG_COLOR
	world_env.background_color = Color(0.05, 0.05, 0.08)
	world_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world_env.ambient_light_color = Color(0.28, 0.28, 0.36)
	world_env.ambient_light_energy = 0.72
	world_env.glow_enabled = true
	world_env.glow_intensity = 0.48
	world_env.glow_bloom = 0.16
	we.environment = world_env
	add_child(we)


func build_floor_and_wall_colliders() -> void:
	var floor_scene: PackedScene = load(FLOOR_MODEL)
	var floor_detail_scene: PackedScene = load(FLOOR_DETAIL_MODEL)
	var wall_scene: PackedScene = load(WALL_MODEL)
	var size_i := int(ROOM_SIZE)

	for x in size_i:
		for z in size_i:
			var use_detail := ((x * 7 + z * 13) % 11 == 0)
			var tile: Node3D = (floor_detail_scene if use_detail else floor_scene).instantiate()
			tile.position = Vector3(x + 0.5, 0.0, z + 0.5)
			add_child(tile)

	var floor_body := StaticBody3D.new()
	var floor_col := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(ROOM_SIZE + 2.0, 1.0, ROOM_SIZE + 2.0)
	floor_col.shape = floor_box
	floor_col.position = Vector3(ROOM_SIZE / 2.0, -0.5, ROOM_SIZE / 2.0)
	floor_body.add_child(floor_col)
	add_child(floor_body)

	var wall_height_scale := 2.0
	for i in size_i:
		_place_wall(wall_scene, Vector3(i + 0.5, 0.0, -0.5), wall_height_scale)
		_place_wall(wall_scene, Vector3(i + 0.5, 0.0, ROOM_SIZE + 0.5), wall_height_scale)
		_place_wall(wall_scene, Vector3(-0.5, 0.0, i + 0.5), wall_height_scale)
		_place_wall(wall_scene, Vector3(ROOM_SIZE + 0.5, 0.0, i + 0.5), wall_height_scale)

	for cx in [-0.5, ROOM_SIZE + 0.5]:
		for cz in [-0.5, ROOM_SIZE + 0.5]:
			_place_wall(wall_scene, Vector3(cx, 0.0, cz), wall_height_scale)

	_add_wall_collider(Vector3(ROOM_SIZE / 2.0, 1.5, -0.5), Vector3(ROOM_SIZE + 2.0, 3.0, 1.0))
	_add_wall_collider(Vector3(ROOM_SIZE / 2.0, 1.5, ROOM_SIZE + 0.5), Vector3(ROOM_SIZE + 2.0, 3.0, 1.0))
	_add_wall_collider(Vector3(-0.5, 1.5, ROOM_SIZE / 2.0), Vector3(1.0, 3.0, ROOM_SIZE + 2.0))
	_add_wall_collider(Vector3(ROOM_SIZE + 0.5, 1.5, ROOM_SIZE / 2.0), Vector3(1.0, 3.0, ROOM_SIZE + 2.0))

	var col_scene: PackedScene = load(COLUMN_MODEL)
	for pos in [
		Vector3(1.2, 0, 1.2),
		Vector3(ROOM_SIZE - 1.2, 0, 1.2),
		Vector3(1.2, 0, ROOM_SIZE - 1.2),
		Vector3(ROOM_SIZE - 1.2, 0, ROOM_SIZE - 1.2),
	]:
		var col: Node3D = col_scene.instantiate()
		col.position = pos
		col.scale = Vector3(1.2, 2.0, 1.2)
		add_child(col)


func _place_wall(wall_scene: PackedScene, pos: Vector3, y_scale: float) -> void:
	var wall: Node3D = wall_scene.instantiate()
	wall.position = pos
	wall.scale = Vector3(1.0, y_scale, 1.0)
	add_child(wall)


func _add_wall_collider(pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	col.position = pos
	body.add_child(col)
	add_child(body)


func build_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 48.0
	add_child(camera)
	camera_base_pos = Vector3(ROOM_CENTER.x, 14.5, ROOM_SIZE + 3.2)
	camera.position = camera_base_pos
	camera.look_at(ROOM_CENTER + Vector3(0, 0.3, -0.4))


func build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(ROOM_CENTER.x, 0.0, ROOM_SIZE - 2.5)
	add_child(player)

	player_model = (load(PLAYER_MODEL) as PackedScene).instantiate()
	player_model.scale = Vector3.ONE * 1.35
	player.add_child(player_model)

	player_anim = player_model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if player_anim:
		_set_loop(player_anim, "idle")
		_set_loop(player_anim, "walk")
		_set_loop(player_anim, "sprint")
		_set_loop(player_anim, "sit")
		player_anim.play("idle")

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = PLAYER_RADIUS
	cap.height = 1.1
	col.shape = cap
	col.position = Vector3(0.0, 0.55, 0.0)
	player.add_child(col)


func _make_dark_panel_style(bg_alpha := 0.78, corner := 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.04, 0.07, bg_alpha)
	sb.border_color = Color(0.88, 0.78, 0.56, 0.35)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(corner)
	sb.content_margin_left = 26
	sb.content_margin_right = 26
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	return sb


func _style_readable_label(lbl: Label, size: int, color := Color(0.98, 0.96, 0.90)) -> void:
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.04, 0.95))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.65))
	lbl.add_theme_constant_override("shadow_offset_y", 2)


func build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	# --- Gameplay HUD ---
	boss_box = VBoxContainer.new()
	boss_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	boss_box.position = Vector2(-210, 22)
	boss_box.custom_minimum_size = Vector2(420, 60)
	boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(boss_box)

	boss_name_label = Label.new()
	boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_readable_label(boss_name_label, 22, Color(1.0, 0.92, 0.72))
	boss_box.add_child(boss_name_label)

	boss_hp_bar = ProgressBar.new()
	boss_hp_bar.show_percentage = false
	boss_hp_bar.custom_minimum_size = Vector2(420, 16)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.10, 0.09, 0.12, 0.88)
	boss_hp_bar.add_theme_stylebox_override("background", bg)
	boss_box.add_child(boss_hp_bar)

	player_hud_box = VBoxContainer.new()
	player_hud_box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	player_hud_box.position = Vector2(28, -86)
	player_hud_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(player_hud_box)

	hp_label = Label.new()
	_style_readable_label(hp_label, 22)
	player_hud_box.add_child(hp_label)

	stats_label = Label.new()
	_style_readable_label(stats_label, 15, Color(0.84, 0.90, 0.98))
	player_hud_box.add_child(stats_label)

	controls_label = Label.new()
	controls_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	controls_label.position = Vector2(-540, -48)
	controls_label.custom_minimum_size = Vector2(512, 28)
	controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	controls_label.text = "WASD/Arrows: Move  |  LMB: Differentiate  |  RMB: Integrate  |  Space: Dodge  |  R: Restart"
	_style_readable_label(controls_label, 13, Color(0.90, 0.90, 0.94))
	root.add_child(controls_label)

	# --- High-contrast centered status banner (readable on every room) ---
	var center_holder := CenterContainer.new()
	center_holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	center_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center_holder)

	status_panel = PanelContainer.new()
	status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_panel.add_theme_stylebox_override("panel", _make_dark_panel_style(0.78, 12))
	status_panel.visible = false
	center_holder.add_child(status_panel)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_readable_label(status_label, 30, Color(1.0, 0.97, 0.90))
	status_panel.add_child(status_label)

	# --- Title Screen Overlay ---
	title_panel = Control.new()
	title_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(title_panel)

	var title_center := CenterContainer.new()
	title_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	title_panel.add_child(title_center)

	var title_vbox := VBoxContainer.new()
	title_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	title_vbox.add_theme_constant_override("separation", 16)
	title_center.add_child(title_vbox)

	var logo_rect := TextureRect.new()
	logo_rect.texture = load(TITLE_LOGO_PATH)
	logo_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo_rect.custom_minimum_size = Vector2(680, 240)
	logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_vbox.add_child(logo_rect)

	var subtitle := Label.new()
	subtitle.text = "Six rooms. Six demons. No tears."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_readable_label(subtitle, 19, Color(0.92, 0.90, 0.86))
	title_vbox.add_child(subtitle)

	var btn_box := VBoxContainer.new()
	btn_box.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_box.add_theme_constant_override("separation", 12)
	title_vbox.add_child(btn_box)

	var start_wrap := CenterContainer.new()
	btn_box.add_child(start_wrap)
	var start_btn := _make_menu_button("START")
	start_btn.pressed.connect(_on_start_pressed)
	start_wrap.add_child(start_btn)

	var cont_wrap := CenterContainer.new()
	btn_box.add_child(cont_wrap)
	continue_btn = _make_menu_button("CONTINUE")
	continue_btn.pressed.connect(_on_continue_pressed)
	cont_wrap.add_child(continue_btn)

	# --- Story Intro Subtitle + Skip ---
	intro_ui = Control.new()
	intro_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	intro_ui.visible = false
	root.add_child(intro_ui)

	var intro_bottom := VBoxContainer.new()
	intro_bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	intro_bottom.offset_top = -170
	intro_bottom.offset_bottom = -34
	intro_bottom.offset_left = 120
	intro_bottom.offset_right = -120
	intro_bottom.alignment = BoxContainer.ALIGNMENT_END
	intro_bottom.add_theme_constant_override("separation", 10)
	intro_ui.add_child(intro_bottom)

	var intro_panel := PanelContainer.new()
	intro_panel.add_theme_stylebox_override("panel", _make_dark_panel_style(0.80, 10))
	intro_bottom.add_child(intro_panel)

	intro_label = Label.new()
	intro_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_style_readable_label(intro_label, 21, Color(0.98, 0.96, 0.90))
	intro_panel.add_child(intro_label)

	var skip_row := HBoxContainer.new()
	skip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	skip_row.add_theme_constant_override("separation", 14)
	intro_bottom.add_child(skip_row)

	intro_beat_index_label = Label.new()
	_style_readable_label(intro_beat_index_label, 14, Color(0.82, 0.84, 0.90))
	skip_row.add_child(intro_beat_index_label)

	intro_next_btn = _make_menu_button("Next  (Enter / Space)")
	intro_next_btn.custom_minimum_size = Vector2(240, 38)
	intro_next_btn.add_theme_font_size_override("font_size", 16)
	intro_next_btn.pressed.connect(_on_story_next_pressed)
	skip_row.add_child(intro_next_btn)

	var skip_btn := Button.new()
	skip_btn.text = "Skip"
	skip_btn.custom_minimum_size = Vector2(100, 38)
	skip_btn.pressed.connect(_on_story_skip_pressed)
	skip_row.add_child(skip_btn)


func _make_menu_button(label_text: String) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(260, 46)
	btn.add_theme_font_size_override("font_size", 20)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.14, 0.13, 0.18, 0.92)
	normal.border_color = Color(0.92, 0.80, 0.55, 0.65)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(8)
	var hover := normal.duplicate()
	hover.bg_color = Color(0.24, 0.21, 0.26, 0.96)
	hover.border_color = Color(1.0, 0.88, 0.60, 1.0)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_color_override("font_color", Color(1.0, 0.96, 0.88))
	return btn


func _set_gameplay_hud_visible(show_hud: bool) -> void:
	if boss_box:
		boss_box.visible = show_hud
	if player_hud_box:
		player_hud_box.visible = show_hud
	if controls_label:
		controls_label.visible = show_hud


func enter_title_screen() -> void:
	_clear_room()
	game_phase = GamePhase.TITLE
	player_alive = true
	player_hp = PLAYER_MAX_HP
	title_time = 0.0

	room_root = Node3D.new()
	room_root.name = "TitleRoom"
	add_child(room_root)

	world_env.background_color = Color(0.05, 0.05, 0.08)
	world_env.ambient_light_color = Color(0.28, 0.28, 0.36)
	world_env.ambient_light_energy = 0.72

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -32, 0)
	sun.light_color = Color(0.88, 0.92, 1.0)
	sun.light_energy = 0.95
	room_root.add_child(sun)

	var gate: Node3D = (load(GATE_MODEL) as PackedScene).instantiate()
	gate.position = Vector3(ROOM_CENTER.x, 0, 0.8)
	gate.scale = Vector3.ONE * 2.0
	room_root.add_child(gate)

	var spot := OmniLight3D.new()
	spot.position = Vector3(ROOM_CENTER.x, 2.8, ROOM_CENTER.z + 1.0)
	spot.light_color = Color(1.0, 0.86, 0.62)
	spot.light_energy = 2.0
	spot.omni_range = 9.0
	room_root.add_child(spot)

	player.position = Vector3(ROOM_CENTER.x, 0.0, ROOM_CENTER.z)
	player.rotation.y = 0.0
	player.velocity = Vector3.ZERO
	_play_if_exists(player_anim, "idle")

	_set_gameplay_hud_visible(false)
	status_panel.visible = false
	intro_ui.visible = false
	title_panel.visible = true

	if has_save:
		continue_btn.disabled = false
		continue_btn.text = "CONTINUE (%s. %s)" % [BOSSES[saved_boss_index]["numeral"], BOSSES[saved_boss_index]["name"].capitalize()]
	else:
		continue_btn.disabled = true
		continue_btn.text = "CONTINUE"


func _on_start_pressed() -> void:
	damage_multiplier = 1.0
	player_hp = PLAYER_MAX_HP
	player_alive = true
	_write_save(0, 1.0)
	title_panel.visible = false
	start_story_intro()


func _on_continue_pressed() -> void:
	if not has_save:
		return
	damage_multiplier = saved_damage_mult
	player_hp = PLAYER_MAX_HP
	player_alive = true
	title_panel.visible = false
	game_phase = GamePhase.PLAYING
	_set_gameplay_hud_visible(true)
	load_room(saved_boss_index)


func start_story_intro() -> void:
	_clear_room()
	game_phase = GamePhase.INTRO
	intro_beat_index = 0
	intro_beat_timer = 0.0
	intro_total_time = 0.0
	intro_beam_fired_left = false
	intro_beam_fired_right = false
	intro_orbs.clear()

	room_root = Node3D.new()
	room_root.name = "IntroRoom"
	add_child(room_root)

	world_env.background_color = Color(0.04, 0.04, 0.07)
	world_env.ambient_light_color = Color(0.24, 0.24, 0.34)
	world_env.ambient_light_energy = 0.65

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -25, 0)
	sun.light_color = Color(0.85, 0.90, 1.0)
	sun.light_energy = 0.75
	room_root.add_child(sun)

	var man_light := OmniLight3D.new()
	man_light.position = Vector3(ROOM_CENTER.x, 2.6, ROOM_CENTER.z + 1.2)
	man_light.light_color = Color(0.95, 0.90, 0.80)
	man_light.light_energy = 1.9
	man_light.omni_range = 8.0
	room_root.add_child(man_light)

	# Spawn 6 glowing spirit orbs representing the six demons (hidden until Beat 2)
	var orb_colors := [
		Color(1.0, 0.78, 0.30),
		Color(1.0, 0.45, 0.26),
		Color(1.0, 0.22, 0.18),
		Color(0.72, 0.42, 1.0),
		Color(0.30, 0.92, 0.82),
		Color(0.95, 0.96, 1.0),
	]
	for i in orb_colors.size():
		var angle := (TAU / orb_colors.size()) * i - PI / 2.0
		var orb := Node3D.new()
		orb.position = Vector3(ROOM_CENTER.x + cos(angle) * 3.8, 1.1, ROOM_CENTER.z + sin(angle) * 3.2)
		var mi := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = 0.28
		sp.height = 0.56
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = orb_colors[i]
		mat.emission_enabled = true
		mat.emission = orb_colors[i]
		mat.emission_energy_multiplier = 2.8
		sp.material = mat
		mi.mesh = sp
		orb.add_child(mi)
		var l := OmniLight3D.new()
		l.light_color = orb_colors[i]
		l.light_energy = 1.5
		l.omni_range = 5.0
		orb.add_child(l)
		orb.scale = Vector3.ONE * 0.001
		room_root.add_child(orb)
		intro_orbs.append(orb)

	player.position = Vector3(ROOM_CENTER.x, 0.0, ROOM_CENTER.z)
	player.rotation.y = PI
	_play_if_exists(player_anim, "idle")

	_set_gameplay_hud_visible(false)
	status_panel.visible = false
	intro_ui.visible = true
	_refresh_intro_ui()


func _refresh_intro_ui() -> void:
	intro_label.text = INTRO_BEATS[intro_beat_index]["text"]
	intro_beat_index_label.text = "%d / %d" % [intro_beat_index + 1, INTRO_BEATS.size()]
	if intro_beat_index + 1 < INTRO_BEATS.size():
		intro_next_btn.text = "Next  (Enter / Space)"
	else:
		intro_next_btn.text = "Begin  (Enter / Space)"


func _advance_intro_beat() -> void:
	intro_beat_index += 1
	intro_beat_timer = 0.0
	if intro_beat_index >= INTRO_BEATS.size():
		_finish_intro()
	else:
		_refresh_intro_ui()


func _on_story_next_pressed() -> void:
	if game_phase == GamePhase.INTRO:
		_advance_intro_beat()
	elif game_phase == GamePhase.PEACE:
		_advance_peace_beat()


func _on_story_skip_pressed() -> void:
	if game_phase == GamePhase.INTRO:
		_finish_intro()
	elif game_phase == GamePhase.PEACE:
		enter_title_screen()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var k := event as InputEventKey
		if game_phase != GamePhase.INTRO and game_phase != GamePhase.PEACE:
			return
		if k.physical_keycode == KEY_ENTER or k.physical_keycode == KEY_KP_ENTER or k.physical_keycode == KEY_SPACE:
			if game_phase == GamePhase.INTRO:
				_advance_intro_beat()
			else:
				_advance_peace_beat()


func _update_intro(delta: float) -> void:
	intro_beat_timer += delta
	intro_total_time += delta
	var beat: Dictionary = INTRO_BEATS[intro_beat_index]
	var target_pos: Vector3 = beat["cam_pos"]
	var target_look: Vector3 = beat["look_at"]
	camera.position = camera.position.lerp(target_pos, minf(1.0, delta * 1.4))
	camera.look_at(target_look)

	# Beat 2+: gently reveal and orbit the six demon orbs around the man
	var show_orbs := intro_beat_index >= 1
	for i in intro_orbs.size():
		var orb: Node3D = intro_orbs[i]
		var target_scale := 1.0 if show_orbs else 0.001
		orb.scale = orb.scale.lerp(Vector3.ONE * target_scale, minf(1.0, delta * 2.2))
		var angle := (TAU / intro_orbs.size()) * i - PI / 2.0 + intro_total_time * 0.35
		orb.position = Vector3(
			ROOM_CENTER.x + cos(angle) * 3.8,
			1.1 + sin(intro_total_time * 2.0 + i) * 0.18,
			ROOM_CENTER.z + sin(angle) * 3.2
		)

	# Beat 3: demonstrate Differentiate (cyan) and Integrate (gold) shots
	if intro_beat_index == 2:
		if intro_beat_timer > 0.6 and not intro_beam_fired_left:
			intro_beam_fired_left = true
			_play_if_exists(player_anim, "holding-left-shoot")
			_spawn_tracer(player.global_position + Vector3(0, 0.72, -0.4), Vector3(ROOM_CENTER.x - 1.5, 1.0, 2.2), Color(0.55, 0.90, 1.0), 0.06)
		if intro_beat_timer > 1.8 and not intro_beam_fired_right:
			intro_beam_fired_right = true
			_play_if_exists(player_anim, "holding-right-shoot")
			_spawn_tracer(player.global_position + Vector3(0, 0.72, -0.4), Vector3(ROOM_CENTER.x + 1.5, 1.0, 2.2), Color(1.0, 0.80, 0.25), 0.13)


func _finish_intro() -> void:
	intro_orbs.clear()
	intro_ui.visible = false
	camera.position = camera_base_pos
	camera.look_at(ROOM_CENTER + Vector3(0, 0.3, -0.4))
	game_phase = GamePhase.PLAYING
	_set_gameplay_hud_visible(true)
	load_room(0)


func load_room(index: int) -> void:
	_clear_room()
	game_phase = GamePhase.PLAYING
	current_boss_index = index
	boss_cfg = BOSSES[index]
	transition_timer = 0.0
	hybrid_turn = 0

	room_root = Node3D.new()
	room_root.name = "Room_%d" % (index + 1)
	add_child(room_root)

	world_env.background_color = boss_cfg["bg_color"]
	world_env.ambient_light_color = boss_cfg["ambient"]
	world_env.ambient_light_energy = 0.78

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-58, -28, 0)
	sun.light_color = Color(1.0, 0.94, 0.86)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	room_root.add_child(sun)

	var key := OmniLight3D.new()
	key.position = Vector3(ROOM_CENTER.x, 2.4, 2.2)
	key.light_color = boss_cfg["key_light"]
	key.light_energy = 2.8
	key.omni_range = 10.0
	room_root.add_child(key)

	var fill := OmniLight3D.new()
	fill.position = Vector3(ROOM_CENTER.x, 3.0, ROOM_SIZE - 2.0)
	fill.light_color = Color(0.68, 0.80, 1.0)
	fill.light_energy = 1.1
	fill.omni_range = 10.0
	room_root.add_child(fill)

	for entry in boss_cfg["props"]:
		var ps: PackedScene = load(entry[0])
		if not ps:
			continue
		var node: Node3D = ps.instantiate()
		node.position = entry[1]
		node.rotation_degrees = Vector3(0.0, entry[2], 0.0)
		node.scale = entry[3]
		room_root.add_child(node)

	player.position = Vector3(ROOM_CENTER.x, 0.0, ROOM_SIZE - 2.5)
	player.velocity = Vector3.ZERO
	dodge_timer = 0.0
	invuln_timer = 0.6

	demon = CharacterBody3D.new()
	demon.name = "Demon"
	demon.position = Vector3(ROOM_CENTER.x, 0.0, 3.3)
	room_root.add_child(demon)

	var s: float = boss_cfg["scale"]
	demon_model = (load(boss_cfg["model"]) as PackedScene).instantiate()
	demon_model.scale = Vector3.ONE * s
	demon.add_child(demon_model)

	var tint: Color = boss_cfg["tint"]
	if tint != Color(1.0, 1.0, 1.0):
		_tint_model(demon_model, tint)

	var anims: Dictionary = boss_cfg["anims"]
	demon_anim = demon_model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if demon_anim:
		_set_loop(demon_anim, anims["idle"])
		_set_loop(demon_anim, anims["move"])
		_play_if_exists(demon_anim, anims["idle"])

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.55
	cap.height = 1.5
	col.shape = cap
	col.position = Vector3(0.0, 0.75, 0.0)
	demon.add_child(col)

	telegraph_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.68
	torus.outer_radius = 0.96
	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = Color(1.0, 0.22, 0.16)
	ring_mat.emission_enabled = true
	ring_mat.emission = boss_cfg["key_light"] if boss_cfg["mode"] == "ranged" else Color(1.0, 0.16, 0.12)
	ring_mat.emission_energy_multiplier = 2.6
	torus.material = ring_mat
	telegraph_ring.mesh = torus
	telegraph_ring.position = Vector3(0.0, 0.05, 0.0)
	telegraph_ring.visible = false
	demon.add_child(telegraph_ring)

	demon_hp = boss_cfg["hp"]
	demon_state = DemonState.CHASE
	demon_state_timer = 0.0
	demon_hit_flash_timer = 0.0

	_set_gameplay_hud_visible(true)
	if boss_hp_bar:
		boss_hp_bar.max_value = demon_hp
		var fill_style := StyleBoxFlat.new()
		fill_style.bg_color = boss_cfg["bar_color"]
		boss_hp_bar.add_theme_stylebox_override("fill", fill_style)

	show_status("%s. %s" % [boss_cfg["numeral"], boss_cfg["name"]], 2.2)
	_refresh_hud()


func enter_peace_ending() -> void:
	_clear_room()
	game_phase = GamePhase.PEACE
	_write_save(0, 1.0)
	demon = null
	peace_beat_index = 0
	peace_time = 0.0

	room_root = Node3D.new()
	room_root.name = "Peace"
	add_child(room_root)

	world_env.background_color = Color(0.22, 0.28, 0.40)
	world_env.ambient_light_color = Color(0.58, 0.48, 0.42)
	world_env.ambient_light_energy = 0.62

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_color = Color(1.0, 0.84, 0.66)
	sun.light_energy = 0.90
	sun.shadow_enabled = true
	room_root.add_child(sun)

	var gate: Node3D = (load(GATE_MODEL) as PackedScene).instantiate()
	gate.position = Vector3(ROOM_CENTER.x, 0, 0.8)
	gate.scale = Vector3.ONE * 2.1
	room_root.add_child(gate)

	var stairs: Node3D = (load(STAIRS_MODEL) as PackedScene).instantiate()
	stairs.position = Vector3(ROOM_CENTER.x, 0, 1.9)
	stairs.scale = Vector3(1.8, 0.9, 1.2)
	room_root.add_child(stairs)

	# Peace — a serene woman figure clearly visible against the golden-hour stone chamber
	peace_character = (load(PLAYER_MODEL) as PackedScene).instantiate()
	peace_character.name = "PeaceCharacter"
	peace_character.position = Vector3(ROOM_CENTER.x, 0.0, 3.0)
	peace_character.scale = Vector3(1.18, 1.32, 1.12)
	peace_character.rotation.y = 0.0
	room_root.add_child(peace_character)
	_tint_model(peace_character, Color(1.0, 0.84, 0.80))

	# Distinct flowing deep-rose dress silhouette so Peace clearly reads as a woman
	var gown := MeshInstance3D.new()
	var gown_mesh := CylinderMesh.new()
	gown_mesh.top_radius = 0.14
	gown_mesh.bottom_radius = 0.34
	gown_mesh.height = 0.46
	var gown_mat := StandardMaterial3D.new()
	gown_mat.albedo_color = Color(0.68, 0.30, 0.42)
	gown_mat.roughness = 0.8
	gown_mesh.material = gown_mat
	gown.mesh = gown_mesh
	gown.position = Vector3(0.0, 0.24, 0.0)
	peace_character.add_child(gown)

	# Soft warm-brown hair cap to frame her silhouette
	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.21
	hair_mesh.height = 0.38
	var hair_mat := StandardMaterial3D.new()
	hair_mat.albedo_color = Color(0.24, 0.14, 0.12)
	hair_mat.roughness = 0.85
	hair_mesh.material = hair_mat
	hair.mesh = hair_mesh
	hair.position = Vector3(0.0, 0.66, -0.05)
	peace_character.add_child(hair)

	peace_anim = peace_character.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if peace_anim:
		_set_loop(peace_anim, "idle")
		_set_loop(peace_anim, "sit")
		_play_if_exists(peace_anim, "idle")

	# Delicate thin golden halo above Peace (subtle, not blinding)
	peace_halo = MeshInstance3D.new()
	var halo_mesh := TorusMesh.new()
	halo_mesh.inner_radius = 0.18
	halo_mesh.outer_radius = 0.22
	var halo_mat := StandardMaterial3D.new()
	halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	halo_mat.albedo_color = Color(1.0, 0.86, 0.48)
	halo_mat.emission_enabled = true
	halo_mat.emission = Color(1.0, 0.80, 0.36)
	halo_mat.emission_energy_multiplier = 1.4
	halo_mesh.material = halo_mat
	peace_halo.mesh = halo_mesh
	peace_halo.position = Vector3(0.0, 0.98, 0.0)
	peace_character.add_child(peace_halo)

	var peace_light := OmniLight3D.new()
	peace_light.position = Vector3(ROOM_CENTER.x, 2.2, 3.8)
	peace_light.light_color = Color(1.0, 0.86, 0.62)
	peace_light.light_energy = 1.25
	peace_light.omni_range = 8.5
	room_root.add_child(peace_light)

	player.position = Vector3(ROOM_CENTER.x, 0.0, 9.2)
	player.rotation.y = PI
	player.velocity = Vector3.ZERO
	_play_if_exists(player_anim, "idle")

	_set_gameplay_hud_visible(false)
	status_panel.visible = false
	intro_ui.visible = true
	_refresh_peace_ui()


func _refresh_peace_ui() -> void:
	intro_label.text = PEACE_BEATS[peace_beat_index]["text"]
	intro_beat_index_label.text = "%d / %d" % [peace_beat_index + 1, PEACE_BEATS.size()]
	if peace_beat_index + 1 < PEACE_BEATS.size():
		intro_next_btn.text = "Next  (Enter / Space)"
	else:
		intro_next_btn.text = "Return to Title  (Enter)"


func _advance_peace_beat() -> void:
	peace_beat_index += 1
	if peace_beat_index >= PEACE_BEATS.size():
		enter_title_screen()
	else:
		_refresh_peace_ui()


func _update_peace(delta: float) -> void:
	peace_time += delta
	var beat: Dictionary = PEACE_BEATS[peace_beat_index]
	var target_pos: Vector3 = beat["cam_pos"]
	if peace_beat_index == 3:
		target_pos += Vector3(sin(peace_time * 0.25) * 1.4, sin(peace_time * 0.35) * 0.25, 0.0)
	camera.position = camera.position.lerp(target_pos, minf(1.0, delta * 1.3))
	camera.look_at(beat["look_at"])

	if peace_halo and is_instance_valid(peace_halo):
		peace_halo.position.y = 0.98 + sin(peace_time * 2.2) * 0.04

	# Beat 1-2: man stands near entrance; Beat 3: walks close to Peace; Beat 4: both sit side by side
	if peace_beat_index == 2:
		var target_player := Vector3(ROOM_CENTER.x - 0.85, 0.0, 3.6)
		player.position = player.position.lerp(target_player, minf(1.0, delta * 1.5))
		player.rotation.y = lerp_angle(player.rotation.y, atan2(0.85, -0.6), minf(1.0, delta * 4.0))
		if player.position.distance_to(target_player) > 0.2:
			if player_anim and player_anim.current_animation != "walk":
				_play_if_exists(player_anim, "walk")
		else:
			if player_anim and player_anim.current_animation != "idle":
				_play_if_exists(player_anim, "idle")
		if peace_character:
			peace_character.position = peace_character.position.lerp(Vector3(ROOM_CENTER.x + 0.55, 0.0, 3.4), minf(1.0, delta * 1.5))
			peace_character.rotation.y = lerp_angle(peace_character.rotation.y, atan2(-1.4, 0.2), minf(1.0, delta * 4.0))
	elif peace_beat_index == 3:
		player.position = player.position.lerp(Vector3(ROOM_CENTER.x - 0.65, 0.0, 3.6), minf(1.0, delta * 2.0))
		player.rotation.y = lerp_angle(player.rotation.y, 0.25, minf(1.0, delta * 3.0))
		if player_anim and player_anim.current_animation != "sit":
			_play_if_exists(player_anim, "sit")
		if peace_character:
			peace_character.position = peace_character.position.lerp(Vector3(ROOM_CENTER.x + 0.65, 0.0, 3.6), minf(1.0, delta * 2.0))
			peace_character.rotation.y = lerp_angle(peace_character.rotation.y, -0.25, minf(1.0, delta * 3.0))
			if peace_anim and peace_anim.current_animation != "sit":
				_play_if_exists(peace_anim, "sit")


func _tint_model_emissive(root: Node, tint: Color, emission: Color, energy: float) -> void:
	for child in root.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if not mi.mesh:
			continue
		for surf in mi.mesh.get_surface_count():
			var base := mi.get_active_material(surf)
			if base is StandardMaterial3D:
				var mat := (base as StandardMaterial3D).duplicate()
				mat.albedo_color = tint
				mat.emission_enabled = true
				mat.emission = emission
				mat.emission_energy_multiplier = energy
				mi.set_surface_override_material(surf, mat)


func _clear_room() -> void:
	for p in active_projectiles:
		if is_instance_valid(p["node"]):
			p["node"].queue_free()
	active_projectiles.clear()

	for t in active_tracers:
		if is_instance_valid(t["node"]):
			t["node"].queue_free()
	active_tracers.clear()

	if awareness_orb and is_instance_valid(awareness_orb):
		awareness_orb.queue_free()
	awareness_orb = null

	if room_root and is_instance_valid(room_root):
		room_root.queue_free()
	room_root = null
	demon = null
	demon_model = null
	demon_anim = null
	telegraph_ring = null
	intro_orbs.clear()
	peace_character = null
	peace_anim = null
	peace_halo = null


func _tint_model(root: Node, tint: Color) -> void:
	for child in root.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if not mi.mesh:
			continue
		for surf in mi.mesh.get_surface_count():
			var base := mi.get_active_material(surf)
			if base is StandardMaterial3D:
				var mat := (base as StandardMaterial3D).duplicate()
				mat.albedo_color = mat.albedo_color * tint
				mi.set_surface_override_material(surf, mat)


func show_status(text: String, duration := 2.0) -> void:
	if status_label and status_panel:
		status_label.text = text
		status_panel.visible = true
		status_timer = duration


func _refresh_hud() -> void:
	if not boss_cfg.is_empty():
		if boss_hp_bar:
			boss_hp_bar.value = maxf(demon_hp, 0.0)
		if boss_name_label:
			var label_text: String = "%s / %d   %s" % [boss_cfg["numeral"], BOSSES.size(), boss_cfg["name"]]
			if demon_state == DemonState.AWARENESS:
				label_text += " — AWARENESS"
			elif demon_state == DemonState.ABSORBED:
				label_text += " — ABSORBED"
			boss_name_label.text = label_text
	if hp_label:
		var pips := ""
		for i in PLAYER_MAX_HP:
			pips += "● " if i < player_hp else "○ "
		hp_label.text = "HP  " + pips.strip_edges()
	if stats_label:
		var dodge_ready := "READY" if dodge_cooldown_timer <= 0.0 else "..."
		stats_label.text = "Damage x%.2f   |   Dodge: %s" % [damage_multiplier, dodge_ready]


func _physics_process(delta: float) -> void:
	_update_timers(delta)
	_update_tracers(delta)
	_update_projectiles(delta)

	match game_phase:
		GamePhase.TITLE:
			title_time += delta
			camera.position = Vector3(
				ROOM_CENTER.x + sin(title_time * 0.25) * 1.6,
				4.2 + sin(title_time * 0.4) * 0.2,
				ROOM_CENTER.z + 6.4
			)
			camera.look_at(ROOM_CENTER + Vector3(0.0, 0.75, 0.0))
			return

		GamePhase.INTRO:
			_update_intro(delta)
			return

		GamePhase.PEACE:
			_update_peace(delta)
			return

		GamePhase.PLAYING:
			if Input.is_action_just_pressed("restart"):
				if player_alive:
					load_room(current_boss_index)
				else:
					player_alive = true
					player_hp = PLAYER_MAX_HP
					load_room(current_boss_index)
				return

			_update_camera_shake(delta)

			if transition_timer > 0.0:
				transition_timer -= delta
				if transition_timer <= 0.0:
					if current_boss_index + 1 < BOSSES.size():
						load_room(current_boss_index + 1)
					else:
						enter_peace_ending()
				return

			if player_alive:
				_update_player(delta)
			_update_demon(delta)
			_update_awareness_orb(delta)
			_refresh_hud()


func _update_timers(delta: float) -> void:
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	action_anim_timer = maxf(0.0, action_anim_timer - delta)
	dodge_cooldown_timer = maxf(0.0, dodge_cooldown_timer - delta)
	invuln_timer = maxf(0.0, invuln_timer - delta)
	hit_flash_timer = maxf(0.0, hit_flash_timer - delta)
	demon_hit_flash_timer = maxf(0.0, demon_hit_flash_timer - delta)

	if status_timer > 0.0:
		status_timer -= delta
		if status_timer <= 0.0 and player_alive and game_phase == GamePhase.PLAYING and demon_state != DemonState.AWARENESS and demon_state != DemonState.ABSORBED:
			status_panel.visible = false

	if player_model:
		player_model.scale = Vector3.ONE * (1.48 if hit_flash_timer > 0.0 else 1.35)

	if demon_model and not boss_cfg.is_empty() and demon_state != DemonState.AWARENESS and demon_state != DemonState.ABSORBED:
		var s: float = boss_cfg["scale"]
		demon_model.scale = Vector3(s * 1.08, s * 0.92, s * 1.08) if demon_hit_flash_timer > 0.0 else Vector3.ONE * s


func _update_player(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var move_dir := Vector3(input.x, 0.0, input.y)
	if move_dir.length() > 1.0:
		move_dir = move_dir.normalized()

	var mouse_pos := get_viewport().get_mouse_position()
	var ray_origin := camera.project_ray_origin(mouse_pos)
	var ray_dir := camera.project_ray_normal(mouse_pos)
	if absf(ray_dir.y) > 0.0001:
		var t := (0.6 - ray_origin.y) / ray_dir.y
		if t > 0.0:
			var aim_point := ray_origin + ray_dir * t
			var to_cursor := Vector3(aim_point.x - player.global_position.x, 0.0, aim_point.z - player.global_position.z)
			if to_cursor.length() > 0.1:
				aim_dir = to_cursor.normalized()

	if Input.is_action_just_pressed("dodge") and dodge_cooldown_timer <= 0.0 and dodge_timer <= 0.0:
		dodge_dir = move_dir if move_dir.length() > 0.1 else aim_dir
		dodge_timer = PLAYER_DODGE_DURATION
		dodge_cooldown_timer = PLAYER_DODGE_COOLDOWN
		invuln_timer = maxf(invuln_timer, PLAYER_DODGE_DURATION + 0.08)
		action_anim_timer = PLAYER_DODGE_DURATION
		_play_if_exists(player_anim, "sprint")

	if dodge_timer > 0.0:
		dodge_timer -= delta
		player.velocity = dodge_dir * PLAYER_DODGE_SPEED
	else:
		player.velocity = move_dir * PLAYER_SPEED

	player.velocity.y = 0.0
	player.move_and_slide()
	player.global_position.y = 0.0

	var target_yaw := atan2(aim_dir.x, aim_dir.z)
	player.rotation.y = lerp_angle(player.rotation.y, target_yaw, minf(1.0, delta * 18.0))

	if dodge_timer <= 0.0 and fire_cooldown <= 0.0:
		if Input.is_action_pressed("fire_integrate"):
			_fire_gun(INT_DAMAGE * damage_multiplier, INT_COOLDOWN, "holding-right-shoot", Color(1.0, 0.80, 0.25), 0.10, 0.18)
		elif Input.is_action_pressed("fire_differentiate"):
			_fire_gun(DIFF_DAMAGE * damage_multiplier, DIFF_COOLDOWN, "holding-left-shoot", Color(0.55, 0.90, 1.0), 0.04, 0.04)

	if action_anim_timer <= 0.0:
		var desired := "walk" if move_dir.length() > 0.1 else "idle"
		if player_anim and player_anim.current_animation != desired:
			_play_if_exists(player_anim, desired)


func _fire_gun(damage: float, cooldown: float, anim_name: String, beam_color: Color, beam_thickness: float, shake: float) -> void:
	fire_cooldown = cooldown
	action_anim_timer = minf(cooldown, 0.22)
	shake_strength = maxf(shake_strength, shake)
	_play_if_exists(player_anim, anim_name)

	var from := player.global_position + Vector3(0.0, 0.72, 0.0) + aim_dir * 0.45
	var to := from + aim_dir * 26.0
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [player.get_rid()]
	var hit := space.intersect_ray(query)

	var end_point := to
	if hit:
		end_point = hit.position
		if hit.collider == demon and demon_state != DemonState.AWARENESS and demon_state != DemonState.ABSORBED:
			_damage_demon(damage)

	_spawn_tracer(from, end_point, beam_color, beam_thickness)


func _damage_demon(amount: float) -> void:
	demon_hp = maxf(0.0, demon_hp - amount)
	demon_hit_flash_timer = 0.09
	if demon_hp <= 0.0:
		_enter_awareness_form()


func _enter_awareness_form() -> void:
	demon_state = DemonState.AWARENESS
	telegraph_ring.visible = false
	demon.velocity = Vector3.ZERO
	_play_if_exists(demon_anim, boss_cfg["anims"]["death"])

	for p in active_projectiles:
		if is_instance_valid(p["node"]):
			p["node"].queue_free()
	active_projectiles.clear()

	for child in demon.get_children():
		if child is CollisionShape3D:
			(child as CollisionShape3D).disabled = true

	awareness_orb = Node3D.new()
	awareness_orb.position = demon.global_position + Vector3(0.0, 0.85, 0.0)
	var mesh_inst := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.36
	sphere.height = 0.72
	var mat := StandardMaterial3D.new()
	var c: Color = boss_cfg["key_light"]
	mat.albedo_color = c.lightened(0.45)
	mat.emission_enabled = true
	mat.emission = c
	mat.emission_energy_multiplier = 3.2
	sphere.material = mat
	mesh_inst.mesh = sphere
	awareness_orb.add_child(mesh_inst)

	var orb_light := OmniLight3D.new()
	orb_light.light_color = c
	orb_light.light_energy = 2.8
	orb_light.omni_range = 6.0
	awareness_orb.add_child(orb_light)
	add_child(awareness_orb)

	show_status("Walk into %s's Awareness" % boss_cfg["name"].capitalize(), 10.0)


func _update_awareness_orb(delta: float) -> void:
	if not awareness_orb or demon_state != DemonState.AWARENESS:
		return
	orb_bob_time += delta
	awareness_orb.position.y = 0.85 + sin(orb_bob_time * 3.0) * 0.14

	var dist := Vector2(
		player.global_position.x - awareness_orb.global_position.x,
		player.global_position.z - awareness_orb.global_position.z
	).length()
	if dist < 1.2:
		demon_state = DemonState.ABSORBED
		damage_multiplier += 0.25
		player_hp = mini(PLAYER_MAX_HP, player_hp + 1)
		awareness_orb.queue_free()
		awareness_orb = null
		transition_timer = 1.65
		if current_boss_index + 1 < BOSSES.size():
			_write_save(current_boss_index + 1, damage_multiplier)
			var next_name: String = BOSSES[current_boss_index + 1]["name"].capitalize()
			show_status("%s absorbed — Damage x%.2f\nNext: %s" % [boss_cfg["name"].capitalize(), damage_multiplier, next_name], 1.8)
		else:
			show_status("Karma absorbed.\n...", 1.8)
		_refresh_hud()


func _update_demon(delta: float) -> void:
	if not demon or not player_alive:
		return
	if demon_state == DemonState.AWARENESS or demon_state == DemonState.ABSORBED:
		return

	var to_player := Vector3(
		player.global_position.x - demon.global_position.x,
		0.0,
		player.global_position.z - demon.global_position.z
	)
	var dist := to_player.length()
	var dir_to_player := to_player.normalized() if dist > 0.01 else Vector3(0, 0, 1)
	var anims: Dictionary = boss_cfg["anims"]
	var mode: String = boss_cfg["mode"]

	match demon_state:
		DemonState.CHASE:
			demon.rotation.y = lerp_angle(demon.rotation.y, atan2(dir_to_player.x, dir_to_player.z), minf(1.0, delta * 6.0))
			if mode == "ranged" and dist < 4.5:
				demon.velocity = -dir_to_player * float(boss_cfg["chase_speed"])
			else:
				demon.velocity = dir_to_player * float(boss_cfg["chase_speed"])
			if demon_anim and demon_anim.current_animation != anims["move"]:
				_play_if_exists(demon_anim, anims["move"])

			if dist <= float(boss_cfg["attack_range"]):
				demon_state = DemonState.TELEGRAPH
				demon_state_timer = float(boss_cfg["telegraph"])
				demon_lunge_dir = dir_to_player
				demon_dealt_damage = false
				telegraph_ring.visible = true
				demon.velocity = Vector3.ZERO
				_play_if_exists(demon_anim, anims["combat"])

		DemonState.TELEGRAPH:
			demon_state_timer -= delta
			demon.velocity = Vector3.ZERO
			demon_lunge_dir = dir_to_player if mode == "ranged" else demon_lunge_dir
			demon.rotation.y = lerp_angle(demon.rotation.y, atan2(demon_lunge_dir.x, demon_lunge_dir.z), minf(1.0, delta * 12.0))
			var pulse := 1.0 + sin(demon_state_timer * 28.0) * 0.12
			telegraph_ring.scale = Vector3(pulse, 1.0, pulse)
			if demon_state_timer <= 0.0:
				telegraph_ring.visible = false
				demon_state = DemonState.LUNGE
				demon_state_timer = float(boss_cfg["lunge_time"])
				_play_if_exists(demon_anim, anims["attack"])
				if mode == "ranged" or (mode == "hybrid" and hybrid_turn % 2 == 0):
					_fire_demon_volley(demon_lunge_dir)
					demon_state_timer = 0.20
				hybrid_turn += 1

		DemonState.LUNGE:
			demon_state_timer -= delta
			var do_lunge := (mode == "lunge") or (mode == "hybrid" and hybrid_turn % 2 == 0)
			if do_lunge:
				demon.velocity = demon_lunge_dir * float(boss_cfg["lunge_speed"])
				if not demon_dealt_damage and dist <= 1.2:
					demon_dealt_damage = true
					_damage_player()
			else:
				demon.velocity = Vector3.ZERO

			if demon_state_timer <= 0.0:
				demon_state = DemonState.RECOVER
				demon_state_timer = float(boss_cfg["recover"])
				demon.velocity = Vector3.ZERO
				_play_if_exists(demon_anim, anims["idle"])

		DemonState.RECOVER:
			demon_state_timer -= delta
			demon.velocity = Vector3.ZERO
			if demon_state_timer <= 0.0:
				demon_state = DemonState.CHASE

	demon.velocity.y = 0.0
	demon.move_and_slide()
	demon.global_position.y = 0.0


func _fire_demon_volley(base_dir: Vector3) -> void:
	var count: int = boss_cfg.get("projectile_count", 3)
	var color: Color = boss_cfg.get("projectile_color", Color(0.8, 0.4, 1.0))
	var spread := 0.26
	for i in count:
		var angle := (float(i) - float(count - 1) / 2.0) * spread
		var dir := base_dir.rotated(Vector3.UP, angle).normalized()
		var orb := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.26
		sphere.height = 0.52
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = color
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 2.8
		sphere.material = mat
		orb.mesh = sphere
		add_child(orb)
		orb.global_position = demon.global_position + Vector3(0.0, 0.72, 0.0) + dir * 0.65
		active_projectiles.append({"node": orb, "dir": dir, "speed": 7.6, "life": 3.0})


func _update_projectiles(delta: float) -> void:
	for i in range(active_projectiles.size() - 1, -1, -1):
		var p: Dictionary = active_projectiles[i]
		var n: Node3D = p["node"]
		p["life"] -= delta
		if not is_instance_valid(n) or p["life"] <= 0.0:
			if is_instance_valid(n):
				n.queue_free()
			active_projectiles.remove_at(i)
			continue

		n.global_position += p["dir"] * p["speed"] * delta
		var pos := n.global_position
		if pos.x < 0.2 or pos.x > ROOM_SIZE - 0.2 or pos.z < 0.2 or pos.z > ROOM_SIZE - 0.2:
			n.queue_free()
			active_projectiles.remove_at(i)
			continue

		if player_alive:
			var dist := Vector2(pos.x - player.global_position.x, pos.z - player.global_position.z).length()
			if dist < 0.62:
				_damage_player()
				n.queue_free()
				active_projectiles.remove_at(i)


func _damage_player() -> void:
	if invuln_timer > 0.0 or not player_alive:
		return
	player_hp = maxi(0, player_hp - 1)
	invuln_timer = PLAYER_INVULN_DURATION
	hit_flash_timer = 0.18
	shake_strength = maxf(shake_strength, 0.25)

	if player_hp <= 0:
		player_alive = false
		player.velocity = Vector3.ZERO
		_play_if_exists(player_anim, "die")
		show_status("You fell before %s.\nPress R to rise again" % boss_cfg["name"].capitalize(), 60.0)


func _spawn_tracer(from: Vector3, to: Vector3, color: Color, thickness: float) -> void:
	var length := from.distance_to(to)
	if length < 0.05:
		return
	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(thickness, thickness, length)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 2.6
	box.material = mat
	mesh_inst.mesh = box
	add_child(mesh_inst)
	mesh_inst.global_position = (from + to) * 0.5
	mesh_inst.look_at(to, Vector3.UP)
	active_tracers.append({"node": mesh_inst, "life": 0.07})


func _update_tracers(delta: float) -> void:
	for i in range(active_tracers.size() - 1, -1, -1):
		active_tracers[i]["life"] -= delta
		if active_tracers[i]["life"] <= 0.0:
			var n: Node3D = active_tracers[i]["node"]
			if is_instance_valid(n):
				n.queue_free()
			active_tracers.remove_at(i)


func _update_camera_shake(delta: float) -> void:
	if not camera:
		return
	if shake_strength > 0.005:
		shake_strength = maxf(0.0, shake_strength - delta * 1.6)
		var offset := Vector3(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength),
			0.0
		)
		camera.position = camera_base_pos + offset
	else:
		camera.position = camera_base_pos


func _play_if_exists(ap: AnimationPlayer, anim_name: String) -> void:
	if ap and ap.has_animation(anim_name):
		ap.play(anim_name)


func _set_loop(ap: AnimationPlayer, anim_name: String) -> void:
	if ap and ap.has_animation(anim_name):
		var anim := ap.get_animation(anim_name)
		if anim:
			anim.loop_mode = Animation.LOOP_LINEAR
