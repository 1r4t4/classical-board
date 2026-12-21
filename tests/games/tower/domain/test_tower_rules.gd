extends GdUnitTestSuite
## Tests for [TowerRules] move validation.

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


## A tower may step one square in each of the eight directions.
func test_accepts_one_step_in_every_direction() -> void:
	for offset: Vector2i in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0),
			Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]:
		assert_int(_validate(DARK_SINGLE, DARK_SINGLE + offset)).is_equal(MoveRules.Verdict.ACCEPTED)


## Stepping onto an opponent tower or a tall tower is allowed.
func test_accepts_stacking_on_any_tower() -> void:
	assert_int(_validate(DARK_SINGLE, LIGHT_SINGLE)).is_equal(MoveRules.Verdict.ACCEPTED)
	assert_int(_validate(DARK_SINGLE, LIGHT_HIGH_STACK)).is_equal(MoveRules.Verdict.ACCEPTED)


## A mixed tower owned by the side to move moves as a whole.
func test_accepts_whole_mixed_tower() -> void:
	assert_int(_validate(DARK_OWNED_STACK, Vector2i(1, 0))).is_equal(MoveRules.Verdict.ACCEPTED)


## Moves of two or more squares are rejected.
func test_rejects_moves_longer_than_one_step() -> void:
	assert_int(_validate(DARK_SINGLE, Vector2i(5, 3))).is_equal(MoveRules.Verdict.TOO_FAR)
	assert_int(_validate(DARK_SINGLE, Vector2i(1, 1))).is_equal(MoveRules.Verdict.TOO_FAR)


## Towers owned by the opponent cannot be moved.
func test_rejects_opponent_tower() -> void:
	assert_int(_validate(LIGHT_SINGLE, Vector2i(5, 5))).is_equal(MoveRules.Verdict.NOT_YOUR_TURN)
	assert_int(_validate(LIGHT_HIGH_STACK, Vector2i(2, 1))).is_equal(MoveRules.Verdict.NOT_YOUR_TURN)


## Moving only part of a tower is rejected.
func test_rejects_partial_tower() -> void:
	var top_only: PackedInt32Array = PackedInt32Array([_board.get_top_piece_id(DARK_OWNED_STACK)])
	var move: Move = Move.new(top_only, DARK_OWNED_STACK, Vector2i(1, 0))

	assert_int(_rules.validate(_board, move)).is_equal(MoveRules.Verdict.SPLIT_STACK)


## Destinations off the board and staying in place are rejected.
func test_rejects_off_board_and_same_square() -> void:
	assert_int(_validate(DARK_OWNED_STACK, Vector2i(-1, 0))).is_equal(MoveRules.Verdict.OUT_OF_BOUNDS)
	assert_int(_validate(DARK_SINGLE, DARK_SINGLE)).is_equal(MoveRules.Verdict.SAME_SQUARE)


## With an obligation, only forward steps from the forced row are allowed.
func test_forced_row_allows_only_forward_steps_from_that_row() -> void:
	_rules.forced_rows = PackedInt32Array([DARK_SINGLE.y])

	assert_int(_validate(DARK_SINGLE, Vector2i(3, 4))).is_equal(MoveRules.Verdict.ACCEPTED)
	assert_int(_validate(DARK_SINGLE, Vector2i(2, 4))).is_equal(MoveRules.Verdict.ACCEPTED)
	assert_int(_validate(DARK_SINGLE, Vector2i(3, 2))).is_equal(MoveRules.Verdict.FORCED_MOVE_PENDING)
	assert_int(_validate(DARK_SINGLE, Vector2i(2, 3))).is_equal(MoveRules.Verdict.FORCED_MOVE_PENDING)
	assert_int(_validate(DARK_OWNED_STACK, Vector2i(0, 1))).is_equal(MoveRules.Verdict.FORCED_MOVE_PENDING)


## Light develops downward, toward dark.
func test_light_forward_is_downward() -> void:
	_rules.side_to_move = LIGHT
	_rules.forced_rows = PackedInt32Array([LIGHT_SINGLE.y])

	assert_int(_validate(LIGHT_SINGLE, Vector2i(4, 3))).is_equal(MoveRules.Verdict.ACCEPTED)
	assert_int(_validate(LIGHT_SINGLE, Vector2i(4, 5))).is_equal(MoveRules.Verdict.FORCED_MOVE_PENDING)


## Validates moving the whole tower at [param origin] to
## [param destination].
func _validate(origin: Vector2i, destination: Vector2i) -> MoveRules.Verdict:
	return _rules.validate(_board, Boards.tower_move(_board, origin, destination))
