extends Node
## Sets the native window title and icon without changing the project name.
##
## The project name stays [code]Classical Board[/code] for exports and data
## folders. Only the visible window chrome uses the Portuguese title.


const ICON_PATH: String = "res://icon.svg"


## Applies the window title and icon as soon as the main window exists.
func _ready() -> void:
	get_window().title = ConsoleText.WINDOW_TITLE
	DisplayServer.window_set_title(ConsoleText.WINDOW_TITLE)
	_apply_window_icon()


## Loads the project icon and applies it to the native window.
func _apply_window_icon() -> void:
	var texture: Texture2D = load(ICON_PATH) as Texture2D
	if texture == null:
		return
	var image: Image = texture.get_image()
	if image == null:
		return
	DisplayServer.set_icon(image)
