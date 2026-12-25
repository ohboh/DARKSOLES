@tool
extends Node3D

@export_group("Identity")
@export_enum("undead", "human", "beast", "ooze", "spirit", "demon", "construct") var enemy_type := "undead"
@export var sprite_variants: Array[Texture2D] = []
@export var variant_y_offsets: PackedFloat32Array = PackedFloat32Array()

@export_group("Hit audio")
@export_enum("flesh", "bone", "slime", "wood", "metal", "shield", "spectral") var impact_material := "flesh"
## Optional sound for this enemy, overriding the material preset.
@export var impact_sound: AudioStream
@export_enum("none", "slime", "spider", "ghost", "orc", "behemoth", "bat", "dragon", "hornet", "warrior", "beast", "undead", "boss") var voice_set := "none"
@export_range(0.5, 1.5, 0.02) var voice_pitch := 1.0
@export_group("Health")
@export_range(1, 50) var base_health := 2
@export_range(1, 50) var minimum_health := 2
@export_group("Rewards")
@export_range(0, 50) var dregs_reward := 1
@export_range(0, 10) var dregs_per_hit := 0
@export_group("Attack")
@export_range(0, 1, .01) var heavy_chance := .45
@export_range(.1, 5, .01) var light_windup := .9
@export_range(.1, 5, .01) var heavy_windup := 1.15
@export var light_damage := 1
@export var heavy_damage := 2
## Multiplies windup and recovery durations. Lower values make attacks faster.
@export_range(0.5, 1.5, 0.01) var attack_timing_scale := 0.92
@export var first_attack_delay := .7
@export var recovery_range := Vector2(.7,1.3)
@export var stun_damage_multiplier := 2
@export_range(0.0, 1.0, 0.01) var fast_unblockable_chance := 0.0
@export_range(0.25, 1.2, 0.01) var fast_unblockable_windup := 0.56
@export_range(0.0, 1.0, 0.01) var feint_chance := 0.0
@export_range(0.15, 0.8, 0.02) var feint_pause_duration := 0.38

@export_group("Boss")
@export var is_boss := false
@export var boss_name := ""
@export var can_talk := true
@export_range(0.0, 2.5, 0.05) var encounter_range_override := 0.0
@export var has_phase2 := true
@export var phase2_sprite: Texture2D
@export_range(0.1, 0.9, 0.05) var phase2_hp_ratio := 0.5
@export_range(0.5, 1.2, 0.02) var phase2_timing_scale := 0.82
@export_range(0.0, 1.0, 0.01) var phase2_heavy_chance := 0.65
@export_range(0.0, 1.0, 0.01) var phase2_fast_unblockable_chance := 0.38
@export_range(0.0, 1.0, 0.01) var phase2_feint_chance := 0.42
@export_range(0.0, 1.0, 0.01) var phase2_combo_chance := 0.40
@export var phase2_notice := "IT ENRAGES"
@export_range(0, 5) var phase2_swarm_count := 0
@export_range(1, 20) var phase2_swarm_hp := 5
@export var phase2_swarm_name := ""
@export_range(0.5, 2.5, 0.02) var phase2_swarm_scale := 1.24
@export_range(0.5, 2.5, 0.02) var phase2_swarm_y := 1.28
@export_range(0.5, 2.5, 0.02) var phase2_swarm_spacing := 1.48
@export_enum("none", "slime", "spider", "ghost", "orc", "behemoth", "bat", "dragon", "hornet", "warrior", "beast", "undead", "boss") var phase2_voice_set := "none"
@export_range(0.5, 1.5, 0.02) var phase2_voice_pitch := 1.0
@export var has_phase3 := false
@export var phase3_sprite: Texture2D
@export_range(0.1, 0.7, 0.05) var phase3_hp_ratio := 0.34
@export_range(0.5, 1.1, 0.02) var phase3_timing_scale := 0.76
@export_range(0.0, 1.0, 0.01) var phase3_heavy_chance := 0.72
@export_range(0.0, 1.0, 0.01) var phase3_fast_unblockable_chance := 0.42
@export_range(0.0, 1.0, 0.01) var phase3_feint_chance := 0.44
@export_range(0.0, 1.0, 0.01) var phase3_combo_chance := 0.50
@export var phase3_notice := "IT ASCENDS"

