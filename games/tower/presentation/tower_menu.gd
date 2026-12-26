class_name TowerMenu
extends Control
## Start menu of Tower: play, read the rules, or go back to the collection.

@onready var _title_label: Label = %TitleLabel
@onready var _play_button: Button = %PlayButton
@onready var _rules_button: Button = %RulesButton
@onready var _quit_button: Button = %QuitButton

var _rules_dialog: TowerRulesDialog = TowerRulesDialog.new()


## Fills the texts, wires the buttons and adds the rules dialog.
func _ready() -> void:
	_title_label.text = TowerText.GAME_TITLE
	_play_button.text = TowerText.PLAY_BUTTON
	_rules_button.text = TowerText.RULES_BUTTON
	_quit_button.text = TowerText.QUIT_BUTTON
	add_child(_rules_dialog)
	_play_button.pressed.connect(_on_play_pressed)
	_rules_button.pressed.connect(_rules_dialog.open)
	_quit_button.pressed.connect(_on_quit_pressed)
	_play_button.grab_focus()


## Opens a new match.
func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(TowerScenes.MATCH)


## Returns to the console's collection menu.
func _on_quit_pressed() -> void:
	get_tree().change_scene_to_file(ConsoleScenes.COLLECTION_MENU)
