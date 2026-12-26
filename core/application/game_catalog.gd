class_name GameCatalog
extends RefCounted
## Finds the games installed in a games folder.
##
## Each subfolder with a valid manifest is one game. The folder to scan is a
## parameter, so the same code can list the bundled games
## ([code]res://games[/code]) today and a folder of downloaded games later.


## Returns the descriptors of every valid game directly inside
## [param games_root], sorted by manifest order and then by name. Folders
## without a valid manifest are skipped.
static func discover(games_root: String) -> Array[GameDescriptor]:
	var games: Array[GameDescriptor] = []
	var directory: DirAccess = DirAccess.open(games_root)
	if directory == null:
		push_warning("Games folder not found: %s" % games_root)
		return games
	for folder_name: String in directory.get_directories():
		if folder_name.begins_with("."):
			continue
		var descriptor: GameDescriptor = GameDescriptor.load_from_folder(games_root.path_join(folder_name))
		if descriptor != null:
			games.append(descriptor)
	games.sort_custom(_comes_before)
	return games


## Sorts by ascending order, then by name.
static func _comes_before(first: GameDescriptor, second: GameDescriptor) -> bool:
	if first.order != second.order:
		return first.order < second.order
	return first.display_name.naturalnocasecmp_to(second.display_name) < 0