@export_group("Transformation")
@export_range(0.0, 20.0, 0.1) var transform_timer := 0.0
@export var transform_sprite: Texture2D
@export var transform_notice := "IT BLOOMS!"
@export_range(1, 30) var transform_hp := 8
@export_range(0.5, 2.5, 0.02) var transform_scale := 1.32
@export_range(0.5, 2.5, 0.02) var transform_y := 1.24
@export_range(0.0, 1.0, 0.01) var transform_heavy_chance := 0.65
@export_range(0.5, 1.5, 0.01) var transform_timing_scale := 0.76
@export_range(0.0, 1.0, 0.01) var transform_fast_unblockable_chance := 0.26
@export_range(0, 50) var transform_dregs_reward := 10
@export_enum("none", "slime", "spider", "ghost", "orc", "behemoth", "bat", "dragon", "hornet", "warrior", "beast", "undead", "boss") var transform_voice_set := "none"
@export_range(0.5, 1.5, 0.02) var transform_voice_pitch := 1.0

@export_group("Boss Summon")
@export_range(0.0, 30.0, 0.2) var summon_interval := 0.0
@export_range(0.5, 15.0, 0.1) var summon_first_delay := 4.2
@export var summon_sprite: Texture2D
@export var summon_name := "STRANGLER VINE"
@export var summon_notice := "STRANGLER VINES ERUPT!"
@export var summon_defeat_notice := "VINES SEVERED"
@export_range(1, 20) var summon_hp := 5
@export_range(0.5, 2.5, 0.02) var summon_scale := 1.24
@export_range(0.5, 2.5, 0.02) var summon_y := 1.18
@export_range(0.1, 1.5, 0.05) var summon_z_offset := 0.65
@export_range(0.5, 1.5, 0.01) var summon_timing_scale := 0.86
@export_enum("none", "slime", "spider", "ghost", "orc", "behemoth", "bat", "dragon", "hornet", "warrior", "beast", "undead", "boss") var summon_voice_set := "slime"
@export_range(0.5, 1.5, 0.02) var summon_voice_pitch := 0.92

@export_group("Conversation")
## Plead, Reason, Threaten: chance to peacefully end this encounter.
@export var talk_chances := Vector3(0.15, 0.0, 0.35)
@export var talk_greeting := "It watches you without a word."
## Response lists follow the action bar order: Plead, Reason, Threaten.
@export var peaceful_replies := PackedStringArray(["Your lowered hands quiet it. It moves aside.", "It studies you, then steps aside.", "It shrinks back from your voice."])
@export var angry_replies := PackedStringArray(["It takes your trembling for weakness.", "It waits for your voice to stop. Then it lunges.", "It answers your challenge with a lunge."])
@export var wounded_greeting := "It flinches when you raise your empty hand."
@export var wounded_chances := Vector3(0.05, 0.0, 0.55)
@export var wounded_peaceful_replies := PackedStringArray(["It waits until your weapon drops, then slips past.", "It watches your blade as it withdraws.", "One glance at your weapon sends it scrambling aside."])
@export var wounded_angry_replies := PackedStringArray(["Your plea comes too late. It bears down on you.", "Its eyes follow the weapon that struck it.", "Wounded and cornered, it springs at you."])
@export var defeat_farewells := PackedStringArray()
var was_attacked := false

func pick_defeat_farewell() -> String:
	return defeat_farewells[randi_range(0, defeat_farewells.size() - 1)] if not defeat_farewells.is_empty() else ""

func talk_reply(choice: int, spared: bool) -> String:
	var replies := peaceful_replies if spared else angry_replies
	if was_attacked:
		replies = wounded_peaceful_replies if spared else wounded_angry_replies
	if choice < replies.size() and not replies[choice].is_empty():
		return replies[choice]
	return "It steps aside." if spared else "It lunges."

@export_range(1, 6) var anger_attacks := 3
@export_range(0.3, 2.0, 0.05) var anger_windup := 0.7
@export_range(0.1, 2.0, 0.05) var anger_recovery := 0.45
@export_range(0.3, 2.0, 0.05) var anger_first_delay := 0.25
var talked := false
var flurry := 0
var flurry_attack := false

func provoke():
	flurry = anger_attacks
	mode = "idle"
	timer = anger_first_delay

