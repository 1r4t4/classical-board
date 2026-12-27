extends GdUnitTestSuite
## Tests for the Linux, Windows and Web export presets.


const PRESETS_PATH: String = "res://export_presets.cfg"


## The project ships export presets for the first public desktop and web builds.
func test_desktop_and_web_presets_exist() -> void:
	var presets: ConfigFile = _load_presets()

	assert_str(str(presets.get_value("preset.0", "name"))).is_equal("Linux")
	assert_str(str(presets.get_value("preset.0", "platform"))).is_equal("Linux")
	assert_str(str(presets.get_value("preset.1", "name"))).is_equal("Windows")
	assert_str(str(presets.get_value("preset.1", "platform"))).is_equal("Windows Desktop")
	assert_str(str(presets.get_value("preset.2", "name"))).is_equal("Web")
	assert_str(str(presets.get_value("preset.2", "platform"))).is_equal("Web")


## Desktop builds embed the pack so each archive can ship a single executable.
func test_desktop_presets_embed_the_pack() -> void:
	var presets: ConfigFile = _load_presets()

	assert_bool(bool(presets.get_value("preset.0.options", "binary_format/embed_pck"))).is_true()
	assert_bool(bool(presets.get_value("preset.1.options", "binary_format/embed_pck"))).is_true()


## The web build stays single-threaded so it can run on GitHub Pages.
func test_web_preset_disables_thread_support() -> void:
	var presets: ConfigFile = _load_presets()

	assert_bool(bool(presets.get_value("preset.2.options", "variant/thread_support"))).is_false()
	assert_str(str(presets.get_value("preset.2", "export_path"))).is_equal("build/web/index.html")


## Web export requires ETC2/ASTC texture imports to be enabled.
func test_etc2_astc_import_is_enabled_for_web() -> void:
	var enabled: bool = bool(
		ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc", false)
	)

	assert_bool(enabled).is_true()
	assert_bool(bool(_load_presets().get_value("preset.2.options", "vram_texture_compression/for_mobile"))).is_true()


## Export presets leave tests, reports and local tooling out of the packages.
func test_presets_exclude_development_folders() -> void:
	var presets: ConfigFile = _load_presets()

	for preset_index: int in [0, 1, 2]:
		var exclude_filter: String = str(presets.get_value("preset.%d" % preset_index, "exclude_filter"))
		assert_str(exclude_filter).contains("tests/*")
		assert_str(exclude_filter).contains("addons/*")
		assert_str(exclude_filter).contains("scripts/*")


## The Windows executable embeds the board ICO instead of the engine default icon.
func test_windows_preset_uses_the_board_icon() -> void:
	var presets: ConfigFile = _load_presets()

	assert_bool(bool(presets.get_value("preset.1.options", "application/modify_resources"))).is_true()
	assert_str(str(presets.get_value("preset.1.options", "application/icon"))).is_equal("res://icon.ico")
	assert_bool(FileAccess.file_exists("res://icon.ico")).is_true()


## Game manifests are not Godot resources, so every preset must pack *.cfg files.
func test_presets_include_game_manifests() -> void:
	var presets: ConfigFile = _load_presets()

	for preset_index: int in [0, 1, 2]:
		var include_filter: String = str(presets.get_value("preset.%d" % preset_index, "include_filter"))
		assert_str(include_filter).contains("*.cfg")


## Loads [code]export_presets.cfg[/code] or fails the current test.
func _load_presets() -> ConfigFile:
	var presets: ConfigFile = ConfigFile.new()
	var load_error: Error = presets.load(PRESETS_PATH)
	assert_int(load_error).is_equal(OK)
	return presets
