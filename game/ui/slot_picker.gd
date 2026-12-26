extends Control

const PROMPTS = preload("res://game/dialogue/narrative/weapon_table.tres")

signal accepted(actions: Array, bindings: Array, origins: Array)
signal cancelled
signal instruction(text: String)

const ICONS = preload("res://game/ui/action_icon.gd").ICONS
const GOLD := Color("ffbb60")
const IVORY := Color("dfd2bc")

var available: Array
var hand: int
var slots: Array
var bindings: Array
# Source slot for a retained action. Its current cooldown moves with it at confirmation.
var origins: Array
var pending := -1
var target := -1
var preparing := false
var styles := []

func _ready():
	$Tools/Back.text = PROMPTS.back
	$Tools/Confirm.text = PROMPTS.confirm
	# Exported instances can lose their root anchors. Both rows use bottom offsets.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for padding in [9, 26]:
		var style = $Tools/Back.get_theme_stylebox("normal").duplicate()
		style.content_margin_top = padding
		style.content_margin_bottom = padding * 0.65
		styles.append(style)
	for i in 3:
		bind_button($Actions.get_child(i), choose.bind(i))
		bind_button($Slots.get_child(i), place.bind(i))
	bind_button($Tools/Back, cancel)
	bind_button($Tools/Confirm, commit)

func bind_button(button: Button, callback: Callable):
	button.pressed.connect(callback)
	if ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch"): return
	button.gui_input.connect(func(event):
		if event is InputEventScreenTouch and event.pressed and not button.disabled:
			button.accept_event()
			callback.call()
	)

func begin(options: Array, side: int, current: Array, owners: Array, clear_both := false, at_table := false):
	available = options
	hand = side
	preparing = at_table
	slots = current.duplicate()
	bindings = owners.duplicate()
	origins = [0, 1, 2]
	for i in 3:
		if clear_both or bindings[i] == hand or slots[i] == "":
			_clear(i)
	pending = -1
	target = -1
	show()
	_refresh()

func _clear(i: int):
	slots[i] = ""
	bindings[i] = 0
	origins[i] = -1

func _assigned(action: String) -> int:
	for i in 3:
		if slots[i] == action and bindings[i] == hand: return i
	return -1

func choose(index: int):
	if index < 0 or index >= available.size(): return
	var prior := _assigned(available[index])
	if target >= 0:
		pending = index
		place(target)
		return
	if prior >= 0:
		_clear(prior)
		pending = -1
	else:
		pending = -1 if pending == index else index
	_refresh()

func place(index: int):
	if index < 0 or index >= 3: return
	if pending >= 0:
		var action: String = available[pending]
		var prior := _assigned(action)
		var vacancy := slots.find("")
		if prior >= 0:
			_swap(prior, index)
		elif preparing and (_new_count() >= 2 or (vacancy < 0 and bindings[index] != hand)):
			pending = -1
			target = -1
			_refresh()
			instruction.emit(PROMPTS.keep)
			return
		else:
			if slots[index] != "" and vacancy >= 0:
				_swap(index, vacancy)
			slots[index] = action
			bindings[index] = hand
			origins[index] = -1
		pending = -1
		target = -1
	elif target >= 0:
		_swap(index, target)
		target = -1
	else:
		target = index
	_refresh()

func _new_count() -> int:
	var count := 0
	for i in 3:
		if not slots[i].is_empty() and bindings[i] == hand: count += 1
	return count

func _swap(a: int, b: int):
	for values in [slots, bindings, origins]:
		var old = values[a]
		values[a] = values[b]
		values[b] = old

func cancel():
	if pending >= 0 or target >= 0:
		pending = -1
		target = -1
		_refresh()
	else:
		hide()
		cancelled.emit()

func can_commit() -> bool:
	return visible and $Tools/Confirm.visible

func commit():
	if not can_commit(): return
	hide()
	accepted.emit(slots, bindings, origins)

func _refresh():
	get_tree().call_group("game_audio", "play", "ui_hover")
	for i in 3:
		var option = $Actions.get_child(i)
		option.visible = i < available.size()
		if option.visible:
			var assigned := _assigned(available[i])
			var suffix := " · %d" % (assigned + 1) if assigned >= 0 else ""
			_display(option, available[i], suffix, i == pending or assigned >= 0, 0)
		var side := " · L" if bindings[i] == 1 else " · R"
		_display($Slots.get_child(i), slots[i], side, i == target, 1)
	$Tools/Confirm.visible = pending < 0 and target < 0 and _new_count() > 0
	if pending >= 0:
		instruction.emit(PROMPTS.pick if "" in slots else PROMPTS.replace_slot)
	elif target >= 0:
		instruction.emit(PROMPTS.swap)
	else:
		instruction.emit(PROMPTS.select if not $Tools/Confirm.visible else PROMPTS.swap_slots)

func _display(button: Button, action: String, suffix: String, highlighted: bool, style_index: int):
	var label := action.replace("Sword Parry", "Parry").replace("Shield Parry", "Parry").replace("Shield Bash", "Bash")
	var icon_action := action
	if "Cleave" in available:
		if action == "Swing": icon_action = "Greatsword Swing"
		elif action == "Brace": icon_action = "Greatsword Brace"
	button.icon = ICONS.get(icon_action)
	button.add_theme_font_size_override("font_size", 34 if action.is_empty() else 24)
	button.text = "+" if action.is_empty() else label + suffix
	button.modulate = GOLD if highlighted else IVORY
	button.get_node("Frame").tint = GOLD if highlighted else IVORY
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.add_theme_constant_override("icon_max_width", 42 if style_index == 0 else 54)
	for style in ["normal", "pressed", "hover"]:
		button.add_theme_stylebox_override(style, styles[style_index])
