extends GdUnitTestSuite
## Tests for [BoardLayout] pixel and coordinate mapping.

const AREA_SIZE: Vector2 = Vector2(1000.0, 800.0)

var _layout: BoardLayout


## Builds a layout for a landscape area before each test.
func before_test() -> void:
	_layout = BoardLayout.new(AREA_SIZE)


## The board is a square that fits the shortest side minus the label margin.
func test_board_fits_shortest_side() -> void:
	var expected_square: float = floorf((800.0 - 2.0 * 800.0 * BoardLayout.LABEL_MARGIN_RATIO) / 8.0)

	assert_float(_layout.square_size).is_equal(expected_square)
	assert_that(_layout.board_rect.size).is_equal(Vector2(expected_square, expected_square) * 8.0)


## The board is centered in the drawing area.
func test_board_is_centered() -> void:
	assert_float(_layout.board_rect.get_center().x).is_equal_approx(AREA_SIZE.x / 2.0, 1.0)
	assert_float(_layout.board_rect.get_center().y).is_equal_approx(AREA_SIZE.y / 2.0, 1.0)


## Row 0 is drawn at the bottom and row 7 at the top.
func test_row_zero_is_at_the_bottom() -> void:
	var bottom_left: Rect2 = _layout.square_rect(Vector2i(0, 0))
	var top_left: Rect2 = _layout.square_rect(Vector2i(0, 7))

	assert_float(bottom_left.end.y).is_equal_approx(_layout.board_rect.end.y, 0.001)
	assert_float(top_left.position.y).is_equal_approx(_layout.board_rect.position.y, 0.001)


## The center of every square maps back to its coordinate.
func test_coord_at_square_center_round_trips() -> void:
	for coord: Vector2i in BoardCoord.all_coords():
		var center: Vector2 = _layout.square_rect(coord).get_center()
		assert_that(_layout.coord_at(center)).is_equal(coord)


## Points outside the board map to no coordinate.
func test_coord_at_outside_board_returns_none() -> void:
	assert_that(_layout.coord_at(Vector2(1.0, 1.0))).is_equal(BoardCoord.NONE)
	assert_that(_layout.coord_at(_layout.board_rect.end + Vector2(5.0, 5.0))).is_equal(BoardCoord.NONE)


## A zero-sized area yields an empty layout that never maps points.
func test_zero_area_has_no_squares() -> void:
	var empty_layout: BoardLayout = BoardLayout.new(Vector2.ZERO)

	assert_float(empty_layout.square_size).is_equal(0.0)
	assert_that(empty_layout.coord_at(Vector2.ZERO)).is_equal(BoardCoord.NONE)
