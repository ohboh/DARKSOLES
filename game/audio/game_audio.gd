extends Node

@export_range(-40, 0, 1) var volume_db := -3.0
@export_range(0.0, 0.15, 0.01) var pitch_variation := 0.05
@export_range(0.0, 0.3, 0.01) var door_pitch_variation := 0.12
@export var event_levels := {
	"step": -2,
	"draw": -9,
	"swing": -12,
	"impact": -9,
	"shield_raise": -13,
	"block": -11,
	"parry": -4,
	"shield_parry": -5,
	"parry_swing": -17,
	"dodge": -11,
	"dodge_success": -8,
	"bash": -11,
	"hurt": -11,
	"death": -12,
	"combat_start": -14,
	"enemy_defeated": -13,
	"door": -14,
	"door_iron": -13,
	"door_portcullis": -12,
	"chest": -13,
	"relic": -13,
	"ambush": -12,
	"chest_ambush": -2,
	"talk_spared": -13,
	"heal": -13,
	"shrine": -13,
	"cast": -12,
	"fire_hit": -14,
	"banish": -11,
	"banish_fail": -16,
	"choice": -22,
	"ui_cancel": -20,
	"ui_hover": -23,
	"break": -11,
	"layer_card": -9,
}
const DEFAULT_EVENT_LEVELS := {
	"chest_ambush": -2.0,
	"choice": -22.0,
	"ui_cancel": -20.0,
	"ui_hover": -23.0,
	"layer_card": -9.0,
	"dodge": -11.0,
	"dodge_success": -8.0,
}
const SOUNDS = {
	"bolt_release": preload("res://sfx/weapons/bolt_release.wav"),
	"heavy_release": preload("res://sfx/weapons/heavy_release.wav"),
	"draw_string": preload("res://sfx/weapons/draw_string.wav"),
	"seat_bolt": preload("res://sfx/weapons/seat_bolt.wav"),
	"tome_open": preload("res://sfx/weapons/tome_open.wav"),
	"mend": preload("res://sfx/weapons/mend.wav"),
	"branch_swing": preload("res://sfx/weapons/branch_swing.wav"),
	"branch_crush": preload("res://sfx/weapons/branch_crush.wav"),
	"branch_hit": preload("res://sfx/weapons/branch_hit.wav"),
	"crush_hit": preload("res://sfx/weapons/crush_hit.wav"),
	"step": preload("res://addons/soundza_game_sfx_starter/from freesound/footstep_1.wav"),
	"draw": preload("res://addons/soundza_game_sfx_starter/swords_melee/sword_unsheathe_2.wav"),
	"swing": [
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Sword Slash 01_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Sword Slash 02_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Sword Slash 03_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Sword Slash 04_GNOMO_WLDP.wav"),
	],
	"impact": preload("res://addons/soundza_game_sfx_starter/swords_melee/sword_hits_body.wav"),
	"shield_raise": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Shield Raised 01_GNOMO_WLDP.wav"),
	"block": [
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNImpt-MELEE_Shield Block 01_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNImpt-MELEE_Shield Block 02_GNOMO_WLDP.wav"),
		preload("res://addons/soundza_game_sfx_starter/from freesound/shield_hit.wav"),
	],
	"parry": [
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNImpt-MELEE_Parry 01_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNImpt-MELEE_Parry 02_GNOMO_WLDP.wav"),
		preload("res://addons/soundza_game_sfx_starter/from freesound/parry.wav"),
	],
	"shield_parry": [
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Shield Deflection 01_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Shield Deflection 02_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Shield Deflection 03_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Shield Deflection 04_GNOMO_WLDP.wav"),
	],
	"parry_swing": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Dodge Woosh_GNOMO_WLDP.wav"),
	"dodge": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Dodge Woosh_GNOMO_WLDP.wav"),
	"dodge_success": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Dodge Woosh_GNOMO_WLDP.wav"),
	"bash": [
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Axe Woosh 01_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Axe Woosh 02_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-MELEE_Axe Woosh 03_GNOMO_WLDP.wav"),
	],
	"hurt": [
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNImpt-MELEE_Hit Taken 01_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNImpt-MELEE_Hit Taken 02_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNImpt-MELEE_Hit Taken 03_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNImpt-MELEE_Hit Taken 04_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNImpt-MELEE_Hit Taken 05_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNImpt-MELEE_Hit Taken 06_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNImpt-MELEE_Hit Taken 07_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNImpt-MELEE_Hit Taken 08_GNOMO_WLDP.wav"),
	],
	"death": preload("res://addons/soundza_game_sfx_starter/ui_menu/ominous_stinger.wav"),
	"combat_start": [
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNStngr_Combat Start 01_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNStngr_Combat Start 02_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNStngr_Combat Start 03_GNOMO_WLDP.wav"),
	],
	"enemy_defeated": [
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-COMBAT_Enemy Defeated 01_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-COMBAT_Enemy Defeated 02_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNMisc-COMBAT_Enemy Defeated 03_GNOMO_WLDP.wav"),
	],
	"door": preload("res://addons/soundza_game_sfx_starter/doors_switches/creaky_door_open.wav"),
	"door_iron": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Ambiences & Environment/DOORDungn_Squeaky Prison Door 01_GNOMO_WLDP.wav"),
	"door_portcullis": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Ambiences & Environment/DOORDungn_Door Unlock 01_GNOMO_WLDP.wav"),
	"chest": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/UI & Interaction/DSGNStngr-USABLE_Keys 01_GNOMO_WLDP.wav"),
	"relic": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/UI & Interaction/DSGNStngr-USABLE_Checkpoint Stinger 01_GNOMO_WLDP.wav"),
	"ambush": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/DSGNStngr-COMBAT_Enemy Summoned 01_GNOMO_WLDP.wav"),
	"chest_ambush": preload("res://addons/soundza_game_sfx_starter/hits_impacts/cinematic_impact_hit.wav"),
	"talk_spared": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/UI & Interaction/DSGNStngr_Character Recruited 01_GNOMO_WLDP.wav"),
	"heal": [
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/UI & Interaction/DSGNStngr-USABLE_Potion Use 01_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/UI & Interaction/DSGNStngr-USABLE_Potion Use 02_GNOMO_WLDP.wav"),
	],
	"shrine": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/UI & Interaction/DSGNStngr-USABLE_Vitality Pickup 01_GNOMO_WLDP.wav"),
	"cast": preload("res://sfx/weapons/fireball_launch.wav"),
	"fire_hit": [
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/MAGSpel-MAGIC_Fireball Impact 01_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/MAGSpel-MAGIC_Fireball Impact 02_GNOMO_WLDP.wav"),
	],
	"banish": [
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/MAGSpel-MAGIC_Freeze Break 01_GNOMO_WLDP.wav"),
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Movement & Combat/MAGSpel-MAGIC_Freeze Impact 01_GNOMO_WLDP.wav"),
	],
	"banish_fail": preload("res://addons/soundza_game_sfx_starter/magic/soft_poof.wav"),
	"choice": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/UI & Interaction/UIMisc-UI_Confirm 01_GNOMO_WLDP.wav"),
	"ui_cancel": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/UI & Interaction/UIMisc-UI_Cancel 01_GNOMO_WLDP.wav"),
	"ui_hover": preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/UI & Interaction/UIMisc-UI_Hover 01_GNOMO_WLDP.wav"),
	"break": [
		preload("res://sfx/Lo-Fi Lo-Fantasy SFX Pack/WAV/Ambiences & Environment/DOORDungn_Dungeon Door Closed 01_GNOMO_WLDP.wav"),
		preload("res://addons/soundza_game_sfx_starter/doors_switches/break_crack_door.wav"),
	],
	"layer_card": preload("res://addons/soundza_game_sfx_starter/ui_menu/ominous_stinger.wav"),
}
@export var impact_sounds: Dictionary[String, AudioStream] = {
	"flesh": SOUNDS["impact"],
	"bone": preload("res://addons/soundza_game_sfx_starter/from freesound/bone_hit.wav"),
	"slime": preload("res://addons/soundza_game_sfx_starter/hits_impacts/wet_impact_flesh_hit.wav"),
	"wood": preload("res://addons/soundza_game_sfx_starter/hits_impacts/woody_baseball_bonk.wav"),
	"metal": preload("res://addons/soundza_game_sfx_starter/swords_melee/short_metallic_impact_hit.wav"),
	"shield": preload("res://addons/soundza_game_sfx_starter/from freesound/shield_hit.wav"),
	"spectral": preload("res://addons/soundza_game_sfx_starter/magic/puff_of_smoke.wav"),
}
const MONSTER_SOUNDS := {
	"slime": {
		"emerge": "res://sfx/Monster Sounds/Slime/Slime_Emerge.ogg",
		"attack": "res://sfx/Monster Sounds/Slime/Slime_Attack.ogg",
		"damage": "res://sfx/Monster Sounds/Slime/Slime_Damage.ogg",
		"death": "res://sfx/Monster Sounds/Slime/Slime_Death.ogg",
	},
	"spider": {
		"emerge": "res://sfx/Monster Sounds/Spider/Spider_Emerge.ogg",
		"attack": "res://sfx/Monster Sounds/Spider/Spider_Attack.ogg",
		"heavy_attack": "res://sfx/Monster Sounds/Spider/Bonus_Spider_Netshot_Attack.ogg",
		"damage": "res://sfx/Monster Sounds/Spider/Spider_Damage.ogg",
		"death": "res://sfx/Monster Sounds/Spider/Spider_Death.ogg",
	},
	"ghost": {
		"emerge": "res://sfx/Monster Sounds/Ghost/Ghost_Emerge.ogg",
		"attack": "res://sfx/Monster Sounds/Ghost/Ghost_Attack.ogg",
		"damage": "res://sfx/Monster Sounds/Ghost/Ghost_Damage.ogg",
		"death": "res://sfx/Monster Sounds/Ghost/Ghost_Death.ogg",
	},
	"orc": {
		"emerge": "res://sfx/Monster Sounds/Orc/Orc_Emerge.ogg",
		"attack": "res://sfx/Monster Sounds/Orc/Orc_Attack.ogg",
		"damage": "res://sfx/Monster Sounds/Orc/Orc_Damage.ogg",
		"death": "res://sfx/Monster Sounds/Orc/Orc_Death.ogg",
	},
	"behemoth": {
		"emerge": "res://sfx/Monster Sounds/Behemoth/Behemoth_Emerge.ogg",
		"attack": "res://sfx/Monster Sounds/Behemoth/Behemoth_Attack.ogg",
		"damage": "res://sfx/Monster Sounds/Behemoth/Behemtoh_Damage.ogg",
		"death": "res://sfx/Monster Sounds/Behemoth/Behemoth_Death.ogg",
		"step": "res://sfx/Monster Sounds/Behemoth/Behemoth_Step.ogg",
	},
	"bat": {
		"emerge": "res://sfx/Monster Sounds/Bat/Bat_Emerge.ogg",
		"attack": "res://sfx/Monster Sounds/Bat/Bat_Attack.ogg",
		"heavy_attack": "res://sfx/Monster Sounds/Bat/Bonus_Bat_Sonic_Attack.ogg",
		"damage": "res://sfx/Monster Sounds/Bat/Bat_Damage.ogg",
		"death": "res://sfx/Monster Sounds/Bat/Bat_Death.ogg",
	},
	"dragon": {
		"emerge": "res://sfx/Monster Sounds/Dragon/Dragon_Emerge.ogg",
		"attack": "res://sfx/Monster Sounds/Dragon/Dragon_Attack.ogg",
		"damage": "res://sfx/Monster Sounds/Dragon/Dragon_Damage.ogg",
		"death": "res://sfx/Monster Sounds/Dragon/Dragon_Death.ogg",
	},
	"hornet": {
		"emerge": "res://sfx/Monster Sounds/Hornet/Hornet_Emerge.ogg",
		"attack": "res://sfx/Monster Sounds/Hornet/Hornet_Attack.ogg",
		"damage": "res://sfx/Monster Sounds/Hornet/Hornet_Damage.ogg",
		"death": "res://sfx/Monster Sounds/Hornet/Hornet_Death.ogg",
	},
}
## Small nonverbal banks for human characters, quiet NPC greetings, and major bosses.
## Keep these to grunts, effort sounds, and growls; dialogue stays in the text UI.
const CHARACTER_VOICES := {
	"warrior": {
		"bark": [
			"res://sfx/Warrior Pack/hup3.wav",
			"res://sfx/Warrior Pack/hut2.wav",
		],
		"emerge": "res://sfx/Warrior Pack/hup3.wav",
		"attack": [
			"res://sfx/Warrior Pack/lightattack4.wav",
			"res://sfx/Warrior Pack/lightattack2.wav",
		],
		"heavy_attack": "res://sfx/Warrior Pack/attack3.wav",
		"damage": [
			"res://sfx/Warrior Pack/hit2.wav",
			"res://sfx/Warrior Pack/hit3.wav",
		],
	},
	"beast": {
		"bark": "res://sfx/Monsters/Monster_SoftGrowl1.mp3",
		"emerge": "res://sfx/Monsters/Monster_SoftGrowl1.mp3",
		"attack": "res://sfx/Monsters/Monster_Growl9.mp3",
		"heavy_attack": "res://sfx/Monsters/Monster_Roar13.mp3",
		"damage": "res://sfx/Monsters/Monster_Grunt2.mp3",
	},
	"undead": {
		"emerge": "res://sfx/Monsters/Monster_Groan2.mp3",
		"attack": [
			"res://sfx/Monsters/Monster_Grunt1.mp3",
			"res://sfx/Monsters/Monster_Grunt4.mp3",
		],
		"heavy_attack": "res://sfx/Monsters/Monster_Roar7.mp3",
		"damage": [
			"res://sfx/Monsters/Monster_Groan3.mp3",
			"res://sfx/Monsters/Monster_Grunt2.mp3",
		],
	},
	"boss": {
		"emerge": [
			"res://sfx/Monsters/Monster_Roar7.mp3",
			"res://sfx/Monsters/Monster_ShortRoar1.mp3",
		],
		"attack": [
			"res://sfx/Monsters/Monster_Growl9.mp3",
			"res://sfx/Monsters/Monster_Growl14.mp3",
		],
		"heavy_attack": [
			"res://sfx/Monsters/Monster_Roar10.mp3",
			"res://sfx/Monsters/Monster_Roar13.mp3",
		],
		"damage": [
			"res://sfx/Monsters/Monster_Groan3.mp3",
			"res://sfx/Monsters/Monster_Grunt2.mp3",
		],
	},
}
const CHARACTER_VOICE_CHANCE := {
	"attack": 0.5,
	"heavy_attack": 0.7,
	"damage": 0.6,
}
const ENEMY_EVENT_LEVELS := {
	"emerge": -4.0,
	"attack": -6.0,
	"heavy_attack": -4.0,
	"damage": -6.0,
	"death": -3.0,
	"step": 2.0,
}
const MONSTER_GAIN_DB := {
	"slime": 10.0,
	"spider": 8.0,
	"ghost": 0.0,
	"orc": -2.0,
	"behemoth": 8.0,
	"bat": 4.0,
	"dragon": -1.0,
	"hornet": 4.0,
	"warrior": -3.0,
	"beast": 0.0,
	"undead": -1.0,
	"boss": 1.0,
}
var _monster_cache: Dictionary = {}
@export_group("Music")
@export_range(-40, 0, 1) var music_volume_db := -20.0
@export_range(0.1, 5.0, 0.1) var music_crossfade_seconds := 1.5
@export var title_music: AudioStream = preload("res://music/Bonfires_dark_fantasy/WAV_Mistridden_Woods.ogg")
@export var gameplay_music: AudioStream = preload("res://music/Bonfires_dark_fantasy/WAV_Necrons_Tower.ogg")
@export var sump_music: AudioStream = preload("res://music/Bonfires_dark_fantasy/WAV_Ruins_In_The_Deep.ogg")
@export var forest_music: AudioStream = preload("res://music/Bonfires_dark_fantasy/WAV_Voices_From_The_Grove.ogg")
var music_players: Array[AudioStreamPlayer] = []
var music_tween: Tween
var music_gameplay := false
var active_layer: int = 0
var active_music_index: int = 0
@export var footstep_samples: Array[AudioStream] = [
	preload("res://addons/soundza_game_sfx_starter/from freesound/footstep_1.wav"),
	preload("res://addons/soundza_game_sfx_starter/from freesound/footstep_2.wav"),
	preload("res://addons/soundza_game_sfx_starter/from freesound/footstep_3.wav"),
	preload("res://addons/soundza_game_sfx_starter/from freesound/footstep_4.wav"),
	preload("res://addons/soundza_game_sfx_starter/from freesound/footstep_5.wav"),
]
var last_footstep := -1
var last_variant: Dictionary = {}
var last_played_event := ""
var last_played_stream: AudioStream = null
var playback_speed := 1.0
var base_pitches: Dictionary[AudioStreamPlayer, float] = {}
var voices: Array[AudioStreamPlayer] = []
var random := RandomNumberGenerator.new()
var cursor := 0
var previous_distance := 0.0
var step_distance := 0.0

