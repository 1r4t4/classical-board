extends GdUnitTestSuite
## Tests for the Tower starting position.

var _board: BoardState


## Builds the starting board before each test.
func before_test() -> void:
	_board = TowerSetup.create_board()


## Each side starts with ten single-piece towers.
func test_each_side_has_ten_towers() -> void:
	assert_int(_board.get_piece_ids().size()).is_equal(20)
	assert_int(TowerBoard.tower_coords(_board, Piece.Side.DARK).size()).is_equal(10)
	assert_int(TowerBoard.tower_coords(_board, Piece.Side.LIGHT).size()).is_equal(10)
	for coord: Vector2i in _board.get_occupied_coords():
		assert_int(_board.get_stack_height(coord)).is_equal(1)


## Dark fills a1, c1, e1, g1 and b2 to g2.
func test_dark_starting_squares() -> void:
	var expected: Array[Vector2i] = [
		Vector2i(0, 0), Vector2i(2, 0), Vector2i(4, 0), Vector2i(6, 0),
		Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1), Vector2i(5, 1), Vector2i(6, 1),
	]
	assert_array(TowerBoard.tower_coords(_board, Piece.Side.DARK)).contains_exactly_in_any_order(expected)


## Light fills b8, d8, f8, h8 and b7 to g7.
func test_light_starting_squares() -> void:
	var expected: Array[Vector2i] = [
		Vector2i(1, 7), Vector2i(3, 7), Vector2i(5, 7), Vector2i(7, 7),
		Vector2i(1, 6), Vector2i(2, 6), Vector2i(3, 6), Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6),
	]
	assert_array(TowerBoard.tower_coords(_board, Piece.Side.LIGHT)).contains_exactly_in_any_order(expected)


## The ends of each second row start empty.
func test_second_row_ends_are_empty() -> void:
	for coord: Vector2i in [Vector2i(0, 1), Vector2i(7, 1), Vector2i(0, 6), Vector2i(7, 6)]:
		assert_int(_board.get_stack_height(coord)).is_equal(0)


## First-row pieces stand on dark squares.
func test_first_row_pieces_are_on_dark_squares() -> void:
	for coord: Vector2i in _board.get_occupied_coords():
		if coord.y == TowerSetup.DARK_FIRST_ROW or coord.y == TowerSetup.LIGHT_FIRST_ROW:
			assert_bool(BoardCoord.is_dark(coord)).is_true()
