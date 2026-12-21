extends GdUnitTestSuite
## Tests for [DragPath] step recording.

const SQUARE_SIZE: float = 100.0
const NEAR_CENTER: float = 10.0
const NEAR_CORNER: float = 60.0
const ORIGIN: Vector2i = Vector2i(3, 3)

var _path: DragPath


## Starts a path at [constant ORIGIN] before each test.
func before_test() -> void:
	_path = DragPath.new()
	_path.begin(ORIGIN)


## Squares reached near their center become steps, in order.
func test_records_squares_reached_near_center() -> void:
	assert_bool(_path.register(Vector2i(3, 4), NEAR_CENTER, SQUARE_SIZE)).is_true()
	assert_bool(_path.register(Vector2i(4, 5), NEAR_CENTER, SQUARE_SIZE)).is_true()

	assert_array(_path.steps).contains_exactly([Vector2i(3, 4), Vector2i(4, 5)])


## Brushing a square's corner does not count as a step.
func test_ignores_squares_brushed_at_the_corner() -> void:
	assert_bool(_path.register(Vector2i(3, 4), NEAR_CORNER, SQUARE_SIZE)).is_false()
	assert_array(_path.steps).is_empty()


## Staying on the same square adds nothing; the origin is not a step.
func test_ignores_repeated_square_and_origin() -> void:
	_path.register(ORIGIN, NEAR_CENTER, SQUARE_SIZE)
	_path.register(Vector2i(3, 4), NEAR_CENTER, SQUARE_SIZE)
	_path.register(Vector2i(3, 4), NEAR_CENTER, SQUARE_SIZE)

	assert_array(_path.steps).contains_exactly([Vector2i(3, 4)])


## Coming back to an earlier square, including the origin, is a new step.
func test_returning_to_earlier_square_is_a_step() -> void:
	_path.register(Vector2i(3, 4), NEAR_CENTER, SQUARE_SIZE)
	_path.register(ORIGIN, NEAR_CENTER, SQUARE_SIZE)
	_path.register(Vector2i(3, 4), NEAR_CENTER, SQUARE_SIZE)

	assert_array(_path.steps).contains_exactly([Vector2i(3, 4), ORIGIN, Vector2i(3, 4)])


## Clearing drops the steps and stops recording until the next begin.
func test_clear_stops_recording() -> void:
	_path.register(Vector2i(3, 4), NEAR_CENTER, SQUARE_SIZE)

	_path.clear()

	assert_array(_path.steps).is_empty()
	assert_bool(_path.register(Vector2i(3, 5), NEAR_CENTER, SQUARE_SIZE)).is_false()
