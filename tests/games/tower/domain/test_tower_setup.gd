extends GdUnitTestSuite
## Tests for the Tower starting position.

var _board: BoardState


## Builds the starting board before each test.
func before_test() -> void:
	_board = TowerSetup.create_board()


## Each side starts with twelve single-piece towers.
func test_each_side_has_twelve_towers() -> void:
	assert_int(_board.get_piece_ids().size()).is_equal(24)
	assert_int(TowerBoard.tower_coords(_board, Piece.Side.DARK).size()).is_equal(12)
	assert_int(TowerBoard.tower_coords(_board, Piece.Side.LIGHT).size()).is_equal(12)
	for coord: Vector2i in _board.get_occupied_coords():
		assert_int(_board.get_stack_height(coord)).is_equal(1)


## Dark fills b1 to g1 and b2 to g2.
func test_dark_starting_squares() -> void:
	assert_array(TowerBoard.tower_coords(_board, Piece.Side.DARK)).contains_exactly_in_any_order(_central_squares([0, 1]))


## Light fills b8 to g8 and b7 to g7.
func test_light_starting_squares() -> void:
	assert_array(TowerBoard.tower_coords(_board, Piece.Side.LIGHT)).contains_exactly_in_any_order(_central_squares([7, 6]))


## The a and h files of the starting rows are empty.
func test_corner_files_are_empty() -> void:
	for row: int in [0, 1, 6, 7]:
		assert_int(_board.get_stack_height(Vector2i(0, row))).is_equal(0)
		assert_int(_board.get_stack_height(Vector2i(7, row))).is_equal(0)


## Returns files b to g of each of [param rows].
func _central_squares(rows: Array[int]) -> Array[Vector2i]:
	var squares: Array[Vector2i] = []
	for row: int in rows:
		for column: int in range(1, 7):
			squares.append(Vector2i(column, row))
	return squares