func _ready():
	add_to_group("game_audio")
	for stream in [title_music, gameplay_music, sump_music, forest_music]:
		var player := AudioStreamPlayer.new()
		player.stream = stream
		player.volume_db = -80.0
		add_child(player)
		music_players.append(player)
	music_players[0].volume_db = music_volume_db
	music_players[0].play()
	active_music_index = 0
	random.randomize()
	for i in 10:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
		base_pitches[voice] = 1.0

func play_impact(enemy):
	var sound: AudioStream = enemy.impact_sound
	if sound == null:
		sound = impact_sounds.get(enemy.impact_material, SOUNDS["impact"])
	play("impact", sound)

func _pick_variant(key: String, pool: Array) -> Variant:
	var idx := random.randi_range(0, pool.size() - 1)
	if pool.size() > 1 and last_variant.get(key, -1) == idx:
		idx = (idx + random.randi_range(1, pool.size() - 1)) % pool.size()
	last_variant[key] = idx
	return pool[idx]

func _acquire_voice() -> AudioStreamPlayer:
	var voice := voices[cursor]
	for available in voices:
		if not available.playing:
			voice = available
			break
	cursor = (cursor + 1) % voices.size()
	return voice

func _play_on_voice(voice: AudioStreamPlayer, stream: AudioStream, level_db: float, var_range: float, base_pitch: float = 1.0):
	voice.stream = stream
	voice.volume_db = volume_db + level_db
	base_pitches[voice] = base_pitch * random.randf_range(1.0 - var_range, 1.0 + var_range)
	voice.pitch_scale = base_pitches[voice] * playback_speed
	voice.play()

