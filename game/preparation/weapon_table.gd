extends Node3D

const PROMPTS = preload("res://game/dialogue/narrative/weapon_table.tres")

signal departed(loadout: Dictionary)

enum Step { TABLE, HAND, ACTIONS, MOVE, ADD, DEPART }
const ICONS = preload("res://game/ui/action_icon.gd").ICONS
const NAMES := {
	"sword":"Broken Sword", "shield":"Bucket Lid", "branch":"Heavy Branch",
	"tome":"Dusty Tome", "crossbow":"Crossbow", "cross":"Stick Cross"
}
## Test the fully unlocked table. Disable to return to starter gear only.
@export var all_weapons_unlocked := true
const GOLD := Color("ffbb60")
const IVORY := Color("dfd2bc")

@onready var ui = $Overlay/UI
@onready var row = $Overlay/UI/Row
@onready var back = $Overlay/UI/Tools/Back
@onready var confirm = $Overlay/UI/Tools/Confirm
@onready var descend = $Overlay/UI/Tools/Descend
@onready var helmet: Node3D = $Helmet
@onready var grip: Marker3D = $Eye/BucketGrip
@onready var camera: Camera3D = $Eye
@onready var light: OmniLight3D = $Candle/Light

var club_unlocked := false
var step := Step.TABLE
var hands := ["", ""]
var actions := ["", "", ""]
var selected: Node3D
var hand := 0
var choices: Array = []
@onready var picker = $Overlay/UI/SlotPicker
var moving := -1
var rest := {}
var lifts := {}
var elapsed := 0.0
var energy := 1.0
var locked := false
var icon_style: StyleBoxFlat

func _ready():
	club_unlocked = preload("res://game/encounters/travelers.gd").club_unlocked()
	energy = light.light_energy
	icon_style = back.get_theme_stylebox("normal").duplicate()
	icon_style.content_margin_top = 26
	icon_style.content_margin_bottom = 16
	for item in $Items.get_children():
		rest[item] = item.position
	for i in 3:
		picker.bind_button(row.get_child(i), _press.bind(i))
	back.text = PROMPTS.back
	descend.text = PROMPTS.descend
	picker.bind_button(back, _back)
	picker.bind_button(confirm, _confirm)
	picker.bind_button(descend, _request_descent)
	picker.instruction.connect(func(text): ui.get_node("Hint").text = text)
	picker.cancelled.connect(_choose_hand)
	picker.accepted.connect(_accept_slots)
	ui.gui_input.connect(_tap_table)
	_table()

func _process(delta):
	elapsed += delta
	light.light_energy = energy * (1.0 + 0.04 * sin(elapsed * 7) + 0.035 * sin(elapsed * 13.7))
	$Candle/Glow.modulate.a = 0.75 + 0.12 * sin(elapsed * 9.3)

func _tap_table(event: InputEvent):
	if locked: return
	if not (event is InputEventScreenTouch or event is InputEventMouseButton): return
	if not event.pressed or (event is InputEventMouseButton and event.button_index != MOUSE_BUTTON_LEFT): return
	var origin := camera.project_ray_origin(event.position)
	var ray := camera.project_ray_normal(event.position)
	var nearest := INF
	var target: Node3D
	for item in $Items.get_children():
		if not item.visible or item == selected: continue
		var distance: float = item.hit_distance(origin, ray)
		if distance < nearest:
			nearest = distance
			target = item
	if target == null: return
	ui.accept_event()
	# Switching previews abandons only the unconfirmed slot layout.
	picker.hide()
	if selected: _lift(selected, 0.0)
	moving = -1
	_sound("ui_hover")
	selected = target
	_lift(selected, 0.075)
	_choose_hand()

func _lift(item: Node3D, height: float):
	if lifts.has(item): lifts[item].kill()
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	lifts[item] = tween
	tween.tween_property(item, "position", rest[item] + Vector3.UP * height, 0.18)

func _sound(event: String):
	get_tree().call_group("game_audio", "play", event)

func _ready_to_descend() -> bool:
	return hands[0] == "branch" or "" not in hands

func _table():
	step = Step.TABLE
	if selected: _lift(selected, 0.0)
	selected = null
	for item in $Items.get_children():
		item.visible = item.kind not in hands and (all_weapons_unlocked or item.kind in ["sword", "shield"] or (club_unlocked and item.kind == "branch"))
	_show("" if _ready_to_descend() else PROMPTS.start, "", actions)

func _choose_hand():
	step = Step.HAND
	if selected.kind == "branch":
		choices = [PROMPTS.both]
		_show(NAMES.branch, PROMPTS.replace_both if hands != ["", ""] else PROMPTS.two_handed, choices)
		return
	choices = [PROMPTS.left, PROMPTS.right]
	var labels := []
	for i in [1, 0]:
		var kind: String = "branch" if hands[0] == "branch" else hands[i]
		labels.append(choices[1-i] + ("\n" + NAMES[kind] if kind else ""))
	_show(NAMES[selected.kind], PROMPTS.hand, labels)

func _choose_actions():
	step = Step.ACTIONS
	row.hide()
	back.hide()
	confirm.hide()
	var owners := []
	for action in actions: owners.append(_hand_for(action))
	var two_handed: bool = selected.kind == "branch"
	picker.begin(selected.actions, hand, actions, owners, two_handed or hands[0] == "branch", not two_handed)

