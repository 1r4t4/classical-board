extends GdUnitTestSuite
## Tests for [GameDescriptor] and [GameCatalog] game discovery.

const FIXTURES_ROOT: String = "res://tests/fixtures/games"


## Every bundled game folder has a valid manifest and is discovered.
func test_discovers_bundled_games() -> void:
	var ids: Array[String] = []
	for game: GameDescriptor in GameCatalog.discover(ConsoleScenes.BUNDLED_GAMES):
		ids.append(game.id)
	assert_array(ids).contains(["tower", "pula_cela", "simulator"])


## Bundled games come back sorted by their manifest order.
func test_bundled_games_are_sorted_by_order() -> void:
	var games: Array[GameDescriptor] = GameCatalog.discover(ConsoleScenes.BUNDLED_GAMES)
	for index: int in range(1, games.size()):
		assert_int(games[index - 1].order).is_less_equal(games[index].order)


## The Tower manifest resolves name, scene and icon.
func test_tower_descriptor_fields() -> void:
	var tower: GameDescriptor = GameDescriptor.load_from_folder("res://games/tower")

	assert_str(tower.id).is_equal("tower")
	assert_str(tower.display_name).is_equal("Torre Maluca")
	assert_str(tower.entry_scene).is_equal("res://games/tower/presentation/tower_menu.tscn")
	assert_object(tower.load_icon()).is_not_null()


## Every discovered game has a loadable icon.
func test_every_bundled_game_has_an_icon() -> void:
	for game: GameDescriptor in GameCatalog.discover(ConsoleScenes.BUNDLED_GAMES):
		assert_object(game.load_icon()).override_failure_message("Missing icon for %s" % game.id).is_not_null()


## Folders without a manifest, or with a manifest pointing to a missing
## scene, are skipped; valid ones are sorted by order.
func test_fixture_catalog_skips_invalid_games_and_sorts() -> void:
	var ids: Array[String] = []
	for game: GameDescriptor in GameCatalog.discover(FIXTURES_ROOT):
		ids.append(game.id)

	assert_array(ids).contains_exactly(["game_b", "game_a"])


## A folder without a manifest yields no descriptor.
func test_folder_without_manifest_is_rejected() -> void:
	assert_object(GameDescriptor.load_from_folder(FIXTURES_ROOT.path_join("no_manifest"))).is_null()


## A manifest whose entry scene does not exist yields no descriptor.
func test_manifest_with_missing_scene_is_rejected() -> void:
	assert_object(GameDescriptor.load_from_folder(FIXTURES_ROOT.path_join("broken_scene"))).is_null()


## A missing games folder yields an empty catalog.
func test_missing_root_yields_empty_catalog() -> void:
	assert_array(GameCatalog.discover("res://tests/fixtures/does_not_exist")).is_empty()
