class_name CollectionMenu
extends Control
## Console home: lists every installed game with its icon and name, and
## launches the one the player picks.
##
## Games are discovered from [member games_root] through [GameCatalog], so
## adding a game folder with a manifest is enough for it to show up here.
## The grid uses as many columns as fit the window, up to three, and at most
## three rows; further games go to the next page.

## Folder scanned for installed games.
@export var games_root: String = ConsoleScenes.BUNDLED_GAMES

const TILE_SIZE: Vector2 = Vector2(180, 176)
const ICON_SIZE: Vector2 = Vector2(104, 104)
const GRID_SEPARATION: float = 20.0

@onready var _title_label: Label = %TitleLabel
@onready var _scroll: ScrollContainer = %Scroll
@onready var _games_grid: GridContainer = %GamesGrid
@onready var _empty_label: Label = %EmptyLabel
@onready var _page_bar: HBoxContainer = %PageBar
@onready var _previous_button: Button = %PreviousButton
@onready var _page_label: Label = %PageLabel
@onready var _next_button: Button = %NextButton
@onready var _quit_button: Button = %QuitButton

var _games: Array[GameDescriptor] = []
var _columns: int = CollectionLayout.MAX_COLUMNS
var _page: int = 0


## Fills the texts, discovers the games and shows the first page.
func _ready() -> void:
	_title_label.text = ConsoleText.TITLE
	_empty_label.text = ConsoleText.EMPTY_COLLECTION
	_previous_button.text = ConsoleText.PREVIOUS_PAGE
	_next_button.text = ConsoleText.NEXT_PAGE
	_quit_button.text = ConsoleText.QUIT_BUTTON
	_quit_button.visible = ConsoleQuit.can_quit_application()
	_previous_button.pressed.connect(_on_previous_pressed)
	_next_button.pressed.connect(_on_next_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)
	_scroll.resized.connect(_on_scroll_resized)
	_games = GameCatalog.discover(games_root)
	_empty_label.visible = _games.is_empty()
	_update_columns()
	_show_page(0)


## Returns the games currently listed.
func get_games() -> Array[GameDescriptor]:
	return _games.duplicate()


## Returns the current page index, starting at zero.
func get_page() -> int:
	return _page


## Returns how many columns the grid is using.
func get_columns() -> int:
	return _columns


## Rebuilds the grid with the games of [param page].
func _show_page(page: int) -> void:
	_page = CollectionLayout.clamp_page(page, _games.size(), _columns)
	for tile: Node in _games_grid.get_children():
		_games_grid.remove_child(tile)
		tile.queue_free()
	_games_grid.columns = _columns
	var start: int = CollectionLayout.page_start(_page, _columns)
	var end: int = mini(start + CollectionLayout.page_size(_columns), _games.size())
	for index: int in range(start, end):
		_games_grid.add_child(_create_game_tile(_games[index]))
	_update_page_bar()
	if _games_grid.get_child_count() > 0:
		(_games_grid.get_child(0) as Button).grab_focus()


## Updates the page buttons and label, hiding the bar when one page is
## enough.
func _update_page_bar() -> void:
	var pages: int = CollectionLayout.page_count(_games.size(), _columns)
	_page_bar.visible = pages > 1
	_page_label.text = ConsoleText.page_label(_page + 1, pages)
	_previous_button.disabled = _page == 0
	_next_button.disabled = _page >= pages - 1


## Recomputes the column count from the scroll area width and, when it
## changes, rebuilds the current page keeping its first game in view.
func _update_columns() -> void:
	var first_visible: int = CollectionLayout.page_start(_page, _columns)
	var columns: int = CollectionLayout.columns_for_width(_scroll.size.x, TILE_SIZE.x, GRID_SEPARATION)
	if columns == _columns and _games_grid.get_child_count() > 0:
		return
	_columns = columns
	_show_page(first_visible / CollectionLayout.page_size(_columns))


## Reacts to window resizes.
func _on_scroll_resized() -> void:
	_update_columns()


## Shows the previous page.
func _on_previous_pressed() -> void:
	_show_page(_page - 1)


## Shows the next page.
func _on_next_pressed() -> void:
	_show_page(_page + 1)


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


## Closes the application on desktop. On the web the button stays hidden.
func _on_quit_pressed() -> void:
	ConsoleQuit.request_quit(get_tree())
