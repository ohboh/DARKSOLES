extends Control

## Run this scene with F6. Reload reads the latest saved resource from disk.
const Book = preload("res://game/dialogue/dialogue_book.gd")
const HUD = preload("res://game/ui/hud.tscn")
const ROOT := "res://game/dialogue/"
const GROUPS := ["npcs","enemies","bosses","merchants","narrative"]
const WORDS = preload("res://game/dialogue/narrative/conversation.tres")
@export var initial_book: Book = preload("res://game/dialogue/npcs/ogre.tres")
@export var initial_cue := "greeting"
@export var sample_values := {
	"price":4, "dregs":12, "hp":5, "weapon":"Broken Sword", "effect":"Holy",
	"amount":2, "stat":"CHARM", "change":"+1", "damage":1, "target":"human",
	"merchant":"The Prophet", "boss":"BONE GOLEM", "direction":"Left", "count":2,
	"steps":157, "kills":31, "best":202
}

@onready var category: OptionButton = $Panel/Controls/Source/Category
@onready var source: OptionButton = $Panel/Controls/Source/Book
@onready var cues: OptionButton = $Panel/Controls/Cue
@onready var playback = $Panel/Controls/Playback
@onready var status: Label = $Panel/Controls/Status
var hud: Control
var book: Book
var field := ""
var pool := PackedStringArray()
var pages := PackedStringArray()
var variation := 0
var page := 0
var age := 0.0
var label: Label
var category_id := ""
var buttons: Array[Button] = []

func _ready():
	# Use the shipped controls, fonts, margins and theme without booting a run.
	hud = HUD.instantiate()
	hud.set_script(null)
	add_child(hud)
	move_child(hud, 1)
	for child in hud.get_children():
		if child is Control: child.hide()
	for i in 3:
		var button: Button = hud.get_node("Merchant/BottomRow/Item%d" % (i+1))
		for child in button.get_children():
			if child is Label: child.hide()
		buttons.append(button)
	for menu in [cues,source,category]:
		menu.get_popup().max_size = Vector2i(520,650)
	for id in GROUPS: category.add_item(id.capitalize() if id != "npcs" else "NPCs")
	category.item_selected.connect(select_group)
	source.item_selected.connect(select_book)
	cues.item_selected.connect(select_cue)
	playback.get_node("Previous").pressed.connect(func(): show_page(page-1))
	playback.get_node("Next").pressed.connect(func(): show_page(page+1))
	playback.get_node("Replay").pressed.connect(func(): show_page(page))
	playback.get_node("Variant").pressed.connect(func(): select_variant((variation+1)%pool.size()))
	playback.get_node("Reload").pressed.connect(func(): select_book(source.selected,field))
	var path := initial_book.resource_path if initial_book else ""
	select_group(maxi(0,GROUPS.find(path.get_base_dir().get_file())), path, initial_cue)

func select_group(index: int, path := "", key := ""):
	category.select(index)
	category_id = GROUPS[index]
	source.clear()
	var folder := ROOT + category_id + "/"
	var selected := 0
	for file in DirAccess.get_files_at(folder):
		if not file.ends_with(".tres"): continue
		var idx := source.item_count
		source.add_item(file.get_basename().capitalize())
		source.set_item_metadata(idx, folder+file)
		if folder+file == path: selected = idx
	select_book(selected, key)

func select_book(index: int, key := ""):
	source.select(index)
	book = ResourceLoader.load(source.get_item_metadata(index),"",ResourceLoader.CACHE_MODE_IGNORE)
	cues.clear()
	var selected := -1
	for cue in book.cues():
		var idx := cues.item_count
		cues.add_item(cue.capitalize())
		cues.set_item_metadata(idx,cue)
		if cue == key or (selected < 0 and not str(book.get(cue)).is_empty() and not cue.ends_with("speaker")):
			selected = idx
	select_cue(maxi(0,selected))

func select_cue(index: int):
	cues.select(index)
	field = cues.get_item_metadata(index)
	pool = book.variants(field)
	select_variant(0)

func select_variant(index: int):
	variation = index
	pages = pool[index].format(sample_values).split(Book.PAGE)
	if field == "invocation": pages = pool[index].split("\n")
	show_page(0)

