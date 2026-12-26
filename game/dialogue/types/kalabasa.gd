extends "res://game/dialogue/dialogue_book.gd"

@export_group("Identity")
@export_multiline var speaker := ""

@export_group("Conversation")
@export_multiline var offer := ""
@export_multiline var collection := ""

@export_group("Choices")
@export_multiline var offer_choice_1 := ""
@export_multiline var offer_choice_2 := ""
@export_multiline var collection_choice_1 := ""

@export_group("Notices")
@export_multiline var accepted := ""
@export_multiline var marked := ""
@export_multiline var fulfilled := ""
@export_multiline var broken := ""
