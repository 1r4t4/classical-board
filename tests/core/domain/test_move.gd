extends GdUnitTestSuite
## Tests for [Move] construction and paths.


## A direct move has a one-square path ending on its destination.
func test_direct_move_path_is_destination() -> void:
	var move: Move = Move.new(PackedInt32Array([1, 2]), Vector2i(0, 0), Vector2i(4, 4))

	assert_that(move.piece_ids).is_equal(PackedInt32Array([1, 2]))
	assert_that(move.origin).is_equal(Vector2i(0, 0))
	assert_that(move.destination).is_equal(Vector2i(4, 4))
	assert_array(move.path).contains_exactly([Vector2i(4, 4)])


## A single-piece move wraps the id.
func test_single_move() -> void:
	assert_that(Move.single(3, Vector2i(1, 1), Vector2i(2, 2)).piece_ids).is_equal(PackedInt32Array([3]))


## A path move keeps its steps in order and ends on the last one.
func test_along_path_keeps_steps() -> void:
	var steps: Array[Vector2i] = [Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 0)]

	var move: Move = Move.along_path(PackedInt32Array([1]), Vector2i(0, 0), steps)

	assert_array(move.path).contains_exactly(steps)
	assert_that(move.destination).is_equal(Vector2i(1, 0))


## Changing the arrays used to build or read a move does not change it.
func test_move_is_immutable_from_outside() -> void:
	var steps: Array[Vector2i] = [Vector2i(1, 0)]
	var move: Move = Move.along_path(PackedInt32Array([1]), Vector2i(0, 0), steps)

	steps.append(Vector2i(2, 0))
	var read_path: Array[Vector2i] = move.path
	read_path.append(Vector2i(3, 0))

	assert_array(move.path).contains_exactly([Vector2i(1, 0)])
