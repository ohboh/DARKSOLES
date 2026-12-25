@tool
extends Node3D

signal finished

## Auto-play when added at runtime. Disabled by run.gd so playback starts after the black hold.
@export var autoplay := true
@export var monk_animation := &"Monk_PutOnBucket"
@export var bucket_animation := &"Bucket_PutOnBucket"
@export_range(0.25, 2.0, 0.05) var playback_speed := 1.0
## Animation tracks in john.glb begin at frame 1 (0.04167s at 24 fps).
@export_range(0.0, 4.0, 0.01) var start_time := 0.042
## Brief hold on the final pose before emitting finished.
@export_range(0.0, 4.0, 0.01) var end_hold := 0.15
## Scrub this in the Inspector while editing Camera3D and lights in the 3D viewport.
@export_range(0.0, 4.0, 0.01) var editor_preview_time := 0.042:
	set(value):
		editor_preview_time = value
		if Engine.is_editor_hint() and is_inside_tree():
			_apply_editor_preview()
@export var candle_flicker := true
@export_range(0.0, 0.25, 0.005) var flicker_strength := 0.06
@export_group("Audio")
@export var sfx_enabled := true
@export_range(0.0, 4.0, 0.01) var lift_cue_time := 0.18
@export_range(0.0, 4.0, 0.01) var seat_cue_time := 0.72
@export_range(0.0, 4.0, 0.01) var rim_cue_time := 0.68
@export_range(0.0, 4.0, 0.01) var impact_cue_time := 0.72
@export_range(0.0, 4.0, 0.01) var robe_drop_cue_time := 1.02
@export_range(0.0, 4.0, 0.01) var head_raise_cue_time := 3.12

@onready var john: Node3D = $John
@onready var key_light: OmniLight3D = get_node_or_null("KeyLight")
@onready var rim_light: OmniLight3D = get_node_or_null("RimLight")

var _monk_player: AnimationPlayer
var _bucket_player: AnimationPlayer
var _audio_cues: Array[Dictionary] = []
var _playing := false
var _elapsed := 0.0
var _key_energy := 2.2
var _rim_energy := 2.6

func _ready() -> void:
	if key_light:
		_key_energy = key_light.light_energy
	if rim_light:
		_rim_energy = rim_light.light_energy
	_ensure_players()
	if Engine.is_editor_hint():
		call_deferred("_apply_editor_preview")
		return
	# Pose immediately at start_time so the first rendered frame is never T-pose.
	_seek_pose(start_time)
	if autoplay:
		if finished.get_connections().is_empty():
			_run_standalone_preview()
		else:
			play_cutscene()

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if _playing:
		_update_audio_cues()
	if not candle_flicker:
		return
	_elapsed += delta
	var wave := 1.0 + flicker_strength * (0.65 * sin(_elapsed * 7.3) + 0.35 * sin(_elapsed * 15.1))
	if key_light:
		key_light.light_energy = _key_energy * wave
	if rim_light:
		rim_light.light_energy = _rim_energy * (1.0 + flicker_strength * 0.45 * sin(_elapsed * 9.7 + 1.2))

func _find_animation_player(root: Node) -> AnimationPlayer:
	if root == null:
		return null
	var direct := root.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if direct:
		return direct
	for child in root.get_children():
		if child is AnimationPlayer:
			return child
		var found := _find_animation_player(child)
		if found:
			return found
	return null

func _ensure_players() -> bool:
	if _monk_player != null and is_instance_valid(_monk_player) and _bucket_player != null and is_instance_valid(_bucket_player):
		return true
	if john == null:
		john = get_node_or_null("John")
	_monk_player = _find_animation_player(john)
	if _monk_player == null:
		push_warning("BucketCutscene: no AnimationPlayer found under John.")
		return false
	var lib := _monk_player.get_animation_library("")
	if lib == null:
		return false
	_bucket_player = john.get_node_or_null("_BucketSyncPlayer") as AnimationPlayer
	if _bucket_player == null:
		_bucket_player = AnimationPlayer.new()
		_bucket_player.name = "_BucketSyncPlayer"
		john.add_child(_bucket_player)
		# Intentionally leave owner unset so this internal sync player is never saved into the .tscn.
	var target_root := _monk_player.get_node_or_null(_monk_player.root_node)
	if target_root:
		_bucket_player.root_node = _bucket_player.get_path_to(target_root)
	# Strip Monk_Rig rest-pose tracks from a duplicate of bucket_animation so it never overrides Monk_PutOnBucket.
	if not _bucket_player.has_animation_library("") and _monk_player.has_animation(bucket_animation):
		var bucket_only := _monk_player.get_animation(bucket_animation).duplicate(true) as Animation
		for i in range(bucket_only.get_track_count() - 1, -1, -1):
			var p := str(bucket_only.track_get_path(i))
			if not p.begins_with("Bucket_Rig"):
				bucket_only.remove_track(i)
		var bucket_lib := AnimationLibrary.new()
		bucket_lib.add_animation(bucket_animation, bucket_only)
		_bucket_player.add_animation_library("", bucket_lib)
	return true

