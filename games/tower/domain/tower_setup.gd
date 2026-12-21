class_name TowerSetup
extends RefCounted
## Initial Tower position: ten pieces per side.
##
## Each side has four pieces on the dark squares of its first row and six on
## the middle squares (files b to g) of its second row. Dark pieces use ids
## 1 to 10 and sit at the bottom; light pieces use ids 11 to 20 at the top.

const PIECES_PER_SIDE: int = 10
const FIRST_SECOND_ROW_FILE: int = 1
const LAST_SECOND_ROW_FILE: int = 6
const DARK_FIRST_ROW: int = 0
const DARK_SECOND_ROW: int = 1
const LIGHT_FIRST_ROW: int = 7
const LIGHT_SECOND_ROW: int = 6
const LIGHT_FIRST_ID: int = 11


## Builds a new [BoardState] with the Tower starting position.
static func create_board() -> BoardState:
	var board: BoardState = BoardState.new()
	_place_side(board, Piece.Side.DARK, 1, starting_coords(Piece.Side.DARK))
	_place_side(board, Piece.Side.LIGHT, LIGHT_FIRST_ID, starting_coords(Piece.Side.LIGHT))
	return board


## Returns the ten starting squares of [param side]: first-row dark squares
## followed by the middle of the second row.
static func starting_coords(side: Piece.Side) -> Array[Vector2i]:
	var first_row: int = DARK_FIRST_ROW if side == Piece.Side.DARK else LIGHT_FIRST_ROW
	var second_row: int = DARK_SECOND_ROW if side == Piece.Side.DARK else LIGHT_SECOND_ROW
	var coords: Array[Vector2i] = []
	for column: int in BoardCoord.BOARD_SIZE:
		var coord: Vector2i = Vector2i(column, first_row)
		if BoardCoord.is_dark(coord):
			coords.append(coord)
	for column: int in range(FIRST_SECOND_ROW_FILE, LAST_SECOND_ROW_FILE + 1):
		coords.append(Vector2i(column, second_row))
	return coords


## Places one piece of [param side] on each of [param coords], numbering
## them from [param first_id].
static func _place_side(board: BoardState, side: Piece.Side, first_id: int, coords: Array[Vector2i]) -> void:
	for index: int in coords.size():
		board.place_piece(Piece.new(first_id + index, side), coords[index])
