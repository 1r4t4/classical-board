extends GdUnitTestSuite
## Tests for [PulaCelaOutcome] win detection.

const Boards: GDScript = preload("res://tests/games/pula_cela/pula_cela_test_boards.gd")
const DARK: Piece.Side = Piece.Side.DARK
const LIGHT: Piece.Side = Piece.Side.LIGHT

var _target: Array[Vector2i]


## Uses the dark target quadrant (f6-h8) before each test.
func before_test() -> void:
	_target = PulaCelaSetup.target_quadrant(DARK)


## The starting position is ongoing.
func test_start_is_ongoing() -> void:
	assert_int(PulaCelaOutcome.evaluate(PulaCelaSetup.create_board(), DARK)).is_equal(PulaCelaOutcome.Result.ONGOING)


## Dark wins with any number from 1 to 9 of its pieces in a full quadrant.
func test_dark_wins_with_one_to_nine_own_pieces() -> void:
	for own_count: int in range(1, 10):
		var pieces: Dictionary = {}
		for index: int in _target.size():
			pieces[_target[index]] = DARK if index < own_count else LIGHT
		var board: BoardState = Boards.build(pieces)
		assert_int(PulaCelaOutcome.evaluate(board, DARK)).override_failure_message("own pieces: %d" % own_count).is_equal(PulaCelaOutcome.Result.DARK_WINS)


## A quadrant with an empty square is not dominated.
func test_incomplete_quadrant_is_not_dominated() -> void:
	var pieces: Dictionary = Boards.with_fill({}, _target, DARK)
	pieces.erase(_target[0])
	pieces[Vector2i(0, 0)] = DARK

	assert_bool(PulaCelaOutcome.dominates_target(Boards.build(pieces), DARK)).is_false()


## A full quadrant with no piece of the side is not dominated by it.
func test_quadrant_without_own_piece_is_not_dominated() -> void:
	var board: BoardState = Boards.build(Boards.with_fill({}, _target, LIGHT))
	assert_bool(PulaCelaOutcome.dominates_target(board, DARK)).is_false()


## Light wins by dominating a1-c3.
func test_light_wins_on_its_target() -> void:
	var pieces: Dictionary = Boards.with_fill({}, PulaCelaSetup.target_quadrant(LIGHT), LIGHT)
	pieces[Vector2i(7, 0)] = DARK
	assert_int(PulaCelaOutcome.evaluate(Boards.build(pieces), LIGHT)).is_equal(PulaCelaOutcome.Result.LIGHT_WINS)
