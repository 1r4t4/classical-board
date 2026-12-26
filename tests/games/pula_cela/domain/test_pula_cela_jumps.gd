extends GdUnitTestSuite
## Tests for [PulaCelaJumps] step and jump geometry.

const Boards: GDScript = preload("res://tests/games/pula_cela/pula_cela_test_boards.gd")
const DARK: Piece.Side = Piece.Side.DARK
const LIGHT: Piece.Side = Piece.Side.LIGHT


## A lone piece can step to all eight neighbours.
func test_steps_to_every_empty_neighbour() -> void:
	var board: BoardState = Boards.build({Vector2i(3, 3): DARK})
	assert_array(PulaCelaJumps.step_destinations(board, Vector2i(3, 3))).has_size(8)


## Steps off the board or onto occupied squares are not offered.
func test_steps_exclude_occupied_and_off_board() -> void:
	var board: BoardState = Boards.build({Vector2i(0, 0): DARK, Vector2i(1, 0): LIGHT})
	var steps: Array[Vector2i] = PulaCelaJumps.step_destinations(board, Vector2i(0, 0))

	assert_array(steps).contains_exactly_in_any_order([Vector2i(0, 1), Vector2i(1, 1)])


## A piece can jump over an adjacent piece of either side onto an empty
## square.
func test_jumps_over_any_piece() -> void:
	var board: BoardState = Boards.build({Vector2i(3, 3): DARK, Vector2i(4, 3): LIGHT, Vector2i(3, 4): DARK})

	var jumps: Array[Vector2i] = PulaCelaJumps.jump_destinations(board, Vector2i(3, 3))

	assert_array(jumps).contains_exactly_in_any_order([Vector2i(5, 3), Vector2i(3, 5)])


## Continuing a jump sequence excludes jumping back to the previous square.
func test_continuation_excludes_going_back() -> void:
	var board: BoardState = Boards.build({Vector2i(3, 3): DARK, Vector2i(2, 3): LIGHT, Vector2i(3, 4): LIGHT})

	var jumps: Array[Vector2i] = PulaCelaJumps.continuation_destinations(board, Vector2i(3, 3), Vector2i(1, 3))

	assert_array(jumps).contains_exactly([Vector2i(3, 5)])


## A jump is blocked when the landing square is occupied or off the board.
func test_blocked_jumps() -> void:
	var landing_taken: BoardState = Boards.build({Vector2i(3, 3): DARK, Vector2i(4, 3): LIGHT, Vector2i(5, 3): DARK})
	var off_board: BoardState = Boards.build({Vector2i(6, 3): DARK, Vector2i(7, 3): LIGHT})

	assert_array(PulaCelaJumps.jump_destinations(landing_taken, Vector2i(3, 3))).is_empty()
	assert_array(PulaCelaJumps.jump_destinations(off_board, Vector2i(6, 3))).is_empty()


## No jump is possible over an empty neighbour.
func test_no_jump_without_adjacent_piece() -> void:
	var board: BoardState = Boards.build({Vector2i(3, 3): DARK, Vector2i(5, 3): LIGHT})
	assert_bool(PulaCelaJumps.has_jump(board, Vector2i(3, 3))).is_false()