var hp: int
var max_hp: int = 2
var phase: int = 1
var phase2_just_triggered := false
var phase3_just_triggered := false
var swarm_remaining: int = 0
var swarm_just_advanced := false
var _swarm_sprites: Array[MeshInstance3D] = []
var _swarm_base_poses: Array[Transform3D] = []
var _swarm_alive: Array[bool] = []
var _swarm_fade: Array[float] = []
var _swarm_active: int = -1
var _swarm_surge: Array[float] = []
var _transform_remaining := 0.0
var transformed := false
var transform_just_triggered := false
var summon_active := false
var summon_current_hp := 0
var _summon_cooldown := 0.0
var _summon_node: MeshInstance3D = null
var _summon_base_pose := Transform3D.IDENTITY
var _summon_hit := 0.0
var _summon_emerge := 0.0
var _summon_fade := 0.0
var summon_just_triggered := false
var summon_just_defeated := false
var mode := "idle"
var timer := 0.
var heavy := false
var fast_unblockable := false
var feint_armed := false
var feint_remaining := 0.0
var feint_trigger_ratio := 0.45
var combo_queued := false
var dur := 1.
var hit := 0.
var talking := false
var glow_fade := 1.0
@onready var sprite: MeshInstance3D = $Illustration
@onready var glow: Sprite3D = $AttackGlow
@onready var rest_pose: Transform3D = sprite.transform
@onready var _base_rest_pose: Transform3D = sprite.transform
@onready var _base_glow_pos: Vector3 = glow.position
@onready var _base_glow_pixel_size: float = glow.pixel_size
@onready var _base_voice_set: String = voice_set
@onready var _base_voice_pitch: float = voice_pitch
@onready var _base_texture: Texture2D = (sprite.material_override as ShaderMaterial).get_shader_parameter("illustration") if (sprite != null and sprite.material_override is ShaderMaterial) else null
@onready var _base_heavy_chance: float = heavy_chance
@onready var _base_timing_scale: float = attack_timing_scale
@onready var _base_fast_unblockable_chance: float = fast_unblockable_chance
@onready var _base_dregs_reward: int = dregs_reward

const BURN_FX_PATH := "res://game/enemies/burn_fx.tscn"
static var _burn_fx_scene: PackedScene = null
var burn_ticks: int = 0
var burn_timer: float = 0.0
var burn_interval: float = 1.4
var burn_damage: int = 1
var _burn_open: float = 0.0
var _burn_flash: float = 0.0
var _burn_fx: Node3D = null

func is_burning() -> bool:
	return burn_ticks > 0 and hp > 0

func clear_burn() -> void:
	burn_ticks = 0
	burn_timer = 0.0
	_burn_flash = 0.0

func apply_burn(ticks: int, interval: float, dmg: int = 1) -> void:
	var refreshing := burn_ticks > 0
	burn_ticks = maxi(burn_ticks, ticks)
	burn_interval = maxf(0.25, interval)
	# Repeated strikes should extend a burn without postponing the next tick.
	burn_damage = maxi(burn_damage if refreshing else 1, dmg)
	burn_timer = minf(burn_timer, burn_interval) if refreshing else burn_interval
	_burn_flash = 0.35
	if _burn_fx == null or not is_instance_valid(_burn_fx):
		if _burn_fx_scene == null and ResourceLoader.exists(BURN_FX_PATH):
			_burn_fx_scene = load(BURN_FX_PATH) as PackedScene
		if _burn_fx_scene != null:
			_burn_fx = _burn_fx_scene.instantiate() as Node3D
			add_child(_burn_fx)

func advance_burn(dt: float) -> int:
	if burn_ticks <= 0 or hp <= 0 or talking:
		return 0
	burn_timer -= dt
	if burn_timer <= 0.0:
		burn_ticks -= 1
		burn_timer = burn_interval if burn_ticks > 0 else 0.0
		_burn_flash = 0.34
		return burn_damage
	return 0

func display_boss_name() -> String:
	var suffix := "  ·  BURNING" if is_burning() else ""
	if is_boss and summon_active and summon_current_hp > 0:
		return "%s  —  %s (%d/%d)%s" % [boss_name, summon_name, summon_current_hp, summon_hp, suffix]
	if is_boss and phase == 2 and phase2_swarm_count > 0 and swarm_remaining > 0:
		var label: String = phase2_swarm_name if not phase2_swarm_name.is_empty() else boss_name
		return "%s  (%d LEFT)%s" % [label, swarm_remaining, suffix]
	return boss_name + suffix

func _clear_summon_sprite():
	if _summon_node != null and is_instance_valid(_summon_node):
		_summon_node.queue_free()
	_summon_node = null
	summon_active = false
	summon_current_hp = 0
	_summon_hit = 0.0
	_summon_emerge = 0.0
	_summon_fade = 0.0
	if sprite != null and sprite.material_override is ShaderMaterial:
		(sprite.material_override as ShaderMaterial).set_shader_parameter("brightness", 1.0)

