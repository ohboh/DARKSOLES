extends Control

const WORDS = preload("res://game/dialogue/narrative/conversation.tres")
const END = preload("res://game/dialogue/narrative/game_over.tres")
const LOOT = preload("res://game/dialogue/narrative/treasure.tres")
const GIFTS = preload("res://game/dialogue/narrative/boss_reward.tres")
const TWO_HANDED_ACTIONS := ["Swing", "Crush", "Cleave", "Brace"]

var run
@onready var slot_picker = $Relic/SlotPicker
var _had_overlay_draw := false
const STICK_DEADZONE := 0.58
const STICK_RELEASE := 0.30
const TRIGGER_PRESS := 0.55
const TRIGGER_RELEASE := 0.25
var _pause_index: int = 0
var _pause_cursor: bool = false
var _stick_latch: Vector2i = Vector2i.ZERO
var _lt_pressed: bool = false
var _rt_pressed: bool = false
const SWIPE_MIN_RATIO := 0.075
var _swipe_active: bool = false
var _swipe_triggered: bool = false
var _swipe_start: Vector2 = Vector2.ZERO
var _swipe_index: int = -1
@export var descriptions={"Shield Bash":"Staggers a foe.","Fireball":"Burns the nearest foe. 2x damage to beasts.","Mend":"Restores one life.","Banish":"Oneshot undead. Does nothing to other foes.","Prayer":"Gradually restores 3 life over time."}
@export_group("Layer Title Fonts")
@export var gaol_title_font: Font
@export var sump_title_font: Font
@export var underwood_title_font: Font
@export var undergloom_title_font: Font
var _gaol_resolved_font: Font
var _sump_resolved_font: Font
var _underwood_resolved_font: Font
var _undergloom_resolved_font: Font
var _play_slots: Array[Button] = []
var _play_captions: Array[Label] = []
var _play_frames: Array[Control] = []
const IMBUE_COLORS := {"Flaming": Color("ff3930"), "Holy": Color("ffca45"), "Heavy": Color("30569e")}
var _play_icons: Array[Node] = []
var _play_cooldowns: Array[ColorRect] = []
var _last_steps: int = -1
var _last_dregs: int = -1
var _last_notice: String = "__init__"
var _last_dialogue_text: String = "__init__"
var _last_dialogue_chars: int = -1
var _last_slot_captions: Array[String] = ["", "", ""]
@onready var _dregs_count: Label = $DregsBar/Count
@onready var _play_distance: Label = $Play/Distance
@onready var _play_notice: Label = $Play/Notice
@onready var _play_talk: Button = $Play/Talk
@onready var _play_dialogue: Label = $Play/Dialogue
@onready var _play_boss_bar: Control = $Play/BossBar
@onready var _play_boss_name: Label = $Play/BossBar/Name
@onready var _play_boss_fill: Control = $Play/BossBar/Track/Fill
@onready var _play_branch_prompt: Control = $Play/BranchPrompt

func _resolve_optional_font(explicit: Font, paths: PackedStringArray) -> Font:
	if explicit != null:
		return explicit
	for path in paths:
		if ResourceLoader.exists(path):
			var loaded = load(path)
			if loaded is Font:
				return loaded as Font
	return null

func _layer_title_font(layer_idx: int) -> Font:
	if layer_idx >= 3:
		if _undergloom_resolved_font == null:
			_undergloom_resolved_font = _resolve_optional_font(undergloom_title_font, PackedStringArray(["res://art/fonts/undergloom_title.ttf", "res://art/fonts/undergloom_title.otf"]))
		return _undergloom_resolved_font
	if layer_idx >= 2:
		if _underwood_resolved_font == null:
			_underwood_resolved_font = _resolve_optional_font(underwood_title_font, PackedStringArray(["res://art/fonts/underwood_title.ttf", "res://art/fonts/underwood_title.otf"]))
		return _underwood_resolved_font
	if layer_idx >= 1:
		if _sump_resolved_font == null:
			_sump_resolved_font = _resolve_optional_font(sump_title_font, PackedStringArray(["res://art/fonts/sump_title.ttf", "res://art/fonts/sump_title.otf"]))
		return _sump_resolved_font
	if _gaol_resolved_font == null:
		_gaol_resolved_font = _resolve_optional_font(gaol_title_font, PackedStringArray(["res://art/fonts/gaol_title.ttf", "res://art/fonts/gaol_title.otf"]))
	return _gaol_resolved_font

func _weapon_preview() -> Node:
	var preview_node: Node = get_node_or_null("../WeaponPreview")
	return preview_node if preview_node != null else get_node_or_null("WeaponPreview")

