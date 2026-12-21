class_name BoardTheme
extends RefCounted
## Colors used to render the board and its pieces.

const LIGHT_SQUARE: Color = Color("#f0d9b5")
const DARK_SQUARE: Color = Color("#8b5a3c")
const FRAME: Color = Color("#3b2518")
const EDGE_HIGHLIGHT: Color = Color("#ffd23f")
const LABEL: Color = Color("#d8c8b0")
const SELECTED_SQUARE: Color = Color(1.0, 0.85, 0.2, 0.45)
const HOVER_SQUARE: Color = Color(0.3, 0.75, 1.0, 0.35)
const PATH_SQUARE: Color = Color(0.3, 0.75, 1.0, 0.3)
const PATH_MARKER_BACKGROUND: Color = Color("#1565c0")
const PATH_MARKER_TEXT: Color = Color.WHITE
const SELECTION_RING: Color = Color("#ffd23f")
const PIECE_OUTLINE: Color = Color(0.0, 0.0, 0.0, 0.55)
const PIECE_SHADOW: Color = Color(0.0, 0.0, 0.0, 0.3)
const PIECE_LABEL: Color = Color.WHITE
const BADGE_BACKGROUND: Color = Color("#1d1d1f")
const BADGE_TEXT: Color = Color.WHITE
const DARK_SIDE_PIECE: Color = Color("#262626")
const LIGHT_SIDE_PIECE: Color = Color("#f7f3ea")

const PIECE_COLORS: Array[Color] = [
	Color("#c0392b"),
	Color("#2471a3"),
	Color("#229954"),
	Color("#7d3c98"),
]


## Returns the fill color of [param piece_id], cycling through the palette.
static func piece_color(piece_id: int) -> Color:
	return PIECE_COLORS[posmod(piece_id - 1, PIECE_COLORS.size())]


## Returns the fill color for a piece: the side color when
## [param piece_side] is set, otherwise the palette color of
## [param piece_id].
static func piece_fill(piece_id: int, piece_side: Piece.Side) -> Color:
	match piece_side:
		Piece.Side.DARK:
			return DARK_SIDE_PIECE
		Piece.Side.LIGHT:
			return LIGHT_SIDE_PIECE
	return piece_color(piece_id)
