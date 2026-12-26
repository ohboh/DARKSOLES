extends "res://game/dialogue/dialogue_book.gd"

@export_group("Identity")
@export_multiline var speaker := ""

@export_group("Conversation")
@export_multiline var reason := ""
@export_multiline var greeting := ""

@export_group("Choices")
@export_multiline var reason_choice_1 := ""
@export_multiline var reason_choice_2 := ""
@export_multiline var greeting_choice_1 := ""
@export_multiline var greeting_choice_2 := ""
@export_multiline var greeting_choice_3 := ""

@export_group("Notices")
@export_multiline var approach := ""
@export_multiline var pleaded := ""
@export_multiline var unlock := ""
@export_multiline var save_error := ""