func bind(controller):
	run=controller
	$Title/DevWarning.text = run.OPENING.development_warning
	$Death/Heading.text = END.heading
	$Death/Restart.text = END.restart
	$DevEnd/Eyebrow.text = END.victory
	$DevEnd/Heading.text = END.ending
	$DevEnd/Message.text = END.message
	$DevEnd/Restart.text = END.again
	$Treasure/Heading.text = LOOT.chest
	$Treasure/Question.text = LOOT.question
	$Treasure/BottomRow/Open.text = LOOT.open_chest
	$Treasure/BottomRow/Leave.text = LOOT.leave_chest
	$BossReward/Heading.text = GIFTS.heading
	$BossReward/Back.text = WORDS.back
	$PageHint.text = WORDS.advance
	slot_picker.bind_button($Play/Talk, run.begin_talk)
	$Title/Descend.pressed.connect(run.request_run)
	$Death/Restart.pressed.connect(run.request_run)
	$DevEnd/Restart.pressed.connect(run.request_run)
	$Treasure/BottomRow/Open.pressed.connect(run.decide_treasure.bind(true))
	$Treasure/BottomRow/Leave.pressed.connect(run.decide_treasure.bind(false))
	slot_picker.accepted.connect(run.accept_slot_picker)
	slot_picker.cancelled.connect(run.cancel_slot_picker)
	slot_picker.instruction.connect(func(text): $Relic/Instruction.text = text)
	slot_picker.bind_button($Relic/Leave, run.replace_slot.bind(-1))
	$PauseButton.pressed.connect(run.toggle_pause)
	$Pause/Resume.pressed.connect(run.toggle_pause)
	$Pause/PsxToggle.pressed.connect(run.toggle_psx_mode)
	$Pause/BilinearToggle.pressed.connect(run.toggle_bilinear_filtering)
	$Pause/Restart.pressed.connect(run.restart_from_pause)
	$Pause/DevPanel/Row1/Gaol.pressed.connect(run.dev_warp_layer.bind(0))
	$Pause/DevPanel/Row1/Sump.pressed.connect(run.dev_warp_layer.bind(1))
	$Pause/DevPanel/Row1/Forest.pressed.connect(run.dev_warp_layer.bind(2))
	$Pause/DevPanel/Row1/Shroom.pressed.connect(run.dev_warp_layer.bind(3))
	$Pause/DevPanel/Row2/Boss.pressed.connect(run.dev_warp_boss)
	$Pause/DevPanel/Row2/Merchant.pressed.connect(run.dev_warp_merchant)
	$Pause/DevPanel/Row2/Reward.pressed.connect(run.dev_open_boss_reward)
	$Pause/DevPanel/Row2/Boost.pressed.connect(run.dev_boost)
	$Pause/DevPanel/Row3/GodMode.pressed.connect(run.dev_toggle_god_mode)
	$Pause/DevPanel/Row3/ItemToggle.pressed.connect(_toggle_dev_item_menu)
	$Pause/DevPanel/ItemMenu/Margin/List/Sword.pressed.connect(_pick_dev_item.bind("sword"))
	$Pause/DevPanel/ItemMenu/Margin/List/Shield.pressed.connect(_pick_dev_item.bind("shield"))
	$Pause/DevPanel/ItemMenu/Margin/List/Tome.pressed.connect(_pick_dev_item.bind("tome"))
	$Pause/DevPanel/ItemMenu/Margin/List/Crossbow.pressed.connect(_pick_dev_item.bind("crossbow"))
	$Pause/DevPanel/ItemMenu/Margin/List/Greatsword.pressed.connect(_pick_dev_item.bind("greatsword"))
	$Pause/DevPanel/ItemMenu/Margin/List/Branch.pressed.connect(_pick_dev_item.bind("branch"))
	$Pause/DevPanel/ItemMenu/Margin/List/Cross.pressed.connect(_pick_dev_item.bind("cross"))
	$Pause/DevPanel/ItemMenu/Margin/List/Wraps.pressed.connect(_pick_dev_item.bind("wraps"))
	$Pause/DevPanel/ItemMenu/Margin/List/Prosthetic.pressed.connect(_pick_dev_item.bind("prosthetic"))
	$Merchant/Leave.pressed.connect(run.merchant_back_or_leave)
	$BossReward/Back.pressed.connect(run.boss_reward_back)
	for i in 3:
		var ps: Button = get_node("Play/BottomRow/Slot%d"%(i+1))
		_play_slots.append(ps)
		_play_captions.append(ps.get_node("Caption") as Label)
		_play_frames.append(ps.get_node("Frame") as Control)
		_play_icons.append(ps.get_node("Icon"))
		_play_cooldowns.append(ps.get_node("Cooldown") as ColorRect)
		slot_picker.bind_button(get_node("Relic/BottomRow/Slot%d"%(i+1)), pickup_button.bind(i))
		ps.pressed.connect(run.act.bind(i))
		ps.button_up.connect(run.release_slot.bind(i))
		slot_picker.bind_button(get_node("Merchant/BottomRow/Item%d"%(i+1)), run.merchant_option.bind(i))
		get_node("BossReward/BottomRow/Choice%d"%(i+1)).pressed.connect(run.boss_reward_option.bind(i))
	refresh()

func _toggle_dev_item_menu():
	var menu: Control = $Pause/DevPanel/ItemMenu
	menu.visible = not menu.visible
	if run and run.audio:
		run.audio.play("ui_hover")
	refresh()

func _pick_dev_item(kind: String):
	$Pause/DevPanel/ItemMenu.visible = false
	run.dev_offer_item(kind)

