class_name CollectionMenu
extends Control
## Console home: lists every installed game with its icon and name, and
## launches the one the player picks.
##
## Games are discovered from [member games_root] through [GameCatalog], so
## adding a game folder with a manifest is enough for it to show up here.

## Folder scanned for installed games.
@export var games_root: String = ConsoleScenes.BUNDLED_GAMES

const TILE_SIZE: Vector2 = Vector2(180, 200)
const ICON_SIZE: Vector2 = Vector2(112, 112)

@onready var _title_label: Label = %TitleLabel
@onready var _games_grid: GridContainer = %GamesGrid
@onready var _empty_label: Label = %EmptyLabel
@onready var _quit_button: Button = %QuitButton

var _games: Array[GameDescriptor] = []


## Fills the texts and builds one tile per discovered game.
func _ready() -> void:
	_title_label.text = ConsoleText.TITLE
	_empty_label.text = ConsoleText.EMPTY_COLLECTION
	_quit_button.text = ConsoleText.QUIT_BUTTON
	_quit_button.pressed.connect(_on_quit_pressed)
	_games = GameCatalog.discover(games_root)
	_empty_label.visible = _games.is_empty()
	for game: GameDescriptor in _games:
		_games_grid.add_child(_create_game_tile(game))
	if _games_grid.get_child_count() > 0:
		(_games_grid.get_child(0) as Button).grab_focus()


## Returns the games currently listed.
func get_games() -> Array[GameDescriptor]:
	return _games.duplicate()


## Builds a button showing the icon and name of [param game].
func _create_game_tile(game: GameDescriptor) -> Button:
	var tile: Button = Button.new()
	tile.custom_minimum_size = TILE_SIZE
	tile.pressed.connect(_on_game_selected.bind(game))
	var content: VBoxContainer = VBoxContainer.new()
	content.set_anchors_preset(Control.PRESET_FULL_RECT)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	var icon_rect: TextureRect = TextureRect.new()
	icon_rect.texture = game.load_icon()
	icon_rect.custom_minimum_size = ICON_SIZE
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var name_label: Label = Label.new()
	name_label.text = game.display_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(icon_rect)
	content.add_child(name_label)
	tile.add_child(content)
	return tile


## Opens the entry scene of [param game].
func _on_game_selected(game: GameDescriptor) -> void:
	get_tree().change_scene_to_file(game.entry_scene)


## Closes the application.
func _on_quit_pressed() -> void:
	get_tree().quit()
