extends RefCounted
## Builds custom Pula-Cela boards for tests.

const DARK: Piece.Side = Piece.Side.DARK
const LIGHT: Piece.Side = Piece.Side.LIGHT


## Builds a board with one piece per entry of [param pieces], which maps
## each square to the side of its piece. Piece ids are assigned in order.
static func build(pieces: Dictionary) -> BoardState:
	var board: BoardState = BoardState.new()
	var next_id: int = 1
	for coord: Vector2i in pieces:
		board.place_piece(Piece.new(next_id, pieces[coord]), coord)
		next_id += 1
	return board


## Returns a board-building callable for [param pieces], usable as a
## [PulaCelaMatch] board factory.
static func factory(pieces: Dictionary) -> Callable:
	return func() -> BoardState: return build(pieces)


## Returns [param pieces] plus one piece of [param side] on every square of
## [param squares] that has no piece yet.
static func with_fill(pieces: Dictionary, squares: Array[Vector2i], side: Piece.Side) -> Dictionary:
	var filled: Dictionary = pieces.duplicate()
	for coord: Vector2i in squares:
		if not filled.has(coord):
			filled[coord] = side
	return filled
