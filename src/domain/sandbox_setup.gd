class_name SandboxSetup
extends RefCounted
## Initial position for the free-movement simulator: four pieces on the dark
## squares of the first row (a1, c1, e1, g1).

const PIECE_COUNT: int = 4
const STARTING_ROW: int = 0


## Builds a new [BoardState] with the simulator's starting position.
static func create_board() -> BoardState:
	var board: BoardState = BoardState.new()
	var starting_squares: Array[Vector2i] = starting_coords()
	for index: int in PIECE_COUNT:
		board.place_piece(Piece.new(index + 1), starting_squares[index])
	return board


## Returns the starting squares in piece id order.
static func starting_coords() -> Array[Vector2i]:
	var coords: Array[Vector2i] = []
	for column: int in BoardCoord.BOARD_SIZE:
		var coord: Vector2i = Vector2i(column, STARTING_ROW)
		if BoardCoord.is_dark(coord):
			coords.append(coord)
	return coords