func refresh():
	var paging: bool = run.paging()
	$PageHint.visible = paging and not run.paused
	$Play/BottomRow.visible = not paging
	$Play/Speaker.hide()
	$Title.visible=run.state=="title"
	$Relic.visible=run.state.begins_with("weapon_") or run.state in ["wraps_offer", "prosthetic_offer"]
	$Death.visible=run.state=="dead"
	$DevEnd.visible=run.state=="dev_end"
	$Treasure.visible=run.state=="treasure"
	$Merchant.visible=run.state in ["visitor","merchant","merchant_shop","merchant_talk","merchant_farewell"]
	$BossReward.visible=run.state in ["boss_reward","boss_stat_might","boss_stat_guile"]
	var showing_title_card: bool = run.state == "run" and run.layer_card_timer > 0.0
	$TitleCard.visible=showing_title_card
	$Play.visible=not showing_title_card and run.state in ["run","turn","talk","talk_reply","defeat_farewell"]
	$DregsBar.visible=not showing_title_card and run.state not in ["title","dead","dev_end"]
	if $DregsBar.visible and run.dregs != _last_dregs:
		_last_dregs = run.dregs
		_dregs_count.text = str(run.dregs)
	$DregsPopup.visible=run.dregs_popup_t>0.0 and $DregsBar.visible
	if $DregsPopup.visible:
		$DregsPopup.text=run.dregs_popup
		$DregsPopup.modulate.a=clampf(run.dregs_popup_t/0.45, 0.0, 1.0)
	if $Play.visible:
		var talking: bool = run.state in ["talk", "talk_reply"]
		var fight_enemy = run.tiles[run.fight].obj if (run.fight >= 0 and run.tiles.has(run.fight)) else null
		_play_talk.visible = run.state == "talk" or (run.state == "run" and fight_enemy != null and fight_enemy.can_talk and not fight_enemy.talked)
		var talk_txt: String = WORDS.back if run.state == "talk" else WORDS.talk
		if _play_talk.text != talk_txt:
			_play_talk.text = talk_txt
		_play_boss_bar.visible = fight_enemy != null and fight_enemy.is_boss and not talking and run.state != "defeat_farewell"
		if _play_boss_bar.visible:
			var bname: String = fight_enemy.display_boss_name()
			if _play_boss_name.text != bname:
				_play_boss_name.text = bname
			_play_boss_fill.anchor_right = clampf(float(fight_enemy.hp) / float(maxi(1, fight_enemy.max_hp)), 0.0, 1.0)
		_play_dialogue.visible = talking or run.state == "defeat_farewell"
		if _play_dialogue.visible:
			if paging: _play_talk.hide()
			if run.tiles.has(run.talk_enemy):
				var actor = run.tiles[run.talk_enemy].obj
				var who: String = actor.dialogue_book.speaker if run.speaker_override == null else run.speaker_override
				$Play/Speaker.text = who
				$Play/Speaker.visible = not who.is_empty()
			if _last_dialogue_text != run.dialogue:
				_last_dialogue_text = run.dialogue
				_play_dialogue.text = run.dialogue
			var dchars: int = int(run.dialogue_age * 30.0)
			if dchars != _last_dialogue_chars:
				_last_dialogue_chars = dchars
				_play_dialogue.visible_characters = dchars
		_play_branch_prompt.visible = run.pending == 9 and run.choices().size() > 1
		if _play_branch_prompt.visible:
			var dir: int = run.travelers.guide_direction(run.jt)
			_play_branch_prompt.text = run.PATHS.fork if dir == 9 else run.PATHS.guided.format({"direction":[run.PATHS.left,run.PATHS.ahead,run.PATHS.right][dir+1]})
			_play_branch_prompt.modulate = Color.WHITE if dir == 9 else Color("ffcf67")

		var steps: int = run.steps_taken()
		if steps != _last_steps:
			_last_steps = steps
			_play_distance.text = "1 step" if steps == 1 else "%d steps" % steps
		var next_notice: String = run.notice if run.notice_t > 0 else ""
		if next_notice != _last_notice:
			_last_notice = next_notice
			_play_notice.text = next_notice
		for i in 3:
			var slot: Button = _play_slots[i]
			slot.disabled = run.state in ["talk_reply", "defeat_farewell"]
			var caption: Label = _play_captions[i]
			caption.anchor_top = 0.62
			caption.anchor_bottom = 0.92
			caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			var frame := _play_frames[i]
			var effect: String = "" if talking or run.slots[i].is_empty() else run.imbuements[run.slot_hands[i]]
			var tint: Color = IMBUE_COLORS.get(effect, Color.WHITE)
			if frame.self_modulate != tint:
				frame.self_modulate = tint
			if talking:
				var tcap: String = [WORDS.plead, WORDS.reason, WORDS.threaten][i]
				var icon_id: String = ["Plead", "Reason", "Threaten"][i]
				if _last_slot_captions[i] != tcap:
					_last_slot_captions[i] = tcap
					caption.text = tcap
				_play_icons[i].visible = true
				if _play_icons[i].action != icon_id:
					_play_icons[i].action = icon_id
				_play_cooldowns[i].visible = false
				slot.modulate = Color.WHITE
				continue
			_play_icons[i].visible = true
			var action: String = str(run.slots[i])
			var cap_txt: String = ("Parry" if (action == "Sword Parry" or action == "Shield Parry") else "Slash" if action == "Sword" else action) + (" · R" if run.slot_hands[i] == 0 else " · L") if not action.is_empty() else "Empty"
			if action in TWO_HANDED_ACTIONS:
				cap_txt = action + (" · 2H" if run.arm else " · R")
			if _last_slot_captions[i] != cap_txt:
				_last_slot_captions[i] = cap_txt
				caption.text = cap_txt
			var icon_action := action
			if run.equipped[0] == "greatsword":
				if action == "Swing": icon_action = "Greatsword Swing"
				elif action == "Brace": icon_action = "Greatsword Brace"
			if _play_icons[i].action != icon_action:
				_play_icons[i].action = icon_action
			var cover: ColorRect = _play_cooldowns[i]
			var remaining: float = run.cooldown_fraction(i)
			cover.visible = remaining > 0
			if cover.visible:
				cover.anchor_top = lerpf(0.96, 0.04, clampf(remaining, 0.0, 1.0))
			var is_held: bool = bool(run.shield_held and run.shield_slot == i)
			if is_held:
				slot.modulate = Color(0.82, 0.94, 1.05)
				var hold_cap: String = "Holding" + (" · R" if run.slot_hands[i] == 0 else " · L")
				if _last_slot_captions[i] != hold_cap:
					_last_slot_captions[i] = hold_cap
					caption.text = hold_cap
			else:
				slot.modulate = Color(.4, .4, .4) if not run.arm and run.slot_hands[i] == 1 else Color.WHITE
	elif $Relic.visible:
		refresh_pickup()
	elif $Merchant.visible:
		refresh_merchant()
		run.Book.place_stats($Merchant/Dialogue, $Merchant/Stats)
		if run.speaker_override != null: $Merchant/Name.text = run.speaker_override
		if paging:
			$Merchant/BottomRow.hide()
			$Merchant/Leave.hide()
	elif $BossReward.visible:
		refresh_boss_reward()
	elif $Death.visible:
		$Death/Summary.text=END.summary.format({"steps":run.steps_taken(),"kills":run.kills})
		$Death/Best.text=END.best.format({"best":run.best})
	elif $DevEnd.visible:
		$DevEnd/Summary.text=END.summary.format({"steps":run.steps_taken(),"kills":run.kills})
		$DevEnd/Best.text=END.best.format({"best":run.best})
	if $TitleCard.visible:
		refresh_title_card()
	var wp := _weapon_preview() as CanvasItem
	if wp:
		wp.visible = $Relic.visible
	$PauseButton.visible=not showing_title_card and run.state not in ["title","dead","dev_end","pit_jump"] and not run.paused
	$Pause.visible=run.paused
	if $Pause.visible:
		$Pause/DevPanel.visible = run.dev_hotkeys_enabled
		var picking_item: bool = $Pause/DevPanel/ItemMenu.is_visible_in_tree()
		$Pause/Heading.visible = not picking_item
		$Pause/Stats.visible = not picking_item
		var psx_label: String = "PSX Filter: TRUE PSX" if run.visual_mode == run.VisualMode.TRUE_PSX else ("PSX Filter: PSX" if run.visual_mode == run.VisualMode.PSX else "PSX Filter: OFF")
		var bilinear_label: String = "Bilinear: ON" if run.bilinear_filtering else "Bilinear: OFF"
		var pause_labels: Array[String] = ["Resume", psx_label, bilinear_label, "Restart"]
		var pause_buttons: Array[Button] = [$Pause/Resume, $Pause/PsxToggle, $Pause/BilinearToggle, $Pause/Restart]
		for i in pause_buttons.size():
			pause_buttons[i].visible = not picking_item
			if _pause_cursor:
				pause_buttons[i].text = ("> " + pause_labels[i] + " <") if i == _pause_index else pause_labels[i]
				pause_buttons[i].modulate = Color.WHITE if i == _pause_index else Color(0.65, 0.65, 0.65)
			else:
				pause_buttons[i].text = pause_labels[i]
				pause_buttons[i].modulate = Color.WHITE
		$Pause/Stats.text=run.stats_summary()
		var god_btn: Button = $Pause/DevPanel/Row3/GodMode
		god_btn.text = "God: ON" if run.god_mode else "God: OFF"
		god_btn.modulate = Color(1.0, 0.88, 0.52) if run.god_mode else Color.WHITE
		$Pause/DevPanel/Row3/ItemToggle.text = "Close Items" if picking_item else "Add Item +"
	else:
		_pause_cursor = false
		_pause_index = 0
		$Pause/DevPanel/ItemMenu.visible = false
	if run.paused or run.state != "run" or run.fight < 0:
		_swipe_active = false
		_swipe_triggered = false
		_swipe_index = -1
	var need_overlay_draw: bool = run.success > 0.0 or run.fight >= 0 or (_play_branch_prompt.visible and run.travelers.guided)
	if need_overlay_draw or _had_overlay_draw:
		_had_overlay_draw = need_overlay_draw
		queue_redraw()

