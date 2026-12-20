class_name BoardTheme
extends RefCounted
## Colors used to render the board and its pieces.

const LIGHT_SQUARE: Color = Color("#f0d9b5")
const DARK_SQUARE: Color = Color("#8b5a3c")
const FRAME: Color = Color("#3b2518")
const LABEL: Color = Color("#d8c8b0")
const SELECTED_SQUARE: Color = Color(1.0, 0.85, 0.2, 0.45)
const HOVER_SQUARE: Color = Color(0.3, 0.75, 1.0, 0.35)
const SELECTION_RING: Color = Color("#ffd23f")
const PIECE_OUTLINE: Color = Color(0.0, 0.0, 0.0, 0.55)
const PIECE_SHADOW: Color = Color(0.0, 0.0, 0.0, 0.3)
const PIECE_LABEL: Color = Color.WHITE
const BADGE_BACKGROUND: Color = Color("#1d1d1f")
const BADGE_TEXT: Color = Color.WHITE

const PIECE_COLORS: Array[Color] = [
	Color("#c0392b"),
	Color("#2471a3"),
	Color("#229954"),
	Color("#7d3c98"),
]


## Returns the fill color of [param piece_id], cycling through the palette.
static func piece_color(piece_id: int) -> Color:
	return PIECE_COLORS[posmod(piece_id - 1, PIECE_COLORS.size())]
