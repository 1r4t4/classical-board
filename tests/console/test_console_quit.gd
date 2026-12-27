extends GdUnitTestSuite
## Tests for the collection quit policy on desktop and web.


## Desktop builds can close the application.
func test_desktop_build_can_quit() -> void:
	assert_bool(OS.has_feature("web")).is_false()
	assert_bool(ConsoleQuit.can_quit_application()).is_true()


## The collection menu keeps Sair visible when the platform can quit.
func test_collection_menu_shows_quit_on_desktop() -> void:
	var menu: CollectionMenu = auto_free(
		load("res://console/collection_menu.tscn").instantiate()
	) as CollectionMenu
	add_child(menu)
	await get_tree().process_frame

	var quit_button: Button = menu.get_node("%QuitButton") as Button
	assert_bool(quit_button.visible).is_equal(ConsoleQuit.can_quit_application())
	assert_str(quit_button.text).is_equal(ConsoleText.QUIT_BUTTON)