func _draw():
	if not run or not $Play.visible or run.state in ["talk", "talk_reply", "defeat_farewell"]: return
	draw_set_transform(Vector2.ZERO,0,size/Vector2(540,1170))
	if _play_branch_prompt.visible and run.travelers.guided:
		var dir: int = run.travelers.guide_direction(run.jt)
		if dir != 9:
			var pos := Vector2(270+dir*172,430+sin(run.time*7)*12)
			for radius in [30,20,12]: draw_circle(pos,radius,Color(1,0.65,0.12,0.18))
			draw_texture_rect(preload("res://art/icons/CoMiGoFantasyIcons/PNG_White/Sparkles.png"),Rect2(pos-Vector2(15,15),Vector2(30,30)),false,Color("fff3a4"))
	if run.success>0: draw_arc(Vector2(270,491),6+(0.3-run.success)*648,0,TAU,72,Color.WHITE,2)
	if run.fight<0: return
	var enemy=run.tiles[run.fight].obj
	var cam_vp_size: Vector2 = Vector2(run.cam.get_viewport().get_visible_rect().size)
	var center: Vector2 = run.cam.unproject_position(enemy.glow.global_position) * Vector2(540, 1170) / cam_vp_size
	if enemy.mode=="wind":
		var is_fu: bool = bool(enemy.fast_unblockable)
		var ring_color: Color = Color(1.0, 0.16, 0.12) if is_fu else Color.WHITE
		var outer_color: Color = Color(1.0, 0.16, 0.12) if is_fu else (Color.RED if enemy.heavy else Color.WHITE)
		draw_arc(center,42,0,TAU,80,ring_color,3 if is_fu else 2)
		draw_arc(center,42+114*enemy.timer/enemy.dur,0,TAU,100,outer_color,5 if is_fu else 4)
		if is_fu:
			draw_string(get_theme_default_font(),Vector2(center.x-100.0,center.y-56),"!",HORIZONTAL_ALIGNMENT_CENTER,200.0,26,Color(1.0, 0.22, 0.16))
	elif enemy.mode=="stun":
		draw_string(get_theme_default_font(),Vector2(center.x-100.0,center.y-137),"STUNNED",HORIZONTAL_ALIGNMENT_CENTER,200.0,17)

func _gui_input(event):
	if not run or run.paused: return
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event is InputEventMouseButton and event.button_index != MOUSE_BUTTON_LEFT: return
		if event.pressed:
			if event.position.y < $Play/BottomRow.position.y:
				if run.state == "run" and run.fight >= 0:
					_swipe_active = true
					_swipe_triggered = false
					_swipe_start = event.position
					_swipe_index = event.index if event is InputEventScreenTouch else -1
				else:
					run.choose(clampi(int(event.position.x/size.x*3.),0,2)-1)
		else:
			if _swipe_active and (not (event is InputEventScreenTouch) or event.index == _swipe_index):
				_swipe_active = false
				_swipe_triggered = false
				_swipe_index = -1
	elif event is InputEventScreenDrag or (event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0):
		if _swipe_active and not _swipe_triggered and run.state == "run" and run.fight >= 0:
			if event is InputEventScreenDrag and event.index != _swipe_index: return
			var delta: Vector2 = event.position - _swipe_start
			var threshold: float = maxf(28.0, minf(size.x, size.y) * SWIPE_MIN_RATIO)
			if delta.length() >= threshold:
				if absf(delta.x) > absf(delta.y):
					_swipe_triggered = true
					run.try_duck(-1 if delta.x < 0.0 else 1)
					refresh()
				elif delta.y > 0.0:
					_swipe_triggered = true
					run.try_duck(0)
					refresh()

func _is_two_choice_menu() -> bool:
	if run.state == "visitor": return run.travelers.choices.size() == 2
	if run.state == "weapon_offer":
		return run.offered_imbue().is_empty()
	if run.state in ["treasure", "wraps_offer", "prosthetic_offer", "weapon_imbue", "weapon_hand", "merchant", "merchant_talk", "boss_stat_guile"]:
		return true
	return run.state == "weapon_actions" and slot_picker.pending < 0 and run.weapon_actions().size() == 2

func _is_decision_menu() -> bool:
	return run.state in ["visitor", "talk", "treasure", "wraps_offer", "prosthetic_offer", "weapon_offer", "weapon_imbue", "weapon_hand", "weapon_actions", "merchant", "merchant_shop", "merchant_talk", "boss_reward", "boss_stat_might", "boss_stat_guile"]