# Voice paths are included explicitly in the Android preset. Load only the chosen clip.
func _voice_stream(bank: Dictionary, voice_set: String, kind: String) -> AudioStream:
	var entry = bank.get(kind)
	if entry == null:
		return null
	var path: String = _pick_variant(voice_set + "_" + kind, entry) if entry is Array else entry
	if not _monster_cache.has(path):
		_monster_cache[path] = load(path)
	return _monster_cache[path] as AudioStream

func play_monster_sound(voice_set: String, kind: String, pitch_mult: float = 1.0) -> bool:
	var bank: Dictionary = CHARACTER_VOICES.get(voice_set, MONSTER_SOUNDS.get(voice_set, {}))
	var fallback := kind == "heavy_attack" and not bank.has(kind)
	var stream := _voice_stream(bank, voice_set, "attack" if fallback else kind)
	if stream == null:
		return false
	var voice: AudioStreamPlayer = _acquire_voice()
	var base_level: float = float(event_levels.get("enemy_" + kind, ENEMY_EVENT_LEVELS.get(kind, -6.0)))
	var gain: float = float(MONSTER_GAIN_DB.get(voice_set, 0.0))
	var final_pitch: float = pitch_mult
	if fallback:
		final_pitch *= 0.88
	_play_on_voice(voice, stream, base_level + gain, pitch_variation, final_pitch)
	return true

