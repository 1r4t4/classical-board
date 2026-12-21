extends RefCounted
## Builds custom Tower boards for tests.

const DARK: Piece.Side = Piece.Side.DARK
const LIGHT: Piece.Side = Piece.Side.LIGHT


## Builds a board from [param stacks], which maps each square to the sides
## of its pieces from bottom to top. Piece ids are assigned in order.
static func build(stacks: Dictionary) -> BoardState:
	var board: BoardState = BoardState.new()
	var next_id: int = 1
	for coord: Vector2i in stacks:
		var sides: Array = stacks[coord]
		for side: Piece.Side in sides:
			board.place_piece(Piece.new(next_id, side), coord)
			next_id += 1
	return board


## Returns a board-building callable for [param stacks], usable as a
## [TowerMatch] board factory.
static func factory(stacks: Dictionary) -> Callable:
	return func() -> BoardState: return build(stacks)


## Returns a move of the whole tower at [param origin] on [param board].
static func tower_move(board: BoardState, origin: Vector2i, destination: Vector2i) -> Move:
	return Move.new(board.get_stack_at(origin), origin, destination)