func _press_slot(index: int):
	var idx: int = index
	if run.state == "weapon_actions" and slot_picker.pending < 0 and run.weapon_actions().size() == 1:
		idx = 0
	elif _is_two_choice_menu() and idx == 2:
		idx = 1
	match run.state:
		"run", "talk":
			run.act(idx)
		"treasure":
			if idx == 0:
				run.decide_treasure(true)
			elif idx == 1:
				run.decide_treasure(false)
		"wraps_offer", "prosthetic_offer", "weapon_offer", "weapon_imbue", "weapon_hand", "weapon_actions":
			pickup_button(idx)
			return
		"visitor", "merchant", "merchant_shop", "merchant_talk":
			run.merchant_option(idx)
		"boss_reward", "boss_stat_might", "boss_stat_guile":
			run.boss_reward_option(idx)
		_:
			return
	refresh()

func _press_direction(dir: int):
	if run.state == "run":
		run.choose(dir)
		return
	if _is_decision_menu():
		if _is_two_choice_menu():
			if dir == -1:
				_press_slot(0)
			elif dir == 1:
				_press_slot(1)
		else:
			_press_slot(dir + 1)

func _press_space():
	match run.state:
		"visitor":
			if run.travelers.choices.size() == 1: _press_slot(0)
		"title", "dead", "dev_end":
			run.request_run()
			return
		"run", "talk":
			run.begin_talk()
		"treasure":
			run.decide_treasure(false)
		"wraps_offer", "prosthetic_offer", "weapon_offer":
			pickup_button(2 if run.state == "weapon_offer" and not run.offered_imbue().is_empty() else 1)
			return
		"weapon_hand", "weapon_imbue":
			run.replace_slot(-1)
		"weapon_actions":
			if slot_picker.can_commit(): slot_picker.commit()
			else: slot_picker.cancel()
		"merchant", "merchant_shop", "merchant_talk":
			run.merchant_back_or_leave()
		"boss_stat_might", "boss_stat_guile":
			run.boss_reward_back()
		_:
			return
	refresh()

func _move_pause(delta: int):
	if $Pause/DevPanel/ItemMenu.is_visible_in_tree(): return
	_pause_index = posmod(_pause_index + delta, 4)
	_pause_cursor = true
	if run.audio:
		run.audio.play("ui_hover")
	refresh()

func _activate_pause():
	if $Pause/DevPanel/ItemMenu.is_visible_in_tree(): return
	match _pause_index:
		0:
			run.toggle_pause()
		1:
			run.toggle_psx_mode()
			refresh()
		2:
			run.toggle_bilinear_filtering()
			refresh()
		3:
			run.restart_from_pause()

func _handle_key_input(event: InputEventKey):
	if event.echo: return
	if not event.pressed:
		match event.keycode:
			KEY_1, KEY_Z, KEY_J:
				run.release_slot(0)
			KEY_2, KEY_X, KEY_K:
				run.release_slot(1)
			KEY_3, KEY_C, KEY_L:
				run.release_slot(2)
		return
	if event.keycode == KEY_ESCAPE:
		if run.state == "weapon_actions" and not run.paused:
			slot_picker.cancel()
			get_viewport().set_input_as_handled()
			return
		var opening_pause: bool = not run.paused
		run.toggle_pause()
		if opening_pause and run.paused:
			_pause_index = 0
			_pause_cursor = true
			refresh()
		get_viewport().set_input_as_handled()
		return
	if run.paused:
		match event.keycode:
			KEY_UP, KEY_W:
				_move_pause(-1)
				get_viewport().set_input_as_handled()
			KEY_DOWN, KEY_S:
				_move_pause(1)
				get_viewport().set_input_as_handled()
			KEY_ENTER, KEY_SPACE:
				_activate_pause()
				get_viewport().set_input_as_handled()
		return
	match event.keycode:
		KEY_ENTER:
			if run.state in ["title", "dead", "dev_end"]:
				run.request_run()
				get_viewport().set_input_as_handled()
			elif run.state == "weapon_actions":
				slot_picker.commit()
				refresh()
				get_viewport().set_input_as_handled()
		KEY_SPACE:
			_press_space()
			get_viewport().set_input_as_handled()
		KEY_1, KEY_Z, KEY_J:
			_press_slot(0)
			get_viewport().set_input_as_handled()
		KEY_2, KEY_X, KEY_K:
			_press_slot(1)
			get_viewport().set_input_as_handled()
		KEY_3, KEY_C, KEY_L:
			_press_slot(2)
			get_viewport().set_input_as_handled()
		KEY_LEFT, KEY_A:
			if run.state == "run" and run.fight >= 0:
				run.try_duck(-1)
				refresh()
			else:
				_press_direction(-1)
			get_viewport().set_input_as_handled()
		KEY_UP, KEY_W:
			_press_direction(0)
			get_viewport().set_input_as_handled()
		KEY_DOWN, KEY_S:
			if run.state == "run" and run.fight >= 0:
				run.try_duck(0)
				refresh()
			else:
				_press_direction(0)
			get_viewport().set_input_as_handled()
		KEY_RIGHT, KEY_D:
			if run.state == "run" and run.fight >= 0:
				run.try_duck(1)
				refresh()
			else:
				_press_direction(1)
			get_viewport().set_input_as_handled()
		KEY_F1:
			if run.dev_hotkeys_enabled:
				run.dev_warp_layer(0)
				get_viewport().set_input_as_handled()
		KEY_F2:
			if run.dev_hotkeys_enabled:
				run.dev_warp_layer(1)
				get_viewport().set_input_as_handled()
		KEY_F3:
			if run.dev_hotkeys_enabled:
				run.dev_warp_layer(2)
				get_viewport().set_input_as_handled()
		KEY_F4:
			if run.dev_hotkeys_enabled:
				run.dev_warp_mushroom()
				get_viewport().set_input_as_handled()
		KEY_F5:
			if run.dev_hotkeys_enabled:
				run.dev_warp_boss()
				get_viewport().set_input_as_handled()
		KEY_F6:
			if run.dev_hotkeys_enabled:
				run.dev_warp_merchant()
				get_viewport().set_input_as_handled()
		KEY_F7:
			if run.dev_hotkeys_enabled:
				run.dev_open_boss_reward()
				get_viewport().set_input_as_handled()
		KEY_F8:
			if run.dev_hotkeys_enabled:
				run.dev_boost()
				get_viewport().set_input_as_handled()
		KEY_F9:
			if run.dev_hotkeys_enabled:
				run.dev_offer_item("sword")
				get_viewport().set_input_as_handled()
		KEY_F10:
			if run.dev_hotkeys_enabled:
				run.dev_offer_item("shield")
				get_viewport().set_input_as_handled()
		KEY_F11:
			if run.dev_hotkeys_enabled:
				run.dev_offer_item("tome")
				get_viewport().set_input_as_handled()
		KEY_F12:
			if run.dev_hotkeys_enabled:
				run.dev_offer_item("cross")
				get_viewport().set_input_as_handled()
		KEY_G:
			if run.dev_hotkeys_enabled:
				run.dev_toggle_god_mode()
				get_viewport().set_input_as_handled()