func play_npc_bark(voice_set: String, pitch_mult: float = 1.0) -> bool:
	var stream := _voice_stream(CHARACTER_VOICES.get(voice_set, {}), voice_set, "bark")
	if stream == null:
		return false
	var voice: AudioStreamPlayer = _acquire_voice()
	_play_on_voice(voice, stream, -13.0, 0.08, pitch_mult)
	return true

func play_enemy(enemy, kind: String) -> bool:
	if enemy == null:
		return false
	var voice_set: String = enemy.voice_set
	var pitch_mult: float = enemy.voice_pitch
	if CHARACTER_VOICES.has(voice_set) and CHARACTER_VOICE_CHANCE.has(kind) and random.randf() > float(CHARACTER_VOICE_CHANCE[kind]):
		return false
	return play_monster_sound(voice_set, kind, pitch_mult)

func play_feint(enemy):
	if enemy == null:
		return
	var mat_val = enemy.get("impact_material")
	var mat: String = str(mat_val) if mat_val != null else "flesh"
	var sound: AudioStream = impact_sounds.get(mat, SOUNDS["impact"])
	var voice: AudioStreamPlayer = _acquire_voice()
	_play_on_voice(voice, sound, -6.0, pitch_variation, 0.78)

func play(event: String, override_sound: AudioStream = null):
	if not SOUNDS.has(event): return
	var voice: AudioStreamPlayer = _acquire_voice()
	var chosen: AudioStream
	if override_sound != null:
		chosen = override_sound
	elif event == "step" and not footstep_samples.is_empty():
		var index := random.randi_range(0, footstep_samples.size() - 1)
		if index == last_footstep and footstep_samples.size() > 1:
			index = (index + random.randi_range(1, footstep_samples.size() - 1)) % footstep_samples.size()
		last_footstep = index
		chosen = footstep_samples[index]
	else:
		var entry = SOUNDS[event]
		chosen = _pick_variant(event, entry) if entry is Array else entry
	last_played_event = event
	last_played_stream = chosen
	var variation := door_pitch_variation if event.begins_with("door") else pitch_variation
	var base_pitch: float = 0.82 if (event == "step" and active_layer >= 3) else (0.86 if (event == "step" and active_layer >= 2) else (0.93 if (event == "step" and active_layer >= 1) else 1.0))
	_play_on_voice(voice, chosen, float(event_levels.get(event, DEFAULT_EVENT_LEVELS.get(event, -12.0))), variation, base_pitch)

