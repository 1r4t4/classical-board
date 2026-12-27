class_name GameDescriptor
extends RefCounted
## Metadata of an installed game, read from its manifest file.
##
## Every game folder carries a [code]game.cfg[/code] manifest, so the console
## can list and launch games without knowing anything about their code:
## [codeblock]
## [game]
## name="Torre Maluca"
## entry_scene="presentation/tower_menu.tscn"
## icon="icon.svg"
## order=10
## [/codeblock]
## Paths inside the manifest are relative to the game folder.

const MANIFEST_FILE: String = "game.cfg"
const SECTION: String = "game"

var id: String:
	get:
		return _id

var display_name: String:
	get:
		return _display_name

var entry_scene: String:
	get:
		return _entry_scene

var icon_path: String:
	get:
		return _icon_path

var order: int:
	get:
		return _order

var _id: String
var _display_name: String
var _entry_scene: String
var _icon_path: String
var _order: int


## Creates a descriptor; use [method load_from_folder] instead.
func _init(game_id: String, name: String, scene_path: String, game_icon_path: String, sort_order: int) -> void:
	_id = game_id
	_display_name = name
	_entry_scene = scene_path
	_icon_path = game_icon_path
	_order = sort_order


## Reads the manifest inside [param game_folder] (e.g.
## [code]res://games/tower[/code]). Returns [code]null[/code] when the
## manifest is missing, unreadable, lacks a name or entry scene, or points
## to a scene that does not exist.
static func load_from_folder(game_folder: String) -> GameDescriptor:
	var folder: String = game_folder.trim_suffix("/")
	var manifest_path: String = folder.path_join(MANIFEST_FILE)
	if not FileAccess.file_exists(manifest_path):
		return null
	var config: ConfigFile = ConfigFile.new()
	if config.load(manifest_path) != OK:
		push_warning("Game manifest could not be read: %s" % manifest_path)
		return null
	var display_name: String = str(config.get_value(SECTION, "name", ""))
	var entry_scene: String = str(config.get_value(SECTION, "entry_scene", ""))
	if display_name.is_empty() or entry_scene.is_empty():
		push_warning("Game manifest needs 'name' and 'entry_scene': %s" % manifest_path)
		return null
	var scene_path: String = folder.path_join(entry_scene)
	if not ResourceLoader.exists(scene_path):
		push_warning("Game entry scene not found: %s" % scene_path)
		return null
	var icon_file: String = str(config.get_value(SECTION, "icon", ""))
	var icon_path: String = folder.path_join(icon_file) if not icon_file.is_empty() else ""
	var sort_order: int = int(config.get_value(SECTION, "order", 0))
	return GameDescriptor.new(folder.get_file(), display_name, scene_path, icon_path, sort_order)


## Loads the icon texture, or returns [code]null[/code] when the game has
## no icon or it cannot be loaded.
func load_icon() -> Texture2D:
	if _icon_path.is_empty() or not ResourceLoader.exists(_icon_path):
		return null
	return load(_icon_path) as Texture2D
