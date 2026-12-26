extends GdUnitTestSuite
## Tests for [PulaCelaRules] step and jump-sequence validation.

const Boards: GDScript = preload("res://tests/games/pula_cela/pula_cela_test_boards.gd")
const DARK: Piece.Side = Piece.Side.DARK
const LIGHT: Piece.Side = Piece.Side.LIGHT

var _rules: PulaCelaRules
var _board: BoardState


## Dark piece at c3 can step or jump over the light piece at d3; dark to
## move.
func before_test() -> void:
	_board = Boards.build({Vector2i(2, 2): DARK, Vector2i(3, 2): LIGHT, Vector2i(6, 6): LIGHT})
	_rules = PulaCelaRules.new()
	_rules.side_to_move = DARK


## A step to an empty neighbour is accepted.
func test_accepts_step() -> void:
	assert_int(_validate(Vector2i(2, 2), [Vector2i(2, 3)])).is_equal(MoveRules.Verdict.ACCEPTED)


## A single jump over an adjacent piece is accepted.
func test_accepts_single_jump() -> void:
	assert_int(_validate(Vector2i(2, 2), [Vector2i(4, 2)])).is_equal(MoveRules.Verdict.ACCEPTED)


## A jump sequence is accepted when every leg is a jump, checked after the
## previous legs.
func test_accepts_jump_sequence() -> void:
	var board: BoardState = Boards.build({Vector2i(1, 1): DARK, Vector2i(2, 1): LIGHT, Vector2i(4, 2): LIGHT, Vector2i(7, 7): LIGHT})
	assert_int(_validate_on(board, Vector2i(1, 1), [Vector2i(3, 1), Vector2i(5, 3)])).is_equal(MoveRules.Verdict.ACCEPTED)


## A sequence that jumps back to the square of the previous jump is rejected.
func test_rejects_jumping_back() -> void:
	assert_int(_validate(Vector2i(2, 2), [Vector2i(4, 2), Vector2i(2, 2)])).is_equal(MoveRules.Verdict.INVALID_JUMP)


## A sequence with a leg that is not a jump is rejected.
func test_rejects_sequence_with_non_jump_leg() -> void:
	assert_int(_validate(Vector2i(2, 2), [Vector2i(4, 2), Vector2i(4, 3)])).is_equal(MoveRules.Verdict.INVALID_JUMP)


## A two-square move without a piece to jump over is rejected.
func test_rejects_jump_without_piece() -> void:
	assert_int(_validate(Vector2i(2, 2), [Vector2i(2, 4)])).is_equal(MoveRules.Verdict.INVALID_JUMP)


## Steps onto occupied squares or onto the same square are rejected, and a
## straight move of three squares is not a jump.
func test_rejects_invalid_steps() -> void:
	assert_int(_validate(Vector2i(2, 2), [Vector2i(3, 2)])).is_equal(MoveRules.Verdict.SQUARE_OCCUPIED)
	assert_int(_validate(Vector2i(2, 2), [Vector2i(2, 5)])).is_equal(MoveRules.Verdict.INVALID_JUMP)
	assert_int(_validate(Vector2i(2, 2), [Vector2i(2, 2)])).is_equal(MoveRules.Verdict.SAME_SQUARE)


## Opponent pieces cannot be moved.
func test_rejects_opponent_piece() -> void:
	assert_int(_validate(Vector2i(3, 2), [Vector2i(3, 3)])).is_equal(MoveRules.Verdict.NOT_YOUR_TURN)


## Validates moving the piece at [param origin] through [param steps].
func _validate(origin: Vector2i, steps: Array) -> MoveRules.Verdict:
	return _validate_on(_board, origin, steps)


## Validates on [param board] moving the piece at [param origin] through
## [param steps].
func _validate_on(board: BoardState, origin: Vector2i, steps: Array) -> MoveRules.Verdict:
	var typed_steps: Array[Vector2i] = []
	typed_steps.assign(steps)
	var piece_ids: PackedInt32Array = PackedInt32Array([board.get_top_piece_id(origin)])
	return _rules.validate(board, Move.along_path(piece_ids, origin, typed_steps))