func _handle_joy_button(event: InputEventJoypadButton):
	if not event.pressed:
		match event.button_index:
			JOY_BUTTON_X, JOY_BUTTON_LEFT_SHOULDER:
				run.release_slot(0)
			JOY_BUTTON_A:
				run.release_slot(1)
			JOY_BUTTON_B, JOY_BUTTON_RIGHT_SHOULDER:
				run.release_slot(2)
		return
	if event.button_index == JOY_BUTTON_START:
		if run.state in ["title", "dead", "dev_end"]:
			run.request_run()
		else:
			var opening_pause: bool = not run.paused
			run.toggle_pause()
			if opening_pause and run.paused:
				_pause_index = 0
				_pause_cursor = true
				refresh()
		get_viewport().set_input_as_handled()
		return
	if run.paused:
		match event.button_index:
			JOY_BUTTON_B:
				run.toggle_pause()
				get_viewport().set_input_as_handled()
			JOY_BUTTON_A:
				_activate_pause()
				get_viewport().set_input_as_handled()
			JOY_BUTTON_DPAD_UP:
				_move_pause(-1)
				get_viewport().set_input_as_handled()
			JOY_BUTTON_DPAD_DOWN:
				_move_pause(1)
				get_viewport().set_input_as_handled()
		return
	if run.state in ["title", "dead", "dev_end"]:
		if event.button_index == JOY_BUTTON_A:
			run.request_run()
			get_viewport().set_input_as_handled()
		return
	match event.button_index:
		JOY_BUTTON_X, JOY_BUTTON_LEFT_SHOULDER:
			_press_slot(0)
			get_viewport().set_input_as_handled()
		JOY_BUTTON_A:
			_press_slot(0 if _is_two_choice_menu() else 1)
			get_viewport().set_input_as_handled()
		JOY_BUTTON_B, JOY_BUTTON_RIGHT_SHOULDER:
			_press_slot(2)
			get_viewport().set_input_as_handled()
		JOY_BUTTON_Y, JOY_BUTTON_BACK:
			_press_space()
			get_viewport().set_input_as_handled()
		JOY_BUTTON_DPAD_LEFT:
			if run.state == "run" and run.fight >= 0:
				run.try_duck(-1)
				refresh()
			else:
				_press_direction(-1)
			get_viewport().set_input_as_handled()
		JOY_BUTTON_DPAD_UP:
			_press_direction(0)
			get_viewport().set_input_as_handled()
		JOY_BUTTON_DPAD_DOWN:
			if run.state == "run" and run.fight >= 0:
				run.try_duck(0)
				refresh()
			else:
				_press_direction(0)
			get_viewport().set_input_as_handled()
		JOY_BUTTON_DPAD_RIGHT:
			if run.state == "run" and run.fight >= 0:
				run.try_duck(1)
				refresh()
			else:
				_press_direction(1)
			get_viewport().set_input_as_handled()

func _handle_joy_motion(event: InputEventJoypadMotion):
	match event.axis:
		JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y:
			var ax: float = Input.get_joy_axis(event.device, JOY_AXIS_LEFT_X)
			var ay: float = Input.get_joy_axis(event.device, JOY_AXIS_LEFT_Y)
			if _stick_latch != Vector2i.ZERO:
				if absf(ax) <= STICK_RELEASE and absf(ay) <= STICK_RELEASE:
					_stick_latch = Vector2i.ZERO
				return
			if maxf(absf(ax), absf(ay)) < STICK_DEADZONE:
				return
			var dir: Vector2i = Vector2i(-1 if ax < 0.0 else 1, 0) if absf(ax) >= absf(ay) else Vector2i(0, -1 if ay < 0.0 else 1)
			_stick_latch = dir
			if run.paused:
				if dir.y != 0:
					_move_pause(dir.y)
					get_viewport().set_input_as_handled()
			elif run.state not in ["title", "dead", "dev_end"]:
				if run.state == "run" and run.fight >= 0:
					if dir.x != 0:
						run.try_duck(dir.x)
						refresh()
					elif dir.y > 0:
						run.try_duck(0)
						refresh()
					else:
						_press_direction(0)
				else:
					_press_direction(dir.x if dir.x != 0 else 0)
				get_viewport().set_input_as_handled()
		JOY_AXIS_TRIGGER_LEFT:
			if event.axis_value <= TRIGGER_RELEASE:
				if _lt_pressed:
					_lt_pressed = false
					run.release_slot(0)
			elif not _lt_pressed and event.axis_value >= TRIGGER_PRESS:
				_lt_pressed = true
				if not run.paused and run.state not in ["title", "dead", "dev_end"]:
					_press_slot(0)
					get_viewport().set_input_as_handled()
		JOY_AXIS_TRIGGER_RIGHT:
			if event.axis_value <= TRIGGER_RELEASE:
				if _rt_pressed:
					_rt_pressed = false
					run.release_slot(2)
			elif not _rt_pressed and event.axis_value >= TRIGGER_PRESS:
				_rt_pressed = true
				if not run.paused and run.state not in ["title", "dead", "dev_end"]:
					_press_slot(2)
					get_viewport().set_input_as_handled()

