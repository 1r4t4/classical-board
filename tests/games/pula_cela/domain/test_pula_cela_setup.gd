extends GdUnitTestSuite
## Tests for the Pula-Cela starting position and quadrants.

var _board: BoardState


## Builds the starting board before each test.
func before_test() -> void:
	_board = PulaCelaSetup.create_board()


## Each side starts with nine single pieces.
func test_each_side_has_nine_pieces() -> void:
	assert_int(_board.get_piece_ids().size()).is_equal(18)
	for coord: Vector2i in _board.get_occupied_coords():
		assert_int(_board.get_stack_height(coord)).is_equal(1)


## Dark fills a1-c3 and light fills f6-h8.
func test_starting_quadrants() -> void:
	for coord: Vector2i in PulaCelaSetup.home_quadrant(Piece.Side.DARK):
		assert_int(PulaCelaSetup.side_at(_board, coord)).is_equal(Piece.Side.DARK)
	for coord: Vector2i in PulaCelaSetup.home_quadrant(Piece.Side.LIGHT):
		assert_int(PulaCelaSetup.side_at(_board, coord)).is_equal(Piece.Side.LIGHT)
	assert_array(PulaCelaSetup.home_quadrant(Piece.Side.DARK)).contains([Vector2i(0, 0), Vector2i(2, 2)])
	assert_array(PulaCelaSetup.home_quadrant(Piece.Side.LIGHT)).contains([Vector2i(5, 5), Vector2i(7, 7)])
	assert_int(_board.get_occupied_coords().size()).is_equal(18)


## Each side targets the quadrant where the other side started.
func test_target_is_opponent_home() -> void:
	assert_array(PulaCelaSetup.target_quadrant(Piece.Side.DARK)).contains_exactly(PulaCelaSetup.home_quadrant(Piece.Side.LIGHT))
	assert_array(PulaCelaSetup.target_quadrant(Piece.Side.LIGHT)).contains_exactly(PulaCelaSetup.home_quadrant(Piece.Side.DARK))