func _seek_pose(t: float) -> void:
	if not _ensure_players():
		return
	_monk_player.stop()
	_bucket_player.stop()
	if _monk_player.has_animation(monk_animation):
		_monk_player.assigned_animation = monk_animation
		var max_t := _monk_player.get_animation(monk_animation).length
		_monk_player.seek(clampf(t, 0.0, max_t), true)
	if _bucket_player.has_animation(bucket_animation):
		_bucket_player.assigned_animation = bucket_animation
		var max_bt := _bucket_player.get_animation(bucket_animation).length
		_bucket_player.seek(clampf(t, 0.0, max_bt), true)

func _apply_editor_preview() -> void:
	if not _ensure_players():
		return
	_seek_pose(editor_preview_time)

func _stop_all_sfx() -> void:
	var audio_root := get_node_or_null("Audio")
	if audio_root == null:
		return
	for child in audio_root.get_children():
		if child is AudioStreamPlayer:
			(child as AudioStreamPlayer).stop()

func _reset_audio_cues(from_time: float) -> void:
	_stop_all_sfx()
	_audio_cues.clear()
	var cue_defs := [
		["Audio/BucketLift", lift_cue_time],
		["Audio/BucketSeat", seat_cue_time],
		["Audio/BucketRim", rim_cue_time],
		["Audio/BucketImpact", impact_cue_time],
		["Audio/RobeDrop", robe_drop_cue_time],
		["Audio/HeadRaiseStinger", head_raise_cue_time],
	]
	for entry in cue_defs:
		var player := get_node_or_null(entry[0]) as AudioStreamPlayer
		if player == null:
			continue
		var cue_time: float = float(entry[1])
		_audio_cues.append({
			"player": player,
			"time": cue_time,
			"fired": cue_time < from_time,
		})

func _update_audio_cues(forced_time: float = -1.0) -> void:
	if not sfx_enabled:
		return
	var pos := forced_time
	if pos < 0.0:
		if _monk_player != null and _monk_player.is_playing():
			pos = _monk_player.current_animation_position
		elif _bucket_player != null and _bucket_player.is_playing():
			pos = _bucket_player.current_animation_position
		else:
			return
	for cue in _audio_cues:
		if not cue["fired"] and pos >= float(cue["time"]):
			cue["fired"] = true
			(cue["player"] as AudioStreamPlayer).play()

func play_cutscene() -> void:
	if _playing:
		return
	if not _ensure_players():
		finished.emit()
		return
	_playing = true
	_monk_player.speed_scale = playback_speed
	_bucket_player.speed_scale = playback_speed
	var has_monk := _monk_player.has_animation(monk_animation)
	var has_bucket := _bucket_player.has_animation(bucket_animation)
	_seek_pose(start_time)
	_reset_audio_cues(start_time)
	if has_monk:
		_monk_player.play(monk_animation)
		_monk_player.seek(start_time, true)
	if has_bucket:
		_bucket_player.play(bucket_animation)
		_bucket_player.seek(start_time, true)
	if has_monk:
		await _monk_player.animation_finished
	elif has_bucket:
		await _bucket_player.animation_finished
	_update_audio_cues(4.0)
	if not is_inside_tree():
		_playing = false
		return
	if end_hold > 0.0:
		await get_tree().create_timer(end_hold).timeout
	_playing = false
	finished.emit()

func _run_standalone_preview() -> void:
	var overlay := get_node_or_null("Overlay") as CanvasLayer
	var black := ColorRect.new()
	black.color = Color(0, 0, 0, 1)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if overlay:
		overlay.add_child(black)
	else:
		add_child(black)
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	while is_inside_tree():
		_seek_pose(start_time)
		black.color.a = 1.0
		await get_tree().create_timer(0.35).timeout
		if not is_inside_tree():
			break
		play_cutscene()
		await create_tween().tween_property(black, "color:a", 0.0, 0.45).finished
		await finished
		if not is_inside_tree():
			break
		await create_tween().tween_property(black, "color:a", 1.0, 0.45).finished
		await get_tree().create_timer(0.8).timeout