func _spawn_summon_sprite():
	if summon_sprite == null or sprite == null:
		return
	if _summon_node == null or not is_instance_valid(_summon_node):
		_summon_node = MeshInstance3D.new()
		_summon_node.name = "SummonSprite"
		_summon_node.mesh = sprite.mesh
		if sprite.material_override is ShaderMaterial:
			var mat := (sprite.material_override as ShaderMaterial).duplicate() as ShaderMaterial
			mat.set_shader_parameter("illustration", summon_sprite)
			mat.set_shader_parameter("heavy_rim", 0.0)
			mat.set_shader_parameter("retreat_fade", 0.0)
			mat.set_shader_parameter("hit_flash", 0.0)
			mat.set_shader_parameter("brightness", 1.0)
			_summon_node.material_override = mat
		add_child(_summon_node)
	else:
		if _summon_node.material_override is ShaderMaterial:
			var mat := _summon_node.material_override as ShaderMaterial
			mat.set_shader_parameter("illustration", summon_sprite)
			mat.set_shader_parameter("heavy_rim", 0.0)
			mat.set_shader_parameter("retreat_fade", 0.0)
			mat.set_shader_parameter("hit_flash", 0.0)
			mat.set_shader_parameter("brightness", 1.0)
	var sx: float = randf_range(-0.18, 0.18)
	_summon_base_pose = Transform3D(Basis.from_scale(Vector3(summon_scale, summon_scale, 1.0)), Vector3(sx, summon_y, summon_z_offset))
	_summon_node.transform = _summon_base_pose
	_summon_node.visible = true
	summon_active = true
	summon_current_hp = summon_hp
	_summon_hit = 0.0
	_summon_emerge = 0.0
	_summon_fade = 0.0
	summon_just_triggered = true
	if glow != null:
		glow.position = Vector3(sx, summon_y, summon_z_offset - 0.18)
		glow.pixel_size = 0.056
	if not summon_voice_set.is_empty() and summon_voice_set != "none":
		voice_set = summon_voice_set
		voice_pitch = summon_voice_pitch

func _clear_swarm_sprites():
	for node in _swarm_sprites:
		if is_instance_valid(node):
			node.queue_free()
	_swarm_sprites.clear()
	_swarm_base_poses.clear()
	_swarm_alive.clear()
	_swarm_fade.clear()
	_swarm_surge.clear()
	_swarm_active = -1
	if sprite != null:
		sprite.visible = true

func _spawn_swarm_sprites():
	_clear_swarm_sprites()
	if sprite != null:
		sprite.visible = false
	var count: int = maxi(1, phase2_swarm_count)
	for i in range(count):
		var mi := MeshInstance3D.new()
		mi.name = "SwarmSprite%d" % i
		if sprite != null:
			mi.mesh = sprite.mesh
			if sprite.material_override is ShaderMaterial:
				var mat := (sprite.material_override as ShaderMaterial).duplicate() as ShaderMaterial
				if phase2_sprite != null:
					mat.set_shader_parameter("illustration", phase2_sprite)
				mat.set_shader_parameter("heavy_rim", 0.0)
				mat.set_shader_parameter("retreat_fade", 0.0)
				mat.set_shader_parameter("hit_flash", 0.0)
				mi.material_override = mat
		var u: float = float(i) - float(count - 1) * 0.5
		var is_center: bool = absf(u) < 0.1
		var x: float = u * phase2_swarm_spacing
		var y: float = phase2_swarm_y + (0.04 if is_center else 0.0)
		var z: float = 0.22 if is_center else -0.22
		var sc: float = phase2_swarm_scale * (1.04 if is_center else 0.96)
		var pose := Transform3D(Basis.from_scale(Vector3(sc, sc, 1.0)), Vector3(x, y, z))
		mi.transform = pose
		add_child(mi)
		_swarm_sprites.append(mi)
		_swarm_base_poses.append(pose)
		_swarm_alive.append(true)
		_swarm_fade.append(0.0)
		_swarm_surge.append(0.0)
	_swarm_active = int(count / 2)
	_sync_swarm_glow()

func _pick_next_swarm_active() -> int:
	var order: Array[int] = [0, 2, 1]
	for idx in order:
		if idx >= 0 and idx < _swarm_alive.size() and _swarm_alive[idx]:
			return idx
	for i in range(_swarm_alive.size()):
		if _swarm_alive[i]:
			return i
	return -1

func _sync_swarm_glow():
	if _swarm_active >= 0 and _swarm_active < _swarm_base_poses.size() and glow != null:
		var pos: Vector3 = _swarm_base_poses[_swarm_active].origin
		glow.position = Vector3(pos.x, pos.y, pos.z + 0.32 - 0.2)
		glow.pixel_size = 0.052

func _ready():
	start_encounter(0.)

