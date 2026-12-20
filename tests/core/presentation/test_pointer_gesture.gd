extends GdUnitTestSuite
## Tests for [PointerGesture] click and drag detection.

const PRESS_POSITION: Vector2 = Vector2(100.0, 100.0)
const PRESS_COORD: Vector2i = Vector2i(2, 3)
const THRESHOLD: float = 10.0

var _gesture: PointerGesture


## Creates a fresh gesture before each test.
func before_test() -> void:
	_gesture = PointerGesture.new()


## A new gesture is idle.
func test_starts_inactive() -> void:
	assert_bool(_gesture.is_active).is_false()
	assert_bool(_gesture.is_dragging).is_false()
	assert_int(_gesture.finish(PRESS_POSITION)).is_equal(PointerGesture.Kind.NONE)


## Releasing without moving is a click on the pressed square.
func test_release_in_place_is_click() -> void:
	_gesture.begin(PRESS_POSITION, PRESS_COORD, true, THRESHOLD)

	assert_int(_gesture.finish(PRESS_POSITION)).is_equal(PointerGesture.Kind.CLICK)
	assert_that(_gesture.origin_coord).is_equal(PRESS_COORD)
	assert_bool(_gesture.is_active).is_false()


## Small jitter within the threshold is still a click.
func test_movement_within_threshold_is_click() -> void:
	_gesture.begin(PRESS_POSITION, PRESS_COORD, true, THRESHOLD)

	assert_bool(_gesture.update(PRESS_POSITION + Vector2(THRESHOLD - 1.0, 0.0))).is_false()
	assert_int(_gesture.finish(PRESS_POSITION + Vector2(THRESHOLD - 1.0, 0.0))).is_equal(PointerGesture.Kind.CLICK)


## Moving past the threshold turns the gesture into a drag.
func test_movement_past_threshold_is_drag() -> void:
	_gesture.begin(PRESS_POSITION, PRESS_COORD, true, THRESHOLD)

	assert_bool(_gesture.update(PRESS_POSITION + Vector2(0.0, THRESHOLD + 1.0))).is_true()
	assert_bool(_gesture.is_dragging).is_true()
	assert_that(_gesture.current_position).is_equal(PRESS_POSITION + Vector2(0.0, THRESHOLD + 1.0))
	assert_int(_gesture.finish(PRESS_POSITION + Vector2(80.0, 0.0))).is_equal(PointerGesture.Kind.DRAG)


## Once dragging, coming back near the press point stays a drag.
func test_drag_stays_drag_after_returning() -> void:
	_gesture.begin(PRESS_POSITION, PRESS_COORD, true, THRESHOLD)
	_gesture.update(PRESS_POSITION + Vector2(50.0, 0.0))

	assert_int(_gesture.finish(PRESS_POSITION)).is_equal(PointerGesture.Kind.DRAG)


## A release far away counts as a drag even without intermediate motion.
func test_fast_release_far_away_is_drag() -> void:
	_gesture.begin(PRESS_POSITION, PRESS_COORD, true, THRESHOLD)

	assert_int(_gesture.finish(PRESS_POSITION + Vector2(80.0, 0.0))).is_equal(PointerGesture.Kind.DRAG)


## Squares that cannot be dragged always produce a click.
func test_non_draggable_press_is_always_click() -> void:
	_gesture.begin(PRESS_POSITION, PRESS_COORD, false, THRESHOLD)

	assert_bool(_gesture.update(PRESS_POSITION + Vector2(80.0, 0.0))).is_false()
	assert_int(_gesture.finish(PRESS_POSITION + Vector2(80.0, 0.0))).is_equal(PointerGesture.Kind.CLICK)


## Cancelling discards the gesture.
func test_cancel_discards_gesture() -> void:
	_gesture.begin(PRESS_POSITION, PRESS_COORD, true, THRESHOLD)
	_gesture.update(PRESS_POSITION + Vector2(50.0, 0.0))

	_gesture.cancel()

	assert_bool(_gesture.is_active).is_false()
	assert_bool(_gesture.is_dragging).is_false()
	assert_int(_gesture.finish(PRESS_POSITION)).is_equal(PointerGesture.Kind.NONE)
