extends GdUnitTestSuite
## Tests for the Linux desktop launcher assets.


const DESKTOP_PATH: String = "res://linux/classical-board.desktop"
const ICON_PATH: String = "res://linux/classical-board.png"
const WRAPPER_PATH: String = "res://linux/classical-board.sh"
const INSTALLER_PATH: String = "res://scripts/install_linux_desktop.sh"


## The desktop entry uses the Portuguese window title and game categories.
func test_desktop_file_describes_the_game() -> void:
	var contents: String = FileAccess.get_file_as_string(DESKTOP_PATH)

	assert_str(contents).contains("Type=Application")
	assert_str(contents).contains("Name=Tabuleiro clássico")
	assert_str(contents).contains("Categories=Game;BoardGame;")
	assert_str(contents).contains("StartupWMClass=Classical Board")
	assert_str(contents).contains("StartupNotify=false")
	assert_str(contents).contains("Exec=@EXEC@")
	assert_str(contents).contains("Icon=@ICON@")


## The Linux package launches the game binary directly.
func test_linux_launcher_wrapper_is_absent() -> void:
	assert_bool(FileAccess.file_exists(WRAPPER_PATH)).is_false()


## The installer replaces the desktop entry so GNOME reloads Exec changes.
func test_linux_installer_replaces_the_desktop_file() -> void:
	var contents: String = FileAccess.get_file_as_string(INSTALLER_PATH)

	assert_str(contents).contains("write_desktop_file")
	assert_str(contents).contains("mv -f")
	assert_str(contents).contains("classical-board.x86_64")
	assert_str(contents).contains("tabuleiro-classico-app.desktop")


## The launcher icon is a PNG the Ubuntu menu can display.
func test_desktop_icon_png_exists() -> void:
	assert_bool(FileAccess.file_exists(ICON_PATH)).is_true()
	var image: Image = Image.new()
	var load_error: Error = image.load(ICON_PATH)
	assert_int(load_error).is_equal(OK)
	assert_int(image.get_width()).is_equal(256)
	assert_int(image.get_height()).is_equal(256)
