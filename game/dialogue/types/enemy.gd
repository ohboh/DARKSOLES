extends "res://game/dialogue/dialogue_book.gd"

@export_group("Identity")
## Leave empty for anonymous speech. A line starting with @ can override the name per page.
@export_multiline var speaker := ""

@export_group("First contact")
@export_multiline var greeting := ""
@export_multiline var plead_peaceful := ""
@export_multiline var reason_peaceful := ""
@export_multiline var threaten_peaceful := ""
@export_multiline var plead_angry := ""
@export_multiline var reason_angry := ""
@export_multiline var threaten_angry := ""

@export_group("After being hit")
@export_multiline var wounded_greeting := ""
@export_multiline var wounded_plead_peaceful := ""
@export_multiline var wounded_reason_peaceful := ""
@export_multiline var wounded_threaten_peaceful := ""
@export_multiline var wounded_plead_angry := ""
@export_multiline var wounded_reason_angry := ""
@export_multiline var wounded_threaten_angry := ""

@export_group("Defeat")
## Leave blank to skip the farewell. Separate alternatives with === on its own line.
@export_multiline var farewells := ""

@export_group("Battle notices")
@export_multiline var boss_name := ""
@export_multiline var phase2_notice := ""
@export_multiline var phase2_swarm_name := ""
@export_multiline var phase3_notice := ""
@export_multiline var transform_notice := ""
@export_multiline var summon_name := ""
@export_multiline var summon_notice := ""
@export_multiline var summon_defeat_notice := ""
