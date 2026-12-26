class_name PulaCelaSetup
extends RefCounted
## Initial Pula-Cela position and the goal quadrants.
##
## Dark starts with nine pieces filling a1-c3; light starts with nine pieces
## filling f6-h8. Each side tries to dominate the quadrant where the other
## side started. Dark pieces use ids 1 to 9, light pieces 10 to 18.

const PIECES_PER_SIDE: int = 9
const QUADRANT_SIZE: int = 3
const DARK_FIRST_ID: int = 1
const LIGHT_FIRST_ID: int = 10
const DIRECTIONS: Array[Vector2i] = [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0),
	Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
]


## Builds a new [BoardState] with the Pula-Cela starting position.
static func create_board() -> BoardState:
	var board: BoardState = BoardState.new()
	_place_side(board, Piece.Side.DARK, DARK_FIRST_ID, home_quadrant(Piece.Side.DARK))
	_place_side(board, Piece.Side.LIGHT, LIGHT_FIRST_ID, home_quadrant(Piece.Side.LIGHT))
	return board


## Returns the nine squares of the quadrant where [param side] starts.
static func home_quadrant(side: Piece.Side) -> Array[Vector2i]:
	var first: int = 0 if side == Piece.Side.DARK else BoardCoord.BOARD_SIZE - QUADRANT_SIZE
	var squares: Array[Vector2i] = []
	for row: int in range(first, first + QUADRANT_SIZE):
		for column: int in range(first, first + QUADRANT_SIZE):
			squares.append(Vector2i(column, row))
	return squares


## Returns the nine squares of the quadrant [param side] must dominate: the
## home quadrant of the opponent.
static func target_quadrant(side: Piece.Side) -> Array[Vector2i]:
	return home_quadrant(Piece.opposite_side(side))


## Returns the side of the piece at [param coord], or
## [constant Piece.Side.NONE] when the square is empty.
static func side_at(board: BoardState, coord: Vector2i) -> Piece.Side:
	var piece: Piece = board.get_piece(board.get_top_piece_id(coord))
	if piece == null:
		return Piece.Side.NONE
	return piece.side


## Places one piece of [param side] on each of [param coords], numbering
## them from [param first_id].
static func _place_side(board: BoardState, side: Piece.Side, first_id: int, coords: Array[Vector2i]) -> void:
	for index: int in coords.size():
		board.place_piece(Piece.new(first_id + index, side), coords[index])