func start_encounter(depth: float):
	was_attacked = false
	talked = false
	talking = false
	glow_fade = 1.0
	clear_burn()
	_burn_open = 0.0
	if _burn_fx != null and is_instance_valid(_burn_fx):
		_burn_fx.visible = false
		var embers := _burn_fx.get_node_or_null("Embers") as GPUParticles3D
		if embers:
			embers.emitting = false
	phase = 1
	phase2_just_triggered = false
	phase3_just_triggered = false
	swarm_remaining = 0
	swarm_just_advanced = false
	_clear_swarm_sprites()
	_clear_summon_sprite()
	_transform_remaining = transform_timer
	transformed = false
	transform_just_triggered = false
	_summon_cooldown = summon_first_delay
	summon_just_triggered = false
	summon_just_defeated = false
	heavy_chance = _base_heavy_chance
	attack_timing_scale = _base_timing_scale
	fast_unblockable_chance = _base_fast_unblockable_chance
	dregs_reward = _base_dregs_reward
	if _base_texture != null and sprite != null and sprite.material_override is ShaderMaterial:
		(sprite.material_override as ShaderMaterial).set_shader_parameter("illustration", _base_texture)
	rest_pose = _base_rest_pose
	sprite.transform = rest_pose
	glow.position = _base_glow_pos
	glow.pixel_size = _base_glow_pixel_size
	voice_set = _base_voice_set
	voice_pitch = _base_voice_pitch
	fast_unblockable = false
	feint_armed = false
	feint_remaining = 0.0
	combo_queued = false
	mode = "idle"
	if not Engine.is_editor_hint() and not sprite_variants.is_empty() and sprite != null and sprite.material_override != null:
		var variant_idx := randi_range(0, sprite_variants.size() - 1)
		var tex: Texture2D = sprite_variants[variant_idx]
		if tex != null:
			sprite.material_override.set_shader_parameter("illustration", tex)
		if variant_idx < variant_y_offsets.size():
			rest_pose.origin.y = variant_y_offsets[variant_idx]
			sprite.transform = rest_pose
	hp = maxi(minimum_health, base_health) if is_boss else maxi(minimum_health, base_health + mini(3, int(depth / 30.)))
	max_hp = hp
	timer = first_attack_delay * attack_timing_scale

func take_hit(amount: int, stun: float, is_burn: bool = false):
	var dmg_mult: int = 1 if is_burn else (stun_damage_multiplier if mode == "stun" else 1)
	var flinch: float = 0.08 if is_burn else 0.15
	if summon_active:
		if amount > 0 or stun > 0:
			was_attacked = true
		_summon_hit = flinch
		summon_current_hp -= amount * dmg_mult
		if summon_current_hp <= 0:
			summon_active = false
			summon_current_hp = 0
			summon_just_defeated = true
			_summon_fade = 0.01
			_summon_cooldown = summon_interval * (0.80 if phase >= 2 else 1.0)
			if glow != null:
				glow.position = _base_glow_pos
				glow.pixel_size = _base_glow_pixel_size
			voice_set = _base_voice_set
			voice_pitch = _base_voice_pitch
			mode = "idle"
			timer = 0.72
			fast_unblockable = false
			feint_armed = false
			feint_remaining = 0.0
			combo_queued = false
		elif stun > 0:
			mode = "stun"
			timer = stun
		return
	if amount > 0 or stun > 0:
		was_attacked = true
	hit = flinch
	hp -= amount * dmg_mult
	if is_boss and has_phase2 and phase == 1:
		if phase2_swarm_count > 0:
			if hp <= 0:
				phase = 2
				phase2_just_triggered = true
				swarm_remaining = phase2_swarm_count
				hp = phase2_swarm_hp
				max_hp = phase2_swarm_hp
				_spawn_swarm_sprites()
				if not phase2_voice_set.is_empty() and phase2_voice_set != "none":
					voice_set = phase2_voice_set
					voice_pitch = phase2_voice_pitch
				mode = "idle"
				timer = 0.85
				fast_unblockable = false
				feint_armed = false
				feint_remaining = 0.0
				combo_queued = false
				return
		elif hp > 0 and hp <= int(ceil(float(max_hp) * phase2_hp_ratio)):
			phase = 2
			phase2_just_triggered = true
			if phase2_sprite != null and sprite != null and sprite.material_override != null:
				sprite.material_override.set_shader_parameter("illustration", phase2_sprite)
			mode = "idle"
			timer = 0.9
			fast_unblockable = false
			feint_armed = false
			feint_remaining = 0.0
			combo_queued = false
			return
	elif is_boss and has_phase3 and phase == 2 and phase2_swarm_count == 0 and hp > 0 and hp <= int(ceil(float(max_hp) * phase3_hp_ratio)):
		phase = 3
		phase3_just_triggered = true
		if phase3_sprite != null and sprite != null and sprite.material_override != null:
			sprite.material_override.set_shader_parameter("illustration", phase3_sprite)
		mode = "idle"
		timer = 0.95
		fast_unblockable = false
		feint_armed = false
		feint_remaining = 0.0
		combo_queued = false
		return
	elif is_boss and phase == 2 and phase2_swarm_count > 0 and hp <= 0:
		if _swarm_active >= 0 and _swarm_active < _swarm_alive.size():
			_swarm_alive[_swarm_active] = false
		if swarm_remaining > 1:
			swarm_remaining -= 1
			swarm_just_advanced = true
			_swarm_active = _pick_next_swarm_active()
			_sync_swarm_glow()
			hp = phase2_swarm_hp
			max_hp = phase2_swarm_hp
			mode = "idle"
			timer = 0.65
			fast_unblockable = false
			feint_armed = false
			feint_remaining = 0.0
			combo_queued = false
			return
		else:
			swarm_remaining = 0
	if hp>0 and stun>0:
		mode="stun"
		timer=stun

