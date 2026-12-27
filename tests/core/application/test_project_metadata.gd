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


## Windows uses a native ICO so the executable and taskbar show the board figure.
func test_windows_native_icon_points_to_board_ico() -> void:
	var icon_path: String = str(ProjectSettings.get_setting("application/config/windows_native_icon", ""))

	assert_str(icon_path).is_equal("res://icon.ico")
	assert_bool(FileAccess.file_exists(icon_path)).is_true()


## The Windows ICO includes every size required to replace the engine default icon.
func test_windows_ico_contains_required_sizes() -> void:
	var icon_file: FileAccess = FileAccess.open("res://icon.ico", FileAccess.READ)
	assert_object(icon_file).is_not_null()
	assert_int(icon_file.get_16()).is_equal(0)
	assert_int(icon_file.get_16()).is_equal(1)
	var image_count: int = icon_file.get_16()
	assert_int(image_count).is_equal(6)

	var found_sizes: Array[int] = []
	for _index: int in image_count:
		var width: int = icon_file.get_8()
		var height: int = icon_file.get_8()
		icon_file.get_buffer(14)
		if width == 0:
			width = 256
		if height == 0:
			height = 256
		assert_int(width).is_equal(height)
		found_sizes.append(width)

	found_sizes.sort()
	assert_array(found_sizes).is_equal([16, 32, 48, 64, 128, 256])

