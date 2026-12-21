class_name TowerSetup
extends RefCounted
## Initial Tower position: twelve pieces per side.
##
## Each side fills the six central squares (files b to g) of its first and
## second rows. Dark pieces use ids 1 to 12 and sit at the bottom; light
## pieces use ids 13 to 24 at the top.

const PIECES_PER_SIDE: int = 12
const FIRST_FILE: int = 1
const LAST_FILE: int = 6
const DARK_ROWS: Array[int] = [0, 1]
const LIGHT_ROWS: Array[int] = [7, 6]
const LIGHT_FIRST_ID: int = 13


## Builds a new [BoardState] with the Tower starting position.
static func create_board() -> BoardState:
	var board: BoardState = BoardState.new()
	_place_side(board, Piece.Side.DARK, 1, starting_coords(Piece.Side.DARK))
	_place_side(board, Piece.Side.LIGHT, LIGHT_FIRST_ID, starting_coords(Piece.Side.LIGHT))
	return board


## Returns the twelve starting squares of [param side]: files b to g of its
## first row, then of its second row.
static func starting_coords(side: Piece.Side) -> Array[Vector2i]:
	var rows: Array[int] = DARK_ROWS if side == Piece.Side.DARK else LIGHT_ROWS
	var coords: Array[Vector2i] = []
	for row: int in rows:
		for column: int in range(FIRST_FILE, LAST_FILE + 1):
			coords.append(Vector2i(column, row))
	return coords


## Places one piece of [param side] on each of [param coords], numbering
## them from [param first_id].
static func _place_side(board: BoardState, side: Piece.Side, first_id: int, coords: Array[Vector2i]) -> void:
	for index: int in coords.size():
		board.place_piece(Piece.new(first_id + index, side), coords[index])