# Return true once, on the frame an attack lands. The player resolves guard and parry.
func advance_attack(dt: float, depth: float) -> bool:
	if transform_timer > 0.0 and not transformed and hp > 0:
		_transform_remaining -= dt
		if _transform_remaining <= 0.0:
			transformed = true
			transform_just_triggered = true
			if transform_sprite != null and sprite != null and sprite.material_override is ShaderMaterial:
				(sprite.material_override as ShaderMaterial).set_shader_parameter("illustration", transform_sprite)
			if sprite != null:
				rest_pose = Transform3D(Basis.from_scale(Vector3(transform_scale, transform_scale, 1.0)), Vector3(0.0, transform_y, 0.0))
				sprite.transform = rest_pose
			hp = maxi(hp + 3, transform_hp)
			max_hp = maxi(max_hp, hp)
			heavy_chance = transform_heavy_chance
			attack_timing_scale = transform_timing_scale
			fast_unblockable_chance = transform_fast_unblockable_chance
			dregs_reward = transform_dregs_reward
			if not transform_voice_set.is_empty() and transform_voice_set != "none":
				voice_set = transform_voice_set
				voice_pitch = transform_voice_pitch
			mode = "idle"
			timer = 0.55
			fast_unblockable = false
			feint_armed = false
			feint_remaining = 0.0
			combo_queued = false
			return false
	if summon_interval > 0.0 and not summon_active and hp > 0:
		_summon_cooldown -= dt
		if _summon_cooldown <= 0.0 and mode != "wind":
			_spawn_summon_sprite()
			mode = "idle"
			timer = 0.65
			fast_unblockable = false
			feint_armed = false
			feint_remaining = 0.0
			combo_queued = false
			return false
	if mode == "wind":
		if feint_remaining > 0.0:
			feint_remaining = maxf(0.0, feint_remaining - dt)
			return false
		timer -= dt
		if feint_armed and dur > 0.0 and timer > 0.0 and (timer / dur) <= feint_trigger_ratio:
			feint_armed = false
			feint_remaining = feint_pause_duration
			if is_inside_tree():
				get_tree().call_group("game_audio", "play_feint", self)
			return false
	else:
		timer -= dt
	if timer>0: return false
	var p_scale: float = summon_timing_scale if summon_active else (phase3_timing_scale if (is_boss and phase == 3) else (phase2_timing_scale if (is_boss and phase == 2) else 1.0))
	var t_scale: float = attack_timing_scale * p_scale
	match mode:
		"idle":
			flurry_attack = flurry > 0
			var h_chance: float = phase3_heavy_chance if (is_boss and phase == 3) else (phase2_heavy_chance if (is_boss and phase == 2) else heavy_chance)
			var fu_chance: float = phase3_fast_unblockable_chance if (is_boss and phase == 3) else (phase2_fast_unblockable_chance if (is_boss and phase == 2) else fast_unblockable_chance)
			var f_chance: float = phase3_feint_chance if (is_boss and phase == 3) else (phase2_feint_chance if (is_boss and phase == 2) else feint_chance)
			fast_unblockable = (not flurry_attack) and randf() < fu_chance
			if fast_unblockable:
				heavy = true
				dur = fast_unblockable_windup * t_scale
				feint_armed = false
			else:
				heavy = flurry_attack or randf() < h_chance
				dur = (heavy_windup if heavy else light_windup) * (1. - minf(.3, depth / 500.)) * t_scale
				if flurry_attack:
					dur = anger_windup
				feint_armed = (not flurry_attack) and randf() < f_chance
				feint_trigger_ratio = randf_range(0.36, 0.54)
			timer = dur
			mode = "wind"
			if is_inside_tree() and not voice_set.is_empty() and voice_set != "none":
				get_tree().call_group("game_audio", "play_enemy", self, "heavy_attack" if heavy else "attack")
		"wind":
			mode="idle"
			var was_flurry := flurry_attack
			fast_unblockable = false
			feint_armed = false
			feint_remaining = 0.0
			if is_boss and phase == 3 and phase3_combo_chance > 0.0 and not combo_queued and randf() < phase3_combo_chance:
				combo_queued = true
				timer = 0.38
			elif is_boss and phase == 2 and phase2_combo_chance > 0.0 and not combo_queued and randf() < phase2_combo_chance:
				combo_queued = true
				timer = 0.42
			else:
				combo_queued = false
				timer = randf_range(recovery_range.x, recovery_range.y) * t_scale
				if was_flurry:
					flurry -= 1
					timer = anger_recovery
			return true
		"stun":
			mode="idle"
			timer=.6
	return false

