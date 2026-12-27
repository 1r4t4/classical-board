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