func captions() -> Array:
	var items := []
	var cue := field.split("_choice_")[0]
	for i in range(1,4):
		var key := cue+"_choice_"+str(i)
		if key in book: items.append(book.read(key,sample_values,0))
	if category_id == "merchants":
		return [WORDS.ask, WORDS.threaten] if field == "talk_lines" else [WORDS.purchase, WORDS.talk]
	if "trade_left" in book: return [book.read("trade_left",sample_values),book.read("trade_right",sample_values),book.leave]
	if "label_body" in book and items.is_empty():
		return [book.label_body,book.label_fortune,book.label_leave] if cue in ["improve","restore"] else [book.label_atk,book.label_spd,book.label_back]
	if "open_chest" in book:
		if field in ["chest","question","leave_chest","open_chest"]: return [book.open_chest,book.leave_chest]
		if field in ["which_hand","left","right","both","no_arm"]: return [book.left,book.right]
		return [book.take,book.imbue.format(sample_values),book.scrap]
	if "plead" in book: return [book.plead,book.reason,book.threaten]
	if "respite" in book: return [book.body,book.fortune,book.rest]
	return items

func show_page(index: int):
	page = clampi(index,0,pages.size()-1)
	age = 0.0
	var text := pages[page]
	var title := ""
	for key in ["speaker","merchant_name","boss_name"]:
		if key in book and not str(book.get(key)).is_empty(): title = book.get(key)
	if "gaol_speaker" in book:
		title = book.sump_speaker if field.begins_with("sump") else (book.gaol_speaker if field.begins_with("gaol") or field=="healed" else book.undergloom_speaker)
	if text.begins_with("@") and text.contains("\n"):
		title = text.get_slice("\n",0).substr(1)
		text = text.substr(text.find("\n")+1)
	var items := captions()
	if "_choice_" in field:
		text = book.read(field.split("_choice_")[0],sample_values,0).split(Book.PAGE)[-1]
	var combat := category_id in ["enemies","bosses"]
	var notice := field.ends_with("_notice") or (field == "approach" and items.is_empty()) or book.resource_path.ends_with("/notices.tres")
	var more := page+1 < pages.size()
	var play := hud.get_node("Play")
	var merchant := hud.get_node("Merchant")
	play.visible = combat or notice
	merchant.visible = not play.visible
	for child in play.get_children():
		if child is Control: child.hide()
	if notice:
		label = play.get_node("Notice")
	elif combat:
		label = play.get_node("Dialogue")
		play.get_node("Speaker").text = title
		play.get_node("Speaker").show()
		play.get_node("BottomRow").visible = not more
		for i in 3:
			var slot = play.get_node("BottomRow/Slot%d"%(i+1))
			slot.get_node("Icon").action = ["Plead","Reason","Threaten"][i]
			slot.get_node("Cooldown").hide()
			slot.get_node("Caption").text = [WORDS.plead,WORDS.reason,WORDS.threaten][i]
	else:
		label = merchant.get_node("Dialogue")
		merchant.get_node("Name").text = title
		merchant.get_node("Stats").text = "HP 5/6 · ATK +1 · SPD 1 · CHM 1 · LCK 1" if category_id in ["npcs","merchants"] else ""
		merchant.get_node("Leave").hide()
		merchant.get_node("BottomRow").visible = not more
		for i in 3:
			buttons[i].visible = i < items.size()
			if buttons[i].visible: buttons[i].text = items[i]
	hud.get_node("PageHint").visible = more
	hud.get_node("PageHint").text = WORDS.advance
	label.show()
	label.text = text
	label.visible_characters = -1 if notice else 0
	playback.get_node("Previous").disabled = page == 0
	playback.get_node("Next").disabled = not more
	playback.get_node("Variant").disabled = pool.size() <= 1
	check_fit.call_deferred()

func check_fit():
	if label == hud.get_node("Merchant/Dialogue"): Book.place_stats(label,hud.get_node("Merchant/Stats"))
	var height := label.get_line_height() * label.get_line_count()
	var limit := (label.anchor_bottom - label.anchor_top) * hud.size.y
	var warning := ""
	if label.text.is_empty(): warning = "Empty field"
	elif height > limit + 1: warning = "Text exceeds frame"
	for button in buttons:
		if not button.is_visible_in_tree(): continue
		if button.get_combined_minimum_size().x > hud.size.x/buttons.filter(func(b): return b.visible).size():
			warning = "Check choice width"
	status.modulate = Color("ee9879") if warning else Color("b8b0a4")
	status.text = "Page %d/%d    ·    Variant %d/%d    ·    %s" % [page+1,pages.size(),variation+1,pool.size(),warning if warning else "%d characters"%label.text.length()]

func _process(delta):
	if label and label.visible_characters >= 0:
		age += delta
		label.visible_characters = int(age * 30.0)
		if label.visible_characters >= label.get_total_character_count(): label.visible_characters = -1

func _input(event):
	if page+1 >= pages.size() or event.device == InputEvent.DEVICE_ID_EMULATION: return
	if event is InputEventScreenTouch or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		if event.pressed and not $Panel.get_global_rect().has_point(event.position):
			show_page(page+1)
			get_viewport().set_input_as_handled()

func _unhandled_input(event):
	if event.is_action_pressed("ui_accept") and page+1 < pages.size(): show_page(page+1)
