extends Camera3D
@export_range(0.,20.,.5) var stair_look_down := 9.0
@export_range(.1,5,.1) var walking_speed := 1.65
@export_group("Combat feel")
@export_range(0.0, 0.15, 0.005) var hit_stop_duration := 0.045
@export_group("Player")
@export_range(1,50) var starting_health := 5
@export var guard_window := .7
@export var parry_window := .22
@export var duck_window := .14
@export var duck_duration := .30
@export var duck_cooldown := .90
@export_range(1,20) var sword_damage := 1
@export_range(0,20) var bash_max_damage := 1
@export_range(.05,5,.05) var bash_stun := 1.3
@export_range(.05,5,.05) var crush_stun := 1.2
@export_range(.05,5,.05) var heavy_bolt_stun := 1.2
@export_range(.05,5,.05) var parry_stun := 1.8
@export_range(1,20) var fireball_damage := 2
@export_range(.05,2,.01) var flight_duration := .34
@export_range(1, 10) var burn_ticks := 3
@export_range(0.5, 5.0, 0.1) var burn_interval := 1.4
@export_range(1, 5) var burn_tick_damage := 1
@export_range(1,20) var flask_healing := 1
@export_range(1, 10) var prayer_ticks := 3
@export_range(0.5, 10.0, 0.1) var prayer_interval := 2.5
@export_range(1, 5) var prayer_tick_healing := 1
@export_range(1.0, 2.0, 0.05) var greatsword_speed := 1.2
@export_range(1.0, 2.0, 0.05) var greatsword_recovery := 1.4
@export_range(0.25, 1.5, 0.05) var greatsword_cooldown_scale := 0.65
@export var cooldowns := {"Cleave":1.6,"Heavy Bolt":3.2,"Brace":1.3,"Fire":1.5,"Swing":1.0,"Crush":2.2,"Slash":.7,"Shield":1.3,"Sword Parry":1.2,"Shield Parry":1.2,"Shield Bash":2.0,"Fireball":4.5,"Mend":7.,"Banish":3.0,"Prayer":14.0}
@export_range(0,20) var arm_loss_health := 2
@export_enum("Slash","Shield","Sword Parry","Shield Parry","Shield Bash","Mend","Fireball","Banish","Prayer","Fire","Swing","Crush","Cleave","Brace","Heavy Bolt") var first_action := "Slash"
@export_enum("Slash","Shield","Sword Parry","Shield Parry","Shield Bash","Mend","Fireball","Banish","Prayer","Fire","Swing","Crush","Cleave","Brace","Heavy Bolt") var second_action := "Shield"
@export_enum("Slash","Shield","Sword Parry","Shield Parry","Shield Bash","Mend","Fireball","Banish","Prayer","Fire","Swing","Crush","Cleave","Brace","Heavy Bolt") var third_action := "Sword Parry"

@export_group("Imbuements")
@export_range(1, 10) var heavy_bonus := 1
@export_range(0.0, 1.0, 0.05) var heavy_stun_chance := 0.35
@export_range(0.1, 4.0, 0.1) var heavy_stun := 0.9
@export_range(1, 10) var branch_bonus := 3
@export_range(0.1, 4.0, 0.1) var branch_stun := 1.6
@export_range(1, 10) var holy_undead_bonus := 4
@export_range(1, 10) var holy_prayer_bonus := 1
@export_range(1, 10) var flaming_fireball_bonus := 2
@export_range(1.0, 2.5, 0.05) var flaming_fireball_scale := 1.55

func action_name(action: String) -> String:
	return {"Sword":"Slash", "Parry":"Sword Parry"}.get(action, action)

func action_cooldown(action: String) -> float:
	var legacy: String = {"Slash":"Sword", "Sword Parry":"Parry", "Shield Parry":"Parry"}.get(action, action)
	return float(cooldowns.get(action, cooldowns.get(legacy, 1.2)))