func set_playback_speed(speed: float):
	speed = clampf(speed, 0.05, 2.0)
	if is_equal_approx(speed, playback_speed): return
	playback_speed = speed
	for voice in voices:
		voice.pitch_scale = base_pitches[voice] * playback_speed

func reset():
	set_playback_speed(1.0)
	for voice in voices: voice.stop()
	previous_distance = 0.0
	step_distance = 0.0

func update_steps(distance: float, walking: bool, steps_per_tile: float):
	var travelled := maxf(0.0, distance-previous_distance)
	previous_distance = distance
	if not walking: return
	step_distance += travelled
	if step_distance >= 1.0 / steps_per_tile:
		step_distance = fmod(step_distance, 1.0 / steps_per_tile)
		play("step")


func _crossfade_music_to(target_idx: int):
	if target_idx < 0 or target_idx >= music_players.size() or target_idx == active_music_index:
		return
	var prev_idx: int = active_music_index
	active_music_index = target_idx
	if music_tween and music_tween.is_valid():
		music_tween.kill()
	if not music_players[target_idx].playing:
		music_players[target_idx].volume_db = -80.0
		music_players[target_idx].play()
	music_tween = create_tween().set_parallel(true)
	for i in music_players.size():
		if i == target_idx:
			music_tween.tween_property(music_players[i], "volume_db", music_volume_db, music_crossfade_seconds)
		elif music_players[i].playing:
			music_tween.tween_property(music_players[i], "volume_db", -80.0, music_crossfade_seconds)
	if prev_idx != target_idx:
		music_tween.chain().tween_callback(func():
			for i in music_players.size():
				if i != active_music_index and music_players[i].playing:
					music_players[i].stop()
		)

func set_layer_audio(layer_idx: int):
	active_layer = layer_idx
	if not music_gameplay:
		return
	var target: int = 3 if layer_idx >= 2 else (2 if layer_idx >= 1 else 1)
	_crossfade_music_to(target)

func start_gameplay_music():
	if music_gameplay: return
	music_gameplay = true
	var target: int = 3 if active_layer >= 2 else (2 if active_layer >= 1 else 1)
	_crossfade_music_to(target)
