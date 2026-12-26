extends "res://game/dialogue/dialogue_book.gd"

@export_group("Identity")
@export_multiline var merchant_name := ""

@export_group("Conversation")
## These pools use === on its own line between entries. Use --- between pages.
@export_multiline var greetings := ""
## Ask cycles through these entries in order.
@export_multiline var talk_lines := ""
@export_multiline var buy_lines := ""
@export_multiline var broke_lines := ""
@export_multiline var leave_bought_lines := ""
@export_multiline var leave_empty_lines := ""
@export_multiline var full_hp_line := ""
@export_multiline var intact_arm_line := ""
@export_multiline var threaten_line := ""
