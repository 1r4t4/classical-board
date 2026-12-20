extends GdUnitTestSuite
## Tests for the simulator's initial position.


## The initial board has exactly four pieces with ids 1 to 4.
func test_creates_four_pieces() -> void:
	var board: BoardState = SandboxSetup.create_board()
	assert_array(board.get_piece_ids()).contains_exactly([1, 2, 3, 4])


## Pieces start on the dark squares of the first row, one per square.
func test_pieces_start_on_first_row_dark_squares() -> void:
	var board: BoardState = SandboxSetup.create_board()
	var expected_squares: Array[Vector2i] = [Vector2i(0, 0), Vector2i(2, 0), Vector2i(4, 0), Vector2i(6, 0)]
	for index: int in expected_squares.size():
		var coord: Vector2i = expected_squares[index]
		assert_that(board.get_piece_position(index + 1)).is_equal(coord)
		assert_bool(BoardCoord.is_dark(coord)).is_true()
		assert_int(board.get_stack_height(coord)).is_equal(1)


## Each call builds an independent board.
func test_each_board_is_independent() -> void:
	var first_board: BoardState = SandboxSetup.create_board()
	var second_board: BoardState = SandboxSetup.create_board()

	first_board.relocate_piece(1, Vector2i(7, 7))

	assert_that(second_board.get_piece_position(1)).is_equal(Vector2i(0, 0))
