extends "res://game/dialogue/dialogue_book.gd"

@export_group("Identity")
@export_multiline var speaker := ""

@export_group("Conversation")
@export_multiline var offer := ""
@export_multiline var broke := ""

@export_group("Choices")
@export_multiline var offer_choice_1 := ""
@export_multiline var offer_choice_2 := ""
@export_multiline var broke_choice_1 := ""

@export_group("Notices")
@export_multiline var full_health := ""
@export_multiline var healed := ""