func _sync_burn_fx(active_node: MeshInstance3D, burn_active: bool) -> void:
	if _burn_fx == null or not is_instance_valid(_burn_fx):
		return
	_burn_fx.visible = _burn_open > 0.02
	var target_pos := Vector3.ZERO
	var target_scale := 1.0
	if active_node != null and is_instance_valid(active_node):
		target_pos = Vector3(active_node.position.x, 0.0, active_node.position.z + 0.08)
		target_scale = clampf(active_node.scale.x * 0.92, 0.85, 1.85)
	_burn_fx.position = target_pos
	_burn_fx.scale = Vector3.ONE * target_scale
	for p_name in ["Ground", "Glow1", "Glow2"]:
		var layer := _burn_fx.get_node_or_null(p_name) as MeshInstance3D
		if layer and layer.material_override is ShaderMaterial:
			(layer.material_override as ShaderMaterial).set_shader_parameter("grow_amount", _burn_open)
	var embers := _burn_fx.get_node_or_null("Embers") as GPUParticles3D
	if embers and embers.emitting != burn_active:
		embers.emitting = burn_active

func animate(dt: float, clock: float):
	hit=maxf(0.,hit-dt)
	_summon_hit = maxf(0.0, _summon_hit - dt)
	var burn_active: bool = burn_ticks > 0 and hp > 0 and not talking
	_burn_open = move_toward(_burn_open, 1.0 if burn_active else 0.0, dt * 4.5)
	_burn_flash = maxf(0.0, _burn_flash - dt)
	var burn_amt: float = clampf(_burn_open * 0.78 + _burn_flash, 0.0, 1.0)
	glow_fade = move_toward(glow_fade, 0.0 if talking else 1.0, dt * (3.5 if talking else 5.0))
	var show_glow := mode == "wind" and not heavy and glow_fade > 0.01
	glow.visible = show_glow
	if show_glow:
		var tint = Color.WHITE
		tint.a = (.35 + .6 * (1. - timer / dur)) * glow_fade
		glow.modulate = tint
	var rim: float = 0.32 if (is_boss and phase == 3) else (0.22 if (is_boss and phase == 2) else 0.0)
	if heavy and mode == "wind":
		var wind_p: float = clampf(1.0 - timer / dur, 0.0, 1.0)
		var peak_rim: float = 0.95 if fast_unblockable else (0.78 if is_boss else 0.55)
		rim = maxf(rim, lerpf(0.26, peak_rim, wind_p) * glow_fade)
	if _summon_node != null and is_instance_valid(_summon_node):
		if summon_active:
			_summon_emerge = minf(1.0, _summon_emerge + dt / 0.28)
			var rise: float = (1.0 - smoothstep(0.0, 1.0, _summon_emerge)) * 0.65
			var s_pose: Transform3D = _summon_base_pose
			s_pose.origin.y -= rise
			s_pose.origin.y += 0.025 * sin(clock * 2.4)
			_summon_node.transform = s_pose
			var s_angle: float = 0.075 * (1.0 - timer / dur) if mode == "wind" else 0.02 * sin(clock * 2.6)
			_summon_node.rotate_z(s_angle)
			_summon_node.rotate_x(-_summon_hit)
			if mode == "stun":
				_summon_node.position.x += sin(clock * 40.0) * 0.055
			if glow != null:
				glow.position = Vector3(_summon_node.position.x, _summon_node.position.y, _summon_node.position.z - 0.18)
			var s_mat := _summon_node.material_override as ShaderMaterial
			if s_mat != null:
				s_mat.set_shader_parameter("heavy_rim", rim)
				s_mat.set_shader_parameter("hit_flash", _summon_hit / 0.15)
				s_mat.set_shader_parameter("burn_amount", burn_amt)
				s_mat.set_shader_parameter("retreat_fade", 0.0)
			if sprite != null and sprite.material_override is ShaderMaterial:
				var boss_mat := sprite.material_override as ShaderMaterial
				boss_mat.set_shader_parameter("heavy_rim", 0.0)
				boss_mat.set_shader_parameter("hit_flash", 0.0)
				boss_mat.set_shader_parameter("burn_amount", 0.0)
				boss_mat.set_shader_parameter("brightness", 0.65)
			sprite.transform = rest_pose
			sprite.rotate_z(0.012 * sin(clock * 1.15))
			sprite.position.y += 0.018 * sin(clock * 1.15)
			_sync_burn_fx(_summon_node, burn_active)
			return
		else:
			if sprite != null and sprite.material_override is ShaderMaterial:
				(sprite.material_override as ShaderMaterial).set_shader_parameter("brightness", 1.0)
			if _summon_fade > 0.0:
				_summon_fade = minf(1.0, _summon_fade + dt / 0.34)
				var f_mat := _summon_node.material_override as ShaderMaterial
				if f_mat != null:
					f_mat.set_shader_parameter("retreat_fade", _summon_fade)
					f_mat.set_shader_parameter("heavy_rim", 0.0)
					f_mat.set_shader_parameter("hit_flash", 0.0)
				_summon_node.visible = _summon_fade < 0.99
				if _summon_fade >= 0.99:
					_summon_fade = 0.0
	if not _swarm_sprites.is_empty():
		for i in range(_swarm_sprites.size()):
			var mi: MeshInstance3D = _swarm_sprites[i]
			var mat: ShaderMaterial = mi.material_override as ShaderMaterial
			if not _swarm_alive[i]:
				_swarm_fade[i] = minf(1.0, _swarm_fade[i] + dt / 0.36)
				if mat != null:
					mat.set_shader_parameter("retreat_fade", _swarm_fade[i])
					mat.set_shader_parameter("heavy_rim", 0.0)
					mat.set_shader_parameter("hit_flash", 0.0)
				mi.visible = _swarm_fade[i] < 0.99
				continue
			var is_active: bool = (i == _swarm_active)
			_swarm_surge[i] = move_toward(_swarm_surge[i], 0.32 if is_active else 0.0, dt * 1.8)
			var phase_off: float = float(i) * 2.1
			var sway: float = 0.014 * sin(clock * 1.9 + phase_off)
			var bob: float = 0.024 * sin(clock * 1.7 + phase_off)
			var pose: Transform3D = _swarm_base_poses[i]
			pose.origin.z += _swarm_surge[i]
			pose.origin.y += bob
			mi.transform = pose
			if is_active:
				var active_angle: float = 0.07 * (1.0 - timer / dur) if mode == "wind" else sway
				mi.rotate_z(active_angle)
				if feint_remaining > 0.0:
					mi.position.x += sin(clock * 55.0) * 0.016
				mi.rotate_x(-hit)
				if mode == "stun":
					mi.position.x += sin(clock * 40.0) * 0.055
				if glow != null:
					glow.position = Vector3(mi.position.x, mi.position.y, mi.position.z - 0.2)
				if mat != null:
					mat.set_shader_parameter("heavy_rim", rim)
					mat.set_shader_parameter("hit_flash", hit / 0.15)
					mat.set_shader_parameter("burn_amount", burn_amt)
					mat.set_shader_parameter("brightness", 1.0)
			else:
				mi.rotate_z(sway)
				if mat != null:
					mat.set_shader_parameter("heavy_rim", 0.0)
					mat.set_shader_parameter("hit_flash", 0.0)
					mat.set_shader_parameter("burn_amount", 0.0)
					mat.set_shader_parameter("brightness", 0.78)
		var active_swarm_node: MeshInstance3D = _swarm_sprites[_swarm_active] if (_swarm_active >= 0 and _swarm_active < _swarm_sprites.size()) else null
		_sync_burn_fx(active_swarm_node, burn_active)
		return
	sprite.material_override.set_shader_parameter("heavy_rim", rim)
	sprite.material_override.set_shader_parameter("hit_flash",hit/.15)
	sprite.material_override.set_shader_parameter("burn_amount", burn_amt)
	_sync_burn_fx(sprite, burn_active)
	var sway_freq: float = 1.35 if is_boss else 2.0
	var sway_amp: float = 0.016 if is_boss else 0.009
	var angle: float = .07 * (1. - timer / dur) if mode == "wind" else sway_amp * sin(clock * sway_freq)
	sprite.transform=rest_pose
	sprite.rotate_z(angle)
	if is_boss:
		sprite.position.y += 0.022 * sin(clock * 1.35)
	if feint_remaining > 0.0:
		sprite.position.x += sin(clock * 55.0) * 0.016
	sprite.rotate_x(-hit)
	if mode=="stun": sprite.position.x+=sin(clock*40)*.055
	if transform_timer > 0.0 and not transformed and _transform_remaining < transform_timer:
		var u: float = clampf(1.0 - _transform_remaining / transform_timer, 0.0, 1.0)
		sprite.position.x += sin(clock * (22.0 + 38.0 * u)) * (0.012 + 0.045 * u * u)
		var pulse: float = 1.0 + 0.06 * u * sin(clock * 14.0)
		sprite.scale.x *= pulse
		sprite.scale.y *= pulse
		if u > 0.55:
			sprite.material_override.set_shader_parameter("heavy_rim", maxf(rim, u * 0.65))
