extends "res://game/dialogue/dialogue_book.gd"

@export_group("Identity")
@export_multiline var speaker := ""

@export_group("Conversation")
@export_multiline var greeting := ""
@export_multiline var fatal_trade := ""
@export_multiline var improve := ""
@export_multiline var restore := ""
@export_multiline var no_skills := ""
@export_multiline var one_skill := ""
@export_multiline var pick_skill := ""
@export_multiline var empty := ""
@export_multiline var result := ""

@export_group("Choices")
@export_multiline var greeting_choice_1 := ""
@export_multiline var greeting_choice_2 := ""
@export_multiline var greeting_choice_3 := ""
@export_multiline var fatal_trade_choice_1 := ""
@export_multiline var label_body := ""
@export_multiline var label_fortune := ""
@export_multiline var label_leave := ""
@export_multiline var label_back := ""
@export_multiline var label_atk := ""
@export_multiline var label_spd := ""
@export_multiline var label_charm := ""
@export_multiline var label_luck := ""
