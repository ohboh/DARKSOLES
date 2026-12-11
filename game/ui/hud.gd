extends Control

var run
@export var descriptions={"Shield Bash":"Staggers a foe.","Fireball":"Burns the nearest foe.","Mend":"Restores one life.","Banish":"Oneshot undead. Does nothing to other foes."}

func bind(controller):
	run=controller
	$Play/Talk.pressed.connect(run.begin_talk)
	$Title/Descend.pressed.connect(run.request_run)
	$Death/Restart.pressed.connect(run.request_run)
	$Treasure/BottomRow/Open.pressed.connect(run.decide_treasure.bind(true))
	$Treasure/BottomRow/Leave.pressed.connect(run.decide_treasure.bind(false))
	$Relic/Leave.pressed.connect(run.replace_slot.bind(-1))
	$Play/ShaderToggle.pressed.connect(run.toggle_dither_shaders)
	for i in 3:
		get_node("Relic/BottomRow/Slot%d"%(i+1)).pressed.connect(pickup_button.bind(i))
		get_node("Play/BottomRow/Slot%d"%(i+1)).pressed.connect(run.act.bind(i))
	refresh()

func refresh():
	$Title.visible=run.state=="title"
	$Relic.visible=run.state.begins_with("weapon_")
	$Death.visible=run.state=="dead"
	$Treasure.visible=run.state=="treasure"
	$Play.visible=run.state in ["run","turn","talk","talk_reply"]
	if $Play.visible:
		var talking: bool = run.state in ["talk", "talk_reply"]
		$Play/Talk.visible = run.state == "talk" or (run.state == "run" and run.fight >= 0 and not run.tiles[run.fight].obj.talked)
		$Play/Talk.text = "Back" if run.state == "talk" else "Talk"
		$Play/Dialogue.visible = talking
		$Play/Dialogue.text = run.dialogue
		$Play/Dialogue.visible_characters = int(run.dialogue_age * 30.0)
		$Play/BranchPrompt.visible = run.pending == 9 and run.choices().size() > 1
		$Play/ShaderToggle.text = "FX: ON" if run.dither_shaders_enabled else "FX: OFF"
		$Play/Distance.text="%d m"%int(run.p*2)
		$Play/Notice.text=run.notice if run.notice_t>0 else ""
		for i in 3:
			var slot=get_node("Play/BottomRow/Slot%d"%(i+1))
			slot.disabled = run.state == "talk_reply"
			var caption: Label = slot.get_node("Caption")
			caption.anchor_top = 0.0 if talking else 0.57391304
			caption.anchor_bottom = 1.0 if talking else 0.95652174
			caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			if talking:
				slot.get_node("Caption").text = ["Plead", "Reason", "Threaten"][i]
				slot.get_node("Icon").visible = false
				slot.get_node("Cooldown").visible = false
				slot.modulate = Color.WHITE
				continue
			slot.get_node("Icon").visible = true
			var action=run.slots[i]
			slot.get_node("Caption").text=("Parry" if action in ["Sword Parry", "Shield Parry"] else "Slash" if action=="Sword" else action) + (" · R" if run.slot_hands[i]==0 else " · L") if not action.is_empty() else "Empty"
			slot.get_node("Icon").action=action
			var cover=slot.get_node("Cooldown")
			cover.visible=run.cd[i]>0
			cover.anchor_top=1.-run.cd[i]/run.cam.action_cooldown(action)
			slot.modulate=Color(.4,.4,.4) if not run.arm and run.slot_hands[i]==1 else Color.WHITE
	elif $Relic.visible:
		refresh_pickup()
	elif $Death.visible:
		$Death/Summary.text="%d m descended   ·   %d foes slain"%[run.p*2,run.kills]
		$Death/Best.text="Best descent   /   %d m"%run.best
	$WeaponPreview.visible=$Relic.visible
	queue_redraw()

