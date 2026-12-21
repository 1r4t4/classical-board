extends GdUnitTestSuite
## Tests for [TowerRules] three-step move validation.

const Boards: GDScript = preload("res://tests/games/tower/tower_test_boards.gd")
const DARK: Piece.Side = Piece.Side.DARK
const LIGHT: Piece.Side = Piece.Side.LIGHT
const DARK_SINGLE: Vector2i = Vector2i(3, 3)
const LIGHT_SINGLE: Vector2i = Vector2i(4, 4)
const DARK_OWNED_STACK: Vector2i = Vector2i(0, 0)
const LIGHT_HIGH_STACK: Vector2i = Vector2i(2, 2)

var _rules: TowerRules
var _board: BoardState


## Builds a board with single towers, a mixed stack owned by dark and a
## tall light tower; dark is to move.
func before_test() -> void:
	_board = Boards.build({
		DARK_SINGLE: [DARK],
		LIGHT_SINGLE: [LIGHT],
		DARK_OWNED_STACK: [LIGHT, DARK],
		LIGHT_HIGH_STACK: [DARK, LIGHT, DARK, LIGHT, LIGHT],
	})
	_rules = TowerRules.new()
	_rules.side_to_move = DARK


## Three neighbouring steps in a row are accepted.
func test_accepts_three_steps() -> void:
	assert_int(_validate(DARK_SINGLE, [Vector2i(3, 4), Vector2i(3, 5), Vector2i(3, 6)])).is_equal(MoveRules.Verdict.ACCEPTED)
	assert_int(_validate(DARK_SINGLE, [Vector2i(2, 4), Vector2i(1, 5), Vector2i(0, 4)])).is_equal(MoveRules.Verdict.ACCEPTED)


## Coming back over a square is allowed, even if the tower ends one square
## away from where it started.
func test_accepts_revisits_with_one_square_displacement() -> void:
	assert_int(_validate(DARK_SINGLE, [Vector2i(3, 4), DARK_SINGLE, Vector2i(3, 4)])).is_equal(MoveRules.Verdict.ACCEPTED)


## Steps may pass over opponent towers and tall towers.
func test_accepts_steps_over_any_tower() -> void:
	assert_int(_validate(DARK_SINGLE, [LIGHT_HIGH_STACK, DARK_SINGLE, LIGHT_SINGLE])).is_equal(MoveRules.Verdict.ACCEPTED)


## A whole mixed tower owned by the side to move can walk.
func test_accepts_whole_mixed_tower() -> void:
	assert_int(_validate(DARK_OWNED_STACK, [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)])).is_equal(MoveRules.Verdict.ACCEPTED)


## Moves with fewer or more than three steps are rejected.
func test_rejects_wrong_step_count() -> void:
	assert_int(_validate(DARK_SINGLE, [Vector2i(3, 4)])).is_equal(MoveRules.Verdict.WRONG_STEP_COUNT)
	assert_int(_validate(DARK_SINGLE, [Vector2i(3, 4), Vector2i(3, 5)])).is_equal(MoveRules.Verdict.WRONG_STEP_COUNT)
	assert_int(_validate(DARK_SINGLE, [Vector2i(3, 4), Vector2i(3, 5), Vector2i(3, 6), Vector2i(3, 7)])).is_equal(MoveRules.Verdict.WRONG_STEP_COUNT)


## A step to a square that is not a neighbour is rejected.
func test_rejects_non_neighbouring_step() -> void:
	assert_int(_validate(DARK_SINGLE, [Vector2i(3, 4), Vector2i(3, 6), Vector2i(3, 7)])).is_equal(MoveRules.Verdict.TOO_FAR)


## The tower cannot end its three steps on its origin.
func test_rejects_ending_on_origin() -> void:
	assert_int(_validate(DARK_SINGLE, [Vector2i(3, 4), Vector2i(4, 3), DARK_SINGLE])).is_equal(MoveRules.Verdict.SAME_SQUARE)


## Steps off the board are rejected.
func test_rejects_steps_off_the_board() -> void:
	assert_int(_validate(DARK_OWNED_STACK, [Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0)])).is_equal(MoveRules.Verdict.OUT_OF_BOUNDS)


## Opponent towers and partial towers cannot be moved.
func test_rejects_opponent_and_partial_towers() -> void:
	assert_int(_validate(LIGHT_SINGLE, [Vector2i(5, 5), Vector2i(5, 6), Vector2i(5, 7)])).is_equal(MoveRules.Verdict.NOT_YOUR_TURN)
	var top_only: PackedInt32Array = PackedInt32Array([_board.get_top_piece_id(DARK_OWNED_STACK)])
	var steps: Array[Vector2i] = [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)]
	assert_int(_rules.validate(_board, Move.along_path(top_only, DARK_OWNED_STACK, steps))).is_equal(MoveRules.Verdict.SPLIT_STACK)


## With an obligation, a tower of the forced row must end on a row ahead.
func test_forced_row_requires_ending_ahead() -> void:
	_rules.forced_rows = PackedInt32Array([DARK_SINGLE.y])

	assert_int(_validate(DARK_SINGLE, [Vector2i(3, 4), Vector2i(3, 5), Vector2i(3, 4)])).is_equal(MoveRules.Verdict.ACCEPTED)
	assert_int(_validate(DARK_SINGLE, [Vector2i(3, 4), Vector2i(3, 5), Vector2i(3, 6)])).is_equal(MoveRules.Verdict.ACCEPTED)
	assert_int(_validate(DARK_SINGLE, [Vector2i(3, 4), DARK_SINGLE, Vector2i(2, 3)])).is_equal(MoveRules.Verdict.FORCED_MOVE_PENDING)
	assert_int(_validate(DARK_OWNED_STACK, [Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3)])).is_equal(MoveRules.Verdict.FORCED_MOVE_PENDING)


## Light develops downward, toward dark.
func test_light_ahead_is_downward() -> void:
	_rules.side_to_move = LIGHT
	_rules.forced_rows = PackedInt32Array([LIGHT_SINGLE.y])

	assert_int(_validate(LIGHT_SINGLE, [Vector2i(4, 3), Vector2i(4, 2), Vector2i(4, 3)])).is_equal(MoveRules.Verdict.ACCEPTED)
	assert_int(_validate(LIGHT_SINGLE, [Vector2i(4, 5), Vector2i(4, 6), Vector2i(4, 5)])).is_equal(MoveRules.Verdict.FORCED_MOVE_PENDING)


## Single steps must reach a neighbouring square on the board.
func test_is_valid_step() -> void:
	assert_bool(TowerRules.is_valid_step(Vector2i(3, 3), Vector2i(4, 4))).is_true()
	assert_bool(TowerRules.is_valid_step(Vector2i(3, 3), Vector2i(3, 3))).is_false()
	assert_bool(TowerRules.is_valid_step(Vector2i(3, 3), Vector2i(5, 3))).is_false()
	assert_bool(TowerRules.is_valid_step(Vector2i(0, 0), Vector2i(-1, 0))).is_false()


## Validates walking the whole tower at [param origin] through
## [param steps].
func _validate(origin: Vector2i, steps: Array) -> MoveRules.Verdict:
	var typed_steps: Array[Vector2i] = []
	typed_steps.assign(steps)
	return _rules.validate(_board, Move.along_path(_board.get_stack_at(origin), origin, typed_steps))
