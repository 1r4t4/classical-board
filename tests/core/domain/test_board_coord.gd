extends GdUnitTestSuite
## Tests for [BoardCoord] geometry helpers.


## Corners and the center of the board are inside it.
func test_is_inside_accepts_board_squares() -> void:
	assert_bool(BoardCoord.is_inside(Vector2i(0, 0))).is_true()
	assert_bool(BoardCoord.is_inside(Vector2i(7, 7))).is_true()
	assert_bool(BoardCoord.is_inside(Vector2i(3, 4))).is_true()


## Coordinates past any edge are outside the board.
func test_is_inside_rejects_coordinates_off_the_board() -> void:
	assert_bool(BoardCoord.is_inside(Vector2i(-1, 0))).is_false()
	assert_bool(BoardCoord.is_inside(Vector2i(0, -1))).is_false()
	assert_bool(BoardCoord.is_inside(Vector2i(8, 0))).is_false()
	assert_bool(BoardCoord.is_inside(Vector2i(0, 8))).is_false()
	assert_bool(BoardCoord.is_inside(BoardCoord.NONE)).is_false()


## Square colors follow the checkers convention where a1 is dark.
func test_is_dark_follows_checkers_pattern() -> void:
	assert_bool(BoardCoord.is_dark(Vector2i(0, 0))).is_true()
	assert_bool(BoardCoord.is_dark(Vector2i(1, 0))).is_false()
	assert_bool(BoardCoord.is_dark(Vector2i(1, 1))).is_true()
	assert_bool(BoardCoord.is_dark(Vector2i(7, 7))).is_true()


## Notation maps columns to files and rows to ranks.
func test_to_notation_formats_squares() -> void:
	assert_str(BoardCoord.to_notation(Vector2i(0, 0))).is_equal("a1")
	assert_str(BoardCoord.to_notation(Vector2i(2, 4))).is_equal("c5")
	assert_str(BoardCoord.to_notation(Vector2i(7, 7))).is_equal("h8")


## Notation is empty for coordinates outside the board.
func test_to_notation_is_empty_outside_board() -> void:
	assert_str(BoardCoord.to_notation(Vector2i(8, 0))).is_empty()


## Step distance counts diagonal steps as one, like a king.
func test_step_distance_counts_king_steps() -> void:
	assert_int(BoardCoord.step_distance(Vector2i(3, 3), Vector2i(3, 3))).is_equal(0)
	assert_int(BoardCoord.step_distance(Vector2i(3, 3), Vector2i(4, 4))).is_equal(1)
	assert_int(BoardCoord.step_distance(Vector2i(3, 3), Vector2i(2, 3))).is_equal(1)
	assert_int(BoardCoord.step_distance(Vector2i(3, 3), Vector2i(5, 4))).is_equal(2)
	assert_int(BoardCoord.step_distance(Vector2i(0, 0), Vector2i(7, 7))).is_equal(7)


## The board lists all 64 unique squares.
func test_all_coords_lists_every_square_once() -> void:
	var coords: Array[Vector2i] = BoardCoord.all_coords()
	assert_int(coords.size()).is_equal(64)
	var unique_coords: Dictionary[Vector2i, bool] = {}
	for coord: Vector2i in coords:
		unique_coords[coord] = true
	assert_int(unique_coords.size()).is_equal(64)
