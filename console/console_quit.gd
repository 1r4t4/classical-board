class_name ConsoleQuit
extends RefCounted
## Decides whether the collection menu may close the application.
##
## Desktop builds can quit the process. A web build runs inside a browser
## tab, so quitting would stop the engine and freeze the page.


## Returns whether the current platform can close the application.
static func can_quit_application() -> bool:
	return not OS.has_feature("web")


## Closes the application on platforms that support quitting.
##
## Does nothing on the web, where the player closes the browser tab.
static func request_quit(tree: SceneTree) -> void:
	if not can_quit_application():
		return
	tree.quit()