func _accept_slots(layout: Array, _owners: Array, _origins: Array):
	_sound("choice")
	actions = layout
	if selected.kind == "branch" or hands[0] == "branch": hands = ["", ""]
	hands[hand] = selected.kind
	_table()

func _press(i: int):
	if locked: return
	_sound("ui_hover")
	match step:
		Step.TABLE:
			if actions[i].is_empty():
				if not _ready_to_descend():
					ui.get_node("Hint").text = PROMPTS.tap
					return
				moving = i
				step = Step.ADD
				choices = []
				for item in $Items.get_children():
					if item.kind in hands:
						for action in item.actions:
							if action not in actions: choices.append(action)
				_show(PROMPTS.action, "", choices)
				return
			moving = i
			step = Step.MOVE
			hand = _hand_for(actions[i])
			_show(NAMES[hands[hand]], PROMPTS.tap_swap, actions)
			row.get_child(i).modulate = GOLD
		Step.HAND:
			hand = 0 if selected.kind == "branch" else 1 - i
			_choose_actions()
		Step.MOVE:
			var previous = actions[moving]
			actions[moving] = actions[i]
			actions[i] = previous
			_table()
		Step.ADD:
			actions[moving] = choices[i]
			_table()
		Step.DEPART:
			if i == 1: _depart()
			else: _back()

func _hand_for(action: String) -> int:
	for item in $Items.get_children():
		if action in item.actions: return hands.find(item.kind)
	return -1

func _confirm():
	if locked: return
	_sound("choice")
	if step == Step.MOVE:
		for i in 3:
			if _hand_for(actions[i]) == hand: actions[i] = ""
		hands[hand] = ""
	_table()

func _back():
	if locked: return
	_sound("ui_cancel")
	_table()

func _request_descent():
	if locked or step != Step.TABLE or not _ready_to_descend(): return
	if "" in actions:
		_sound("ui_hover")
		step = Step.DEPART
		_show(PROMPTS.one if actions.count("") == 1 else PROMPTS.two, PROMPTS.warning, [PROMPTS.go_back, PROMPTS.descend])
	else:
		_depart()

func _depart():
	locked = true
	_sound("choice")
	for control in [row, $Overlay/UI/Tools, $Overlay/UI/Heading, $Overlay/UI/Hint]:
		control.hide()
	var start := helmet.transform
	var bounce_start: Vector3 = $Bounce.position
	var pickup := create_tween()
	pickup.tween_property(helmet, "position", start.origin + Vector3(0.0,0.17,0.08), 0.22).set_trans(Tween.TRANS_SINE)
	pickup.tween_property(helmet, "global_position", grip.global_position, 0.46).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	pickup.parallel().tween_property(helmet, "quaternion", grip.global_basis.get_rotation_quaternion(), 0.46).set_trans(Tween.TRANS_SINE)
	# Follow the bucket out of the candle's range using the existing fill light.
	pickup.parallel().tween_property($Bounce, "global_position", camera.to_global(Vector3(-0.3,0.12,-0.42)), 0.46).set_trans(Tween.TRANS_SINE)
	await pickup.finished
	var bindings := []
	for action in actions: bindings.append(maxi(0, _hand_for(action)))
	if departed.get_connections().is_empty():
		# Preview the fade when running this scene by itself.
		var black := ColorRect.new()
		black.color = Color(0, 0, 0, 0)
		ui.add_child(black)
		black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		await create_tween().tween_property(black, "color:a", 1.0, 0.45).finished
		helmet.transform = start
		$Bounce.position = bounce_start
		$Overlay/UI/Tools.show()
		$Overlay/UI/Heading.show()
		$Overlay/UI/Hint.show()
		_table()
		await create_tween().tween_property(black, "color:a", 0.0, 0.3).finished
		black.queue_free()
		locked = false
	else:
		departed.emit({"hands":hands, "slots":actions, "bindings":bindings})

func _show(title: String, hint: String, labels: Array):
	row.show()
	descend.visible = step == Step.TABLE and _ready_to_descend()
	ui.get_node("Heading").text = title
	ui.get_node("Hint").text = hint
	back.visible = step in [Step.HAND, Step.MOVE, Step.ADD]
	confirm.visible = step == Step.MOVE
	confirm.text = PROMPTS.put_back if step == Step.MOVE else PROMPTS.confirm
	for i in 3:
		var button: Button = row.get_child(i)
		button.visible = i < labels.size()
		if not button.visible: continue
		var action: String = labels[i]
		button.icon = ICONS.get(action)
		for style in ["normal", "pressed", "hover"]:
			if button.icon: button.add_theme_stylebox_override(style, icon_style)
			else: button.remove_theme_stylebox_override(style)
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.add_theme_constant_override("icon_max_width", 54)
		button.text = action.replace("Sword Parry", "Parry").replace("Shield Parry", "Parry").replace("Shield Bash", "Bash")
		button.modulate = IVORY
		button.get_node("Frame").tint = IVORY
		if action.is_empty():
			button.text = "+" if _ready_to_descend() else "—"
			button.modulate = Color(0.48,0.41,0.32)
		elif step in [Step.TABLE, Step.MOVE, Step.ADD]:
			button.text += " · L" if _hand_for(action) == 1 else " · R"
