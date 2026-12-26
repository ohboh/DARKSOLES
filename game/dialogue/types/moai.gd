extends "res://game/dialogue/dialogue_book.gd"

@export_group("Identity")
@export_multiline var speaker := ""

@export_group("Conversation")
@export_multiline var approach := ""
@export_multiline var listen := ""

@export_group("Choices")
@export_multiline var approach_choice_1 := ""
@export_multiline var approach_choice_2 := ""
@export_multiline var approach_choice_3 := ""
@export_multiline var listen_choice_1 := ""
@export_multiline var listen_choice_2 := ""
@export_multiline var listen_choice_3 := ""

@export_group("Notices")
@export_multiline var destroyed := ""
@export_multiline var reward := ""