func _input(event):
	if not run: return
	if run.paging() and not run.paused:
		var tap: bool = event is InputEventScreenTouch and event.pressed
		var click: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
		if tap or click or event.is_action_pressed("ui_accept"):
			get_viewport().set_input_as_handled()
			if event.device != InputEvent.DEVICE_ID_EMULATION:
				run.next_page()
			return
		if not event.is_action_pressed("ui_cancel"): return
	if event is InputEventKey:
		_handle_key_input(event)
	elif event is InputEventJoypadButton:
		_handle_joy_button(event)
	elif event is InputEventJoypadMotion:
		_handle_joy_motion(event)

func pickup_button(index: int):
	match run.state:
		"wraps_offer":
			if index > 1: return
			run.pickup_choice(index)
		"prosthetic_offer":
			if index > 1: return
			run.pickup_choice(index)
		"weapon_offer":
			run.pickup_choice(index)
		"weapon_hand", "weapon_imbue":
			if index < 2:
				run.pickup_choice(1 if index==0 else 0)
		"weapon_actions":
			if slot_picker.pending >= 0: slot_picker.place(index)
			else: slot_picker.choose(index)
	refresh()

func start_slot_picker(hand: int, clear_both: bool):
	slot_picker.begin(run.weapon_actions(), hand, run.slots, run.slot_hands, clear_both)

func refresh_pickup():
	var assigning: bool = run.state == "weapon_actions"
	slot_picker.visible = assigning
	$Relic/BottomRow.visible = not assigning
	$Relic/Description.visible = not assigning
	$Relic/Heading.visible = not assigning
	var preview := _weapon_preview() as Control
	if preview:
		preview.offset_top = -76.0 if assigning else 0.0
		preview.offset_bottom = preview.offset_top
		preview.show_weapon(run.offered_weapon, run.offered_model)
	if assigning:
		$Relic/Offer.text = run.offer
		$Relic/Leave.hide()
		return
	var is_wraps: bool = run.state == "wraps_offer"
	var is_prosthetic: bool = run.state == "prosthetic_offer"
	$Relic/Heading.text=LOOT.wraps if is_wraps else (LOOT.prosthetic if is_prosthetic else LOOT.weapon)
	$Relic/Offer.text=run.offer
	$Relic/Description.text=(LOOT.restores.format({"amount":run.offered_heal_amount})) if is_wraps else (LOOT.arm_description if is_prosthetic else run.weapon_summary(run.offered_weapon))
	$Relic/Leave.visible=false
	var labels: Array = []
	var disabled := [false,false,false]
	match run.state:
		"wraps_offer":
			$Relic/Instruction.text=LOOT.bind_prompt
			var can_heal: bool = run.hp < run.maximum
			labels=[(LOOT.bind_label.format({"amount":run.offered_heal_amount})) if can_heal else LOOT.full,LOOT.scrap,""]
			disabled[0]=not can_heal
		"prosthetic_offer":
			$Relic/Instruction.text=LOOT.arm_prompt
			labels=[LOOT.take,LOOT.scrap,""]
		"weapon_offer":
			$Relic/Instruction.text=LOOT.take_prompt
			var effect: String = run.offered_imbue()
			var decline := LOOT.scrap if run.offer_from_chest else LOOT.back
			if not run.travelers.gift.is_empty():
				decline = LOOT.leave
				$Relic/Heading.text = LOOT.offer_heading
			if run.travelers.gift == "curse":
				$Relic/Instruction.text = LOOT.curse
			elif run.travelers.gift == "trade":
				$Relic/Instruction.text = LOOT.trade.format({"weapon":run.held_weapon_name(run.travelers.trade_hand)})
			if effect.is_empty():
				labels = [LOOT.take, decline, ""]
			else:
				labels = [LOOT.take, LOOT.imbue.format({"effect":effect}), decline]
				disabled[1] = not (run.can_imbue(0) or run.can_imbue(1))
				$Relic/Instruction.text = LOOT.ineligible if disabled[1] else LOOT.consumed
			if run.offered_weapon in run.TWO_HANDED and run.travelers.hand_locked(0):
				disabled[0] = true
				$Relic/Instruction.text = LOOT.locked
		"weapon_imbue":
			var effect: String = run.offered_imbue()
			$Relic/Heading.text = LOOT.sacrifice.format({"weapon":run.offer.to_upper()})
			$Relic/Offer.text = effect
			$Relic/Description.text = {
				"Flaming": LOOT.flaming,
				"Heavy": LOOT.heavy,
				"Holy": LOOT.holy,
			}[effect]
			$Relic/Instruction.text = LOOT.imbue_prompt
			for hand in [1, 0]:
				var side := LOOT.left if hand == 1 else LOOT.right
				var kind: String = run.equipped[hand]
				var title: String = run.held_weapon_name(hand)
				if hand == 1 and not run.arm:
					title = LOOT.no_arm
				elif kind in run.TWO_HANDED:
					side = LOOT.both if run.arm else LOOT.right
				if not run.imbuements[hand].is_empty():
					side += " / " + run.imbuements[hand]
				elif run.can_imbue(hand) and kind == run.offered_weapon:
					$Relic/Instruction.text = {"tome": LOOT.tome_bonus, "cross": LOOT.cross_bonus, "branch": LOOT.branch_bonus}[kind]
				labels.append(side + "\n" + title)
				disabled[1 - hand] = not run.can_imbue(hand)
			labels.append("")
			$Relic/Leave.visible = true
			$Relic/Leave.disabled = false
			$Relic/Leave.text = WORDS.back
		"weapon_hand":
			$Relic/Instruction.text=LOOT.which_hand
			for hand in [1, 0]:
				var name_tag: String = run.held_weapon_name(hand)
				if run.equipped[0] in run.TWO_HANDED: name_tag = run.weapon_name(run.equipped[0])
				if hand == 1 and not run.arm: name_tag = LOOT.no_arm
				labels.append((LOOT.left if hand == 1 else LOOT.right) + "\n" + name_tag)
			labels.append("")
			$Relic/Leave.visible=true
			$Relic/Leave.disabled=false
			$Relic/Leave.text=WORDS.back
			disabled[0]=not run.arm or run.travelers.hand_locked(1)
			disabled[1]=run.travelers.hand_locked(0)
	for i in 3:
		var button=get_node("Relic/BottomRow/Slot%d"%(i+1))
		button.visible=not labels[i].is_empty()
		button.disabled=disabled[i]
		button.text=labels[i]