func _draw():
	if not run or not $Play.visible or run.state in ["talk", "talk_reply"]: return
	draw_set_transform(Vector2.ZERO,0,size/Vector2(540,1170))
	if run.success>0: draw_arc(Vector2(270,491),6+(0.3-run.success)*648,0,TAU,72,Color.WHITE,2)
	var branch_choices: Array = run.choices()
	if branch_choices.size() > 1:
		var font := get_theme_default_font()
		for dir in branch_choices:
			var cx := 105.0 if dir < 0 else (270.0 if dir == 0 else 435.0)
			var cy := 205.0
			var selected: bool = (run.pending == dir)
			var pts: PackedVector2Array
			if dir < 0:
				pts = PackedVector2Array([Vector2(cx + 14.0, cy - 16.0), Vector2(cx - 14.0, cy), Vector2(cx + 14.0, cy + 16.0)])
			elif dir > 0:
				pts = PackedVector2Array([Vector2(cx - 14.0, cy - 16.0), Vector2(cx + 14.0, cy), Vector2(cx - 14.0, cy + 16.0)])
			else:
				pts = PackedVector2Array([Vector2(cx - 16.0, cy + 12.0), Vector2(cx, cy - 14.0), Vector2(cx + 16.0, cy + 12.0)])
			draw_polyline(pts, Color.BLACK, 6.0, true)
			draw_polyline(pts, Color.WHITE, 4.5 if selected else 3.0, true)
			var label := "LEFT" if dir < 0 else ("AHEAD" if dir == 0 else "RIGHT")
			var label_pos := Vector2(cx - 60.0, cy + 40.0)
			draw_string_outline(font, label_pos, label, HORIZONTAL_ALIGNMENT_CENTER, 120, 17, 4, Color.BLACK)
			draw_string(font, label_pos, label, HORIZONTAL_ALIGNMENT_CENTER, 120, 17, Color.WHITE)
	if run.fight<0: return
	var enemy=run.tiles[run.fight].obj
	var center=run.cam.unproject_position(enemy.glow.global_position)*Vector2(540,1170)/size
	if enemy.mode=="wind":
		draw_arc(center,42,0,TAU,80,Color.WHITE,2)
		draw_arc(center,42+114*enemy.timer/enemy.dur,0,TAU,100,Color.RED if enemy.heavy else Color.WHITE,4)
	elif enemy.mode=="stun":
		draw_string(get_theme_default_font(),Vector2(0,center.y-137),"STUNNED",HORIZONTAL_ALIGNMENT_CENTER,540,17)

func _gui_input(event):
	if not run: return
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if not event.pressed: return
		if event is InputEventMouseButton and event.button_index!=MOUSE_BUTTON_LEFT: return
		if event.position.y < $Play/BottomRow.position.y:
			run.choose(clampi(int(event.position.x/size.x*3.),0,2)-1)

func _unhandled_key_input(event):
	if not run or not event.pressed or event.echo: return
	match event.keycode:
		KEY_ENTER,KEY_SPACE:
			if run.state in ["title","dead"]: run.request_run()
		KEY_1,KEY_A: run.act(0)
		KEY_2,KEY_S: run.act(1)
		KEY_3,KEY_D: run.act(2)
		KEY_LEFT: run.choose(-1)
		KEY_UP: run.choose(0)
		KEY_RIGHT: run.choose(1)
		KEY_F1,KEY_V: run.toggle_dither_shaders()

func pickup_button(index: int):
	match run.state:
		"weapon_offer":
			if index > 1: return
			run.pickup_choice(index)
		"weapon_hand":
			if index < 2:
				run.pickup_choice(1 if index==0 else 0)
		"weapon_actions":
			if index < run.weapon_actions().size():
				run.pickup_choice(index)
		"weapon_slots":
			run.pickup_choice(index)
	refresh()

func refresh_pickup():
	$Relic/Heading.text="WEAPON FOUND"
	$Relic/Offer.text=run.offer
	$Relic/Description.text=run.weapon_summary(run.offered_weapon)
	$Relic/Leave.visible=false
	var labels: Array = []
	var disabled := [false,false,false]
	match run.state:
		"weapon_offer":
			$Relic/Instruction.text="Take this weapon?"
			labels=["Take","Discard",""]
		"weapon_hand":
			$Relic/Instruction.text="Replace which hand?"
			labels=["Left","Right",""]
			$Relic/Leave.visible=true
			$Relic/Leave.disabled=false
			$Relic/Leave.text="Back"
			disabled[0]=not run.arm
		"weapon_actions":
			$Relic/Instruction.text="Choose your actions"
			for action in run.weapon_actions():
				var caption: String="Slash" if action=="Sword" else action
				labels.append(("[+] " if action in run.selected_actions else "")+caption)
			while labels.size()<3: labels.append("")
			$Relic/Leave.visible=not run.selected_actions.is_empty()
			$Relic/Leave.text="Confirm"
			$Relic/Leave.disabled=run.selected_actions.is_empty()
		"weapon_slots":
			$Relic/Instruction.text="Place "+run.selected_actions[0]+" in a slot"
			for action in run.slots: labels.append(action if not action.is_empty() else "Empty")
			for i in run.assigned_pickup_slots: disabled[i]=true
	for i in 3:
		var button=get_node("Relic/BottomRow/Slot%d"%(i+1))
		button.visible=not labels[i].is_empty()
		button.disabled=disabled[i]
		button.text=labels[i]
	$WeaponPreview.show_weapon(run.offered_weapon)
