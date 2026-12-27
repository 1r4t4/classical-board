extends GdUnitTestSuite
## Tests for project-level metadata exposed through ProjectSettings.


## The public project version is the 1.0.0 starting release.
func test_project_version_is_starting_release() -> void:
	var version: String = str(ProjectSettings.get_setting("application/config/version", ""))

	assert_str(version).is_equal("1.0.0")


## Brazilian Portuguese is the locale fallback for player-facing text.
func test_locale_fallback_is_brazilian_portuguese() -> void:
	var fallback: String = str(ProjectSettings.get_setting("internationalization/locale/fallback", ""))

	assert_str(fallback).is_equal("pt_BR")


## The project name stays unchanged for exports and user data folders.
func test_project_name_stays_classical_board() -> void:
	var project_name: String = str(ProjectSettings.get_setting("application/config/name", ""))

	assert_str(project_name).is_equal("Classical Board")


## The native window title is the Portuguese player-facing name.
func test_window_title_is_portuguese() -> void:
	assert_str(ConsoleText.WINDOW_TITLE).is_equal("O tabuleiro clássico")


## The project icon is the custom board figure, not the engine default.
func test_project_icon_points_to_custom_svg() -> void:
	var icon_path: String = str(ProjectSettings.get_setting("application/config/icon", ""))

	assert_str(icon_path).is_equal("res://icon.svg")
	assert_bool(FileAccess.file_exists(icon_path)).is_true()
	assert_bool(ResourceLoader.exists(icon_path)).is_true()