func _set_merchant_card_labels(button: Button, show_cards: bool):
	button.get_node("Title").visible = show_cards
	button.get_node("Sub").visible = show_cards
	button.get_node("Cost").visible = show_cards

func refresh_merchant():
	if run.state == "visitor":
		var npc = run.travelers
		$Merchant/Name.text = npc.speaker
		$Merchant/Dialogue.text = npc.line
		$Merchant/Dialogue.visible_characters = int(npc.age*30.0)
		$Merchant/Leave.hide()
		$Merchant/Stats.show()
		$Merchant/Stats.text = run.stats_summary()
		$Merchant/BottomRow.show()
		for i in 3:
			var button: Button = get_node("Merchant/BottomRow/Item%d" % (i+1))
			_set_merchant_card_labels(button,false)
			button.visible = i < npc.labels.size()
			button.disabled = false
			button.modulate = Color.WHITE
			if button.visible: button.text = npc.labels[i]
		return
	if run.active_merchant == null:
		return
	$Merchant/Name.text = run.active_merchant.merchant_name
	$Merchant/Dialogue.text = run.merchant_line
	$Merchant/Dialogue.visible_characters = int(run.merchant_line_age * 30.0)
	$Merchant/Leave.visible = run.state != "merchant_farewell"
	$Merchant/BottomRow.visible = run.state != "merchant_farewell"
	$Merchant/Stats.visible = run.state != "merchant_farewell"
	$Merchant/Stats.text = run.stats_summary()
	if run.state == "merchant_farewell":
		return
	if run.state in ["merchant", "merchant_talk"]:
		$Merchant/Leave.text = WORDS.leave if run.state == "merchant" else WORDS.back
		var labels := [WORDS.purchase, WORDS.talk, ""] if run.state == "merchant" else [WORDS.ask, WORDS.threaten, ""]
		for i in 3:
			var button: Button = get_node("Merchant/BottomRow/Item%d" % (i + 1))
			_set_merchant_card_labels(button, false)
			button.visible = not labels[i].is_empty()
			button.disabled = false
			button.modulate = Color.WHITE
			button.text = labels[i]
		return
	$Merchant/Leave.text = WORDS.back
	for i in 3:
		var button: Button = get_node("Merchant/BottomRow/Item%d" % (i + 1))
		if i >= run.active_merchant.stock.size():
			button.visible = false
			continue
		button.visible = true
		button.text = ""
		_set_merchant_card_labels(button, true)
		var item: Dictionary = run.active_merchant.stock[i]
		var is_sold: bool = item.get("sold", false)
		var blocked_intact: bool = item["kind"] == "supply" and item["supply_id"] == "prosthetic" and run.arm
		var blocked_full_hp: bool = item["kind"] == "supply" and item["supply_id"] == "heal" and run.hp >= run.maximum
		var can_afford: bool = run.dregs >= int(item["cost"])
		button.disabled = is_sold
		var title_lbl: Label = button.get_node("Title")
		var sub_lbl: Label = button.get_node("Sub")
		var cost_lbl: Label = button.get_node("Cost")
		title_lbl.text = item["name"]
		if is_sold:
			sub_lbl.text = WORDS.sold
			cost_lbl.text = ""
			button.modulate = Color(0.45, 0.45, 0.45)
		else:
			sub_lbl.text = item["subtitle"]
			cost_lbl.text = WORDS.cost.format({"price":int(item["cost"])})
			button.modulate = Color.WHITE if (can_afford and not blocked_intact and not blocked_full_hp) else Color(0.6, 0.6, 0.6)

func refresh_boss_reward():
	var boss_title: String = run.last_boss_name if not str(run.last_boss_name).is_empty() else GIFTS.boss
	$BossReward/Title.text = boss_title
	$BossReward/Stats.text = run.stats_summary()
	var items: Array = []
	match run.state:
		"boss_reward":
			$BossReward/Instruction.text = GIFTS.respite
			$BossReward/Back.visible = false
			var full_hp: bool = run.hp >= run.maximum
			items = [
				{"title": GIFTS.body, "sub": GIFTS.physical, "disabled": false},
				{"title": GIFTS.fortune, "sub": GIFTS.mental, "disabled": false},
				{"title": GIFTS.rest, "sub": GIFTS.full_hp if not full_hp else GIFTS.full, "disabled": full_hp},
			]
		"boss_stat_might":
			$BossReward/Instruction.text = GIFTS.body_prompt
			$BossReward/Back.visible = true
			items = [
				{"title": GIFTS.attack, "sub": GIFTS.strikes, "disabled": false},
				{"title": GIFTS.health, "sub": GIFTS.heal, "disabled": false},
				{"title": GIFTS.speed, "sub": GIFTS.step, "disabled": false},
			]
		"boss_stat_guile":
			$BossReward/Instruction.text = GIFTS.fortune_prompt
			$BossReward/Back.visible = true
			items = [
				{"title": GIFTS.charm, "sub": GIFTS.talk, "disabled": false},
				{"title": GIFTS.luck, "sub": GIFTS.crit, "disabled": false},
			]
	for i in 3:
		var btn: Button = get_node("BossReward/BottomRow/Choice%d" % (i + 1))
		if i >= items.size():
			btn.visible = false
			continue
		var entry: Dictionary = items[i]
		btn.visible = true
		btn.disabled = bool(entry["disabled"])
		btn.get_node("Title").text = str(entry["title"])
		btn.get_node("Sub").text = str(entry["sub"])
		btn.modulate = Color(0.55, 0.55, 0.55) if btn.disabled else Color.WHITE

func refresh_title_card():
	var idx: int = clampi(int(run.layer_card_layer), 0, run.layer_titles.size() - 1)
	var heading: Label = $TitleCard/Heading
	heading.text = run.layer_titles[idx]
	var layer_font: Font = _layer_title_font(idx)
	if layer_font != null:
		heading.add_theme_font_override("font", layer_font)
	else:
		heading.remove_theme_font_override("font")
	var dur: float = maxf(0.1, float(run.layer_card_duration))
	var elapsed: float = dur - float(run.layer_card_timer)
	var fade_in: float = smoothstep(0.0, 0.14, elapsed)
	var fade_out: float = smoothstep(dur, dur - 0.55, elapsed)
	$TitleCard.modulate.a = clampf(minf(fade_in, fade_out), 0.0, 1.0)
