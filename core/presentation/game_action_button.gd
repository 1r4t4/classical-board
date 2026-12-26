class_name GameActionButton
extends Button
## Button for a direct in-game action, such as ending a jump sequence.
##
## It stands out from menu buttons: light gray background, dark gray text,
## and a slightly larger size. Attach this script to a [Button] in a scene.

const MIN_SIZE: Vector2 = Vector2(150, 58)
const FONT_SIZE: int = 20
const BACKGROUND: Color = Color("#d6d6d6")
const BACKGROUND_HOVER: Color = Color("#e6e6e6")
const BACKGROUND_PRESSED: Color = Color("#bdbdbd")
const TEXT_COLOR: Color = Color("#2b2b2b")
const CORNER_RADIUS: int = 8


## Applies the action look once the button enters the scene.
func _ready() -> void:
	custom_minimum_size = MIN_SIZE
	add_theme_font_size_override("font_size", FONT_SIZE)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		add_theme_color_override(state, TEXT_COLOR)
	add_theme_stylebox_override("normal", _make_style(BACKGROUND))
	add_theme_stylebox_override("hover", _make_style(BACKGROUND_HOVER))
	add_theme_stylebox_override("pressed", _make_style(BACKGROUND_PRESSED))
	add_theme_stylebox_override("hover_pressed", _make_style(BACKGROUND_PRESSED))
	add_theme_stylebox_override("focus", _make_style(Color(0.0, 0.0, 0.0, 0.0)))


## Returns a rounded style box filled with [param color].
func _make_style(color: Color) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(CORNER_RADIUS)
	style.set_content_margin_all(8.0)
	return style
