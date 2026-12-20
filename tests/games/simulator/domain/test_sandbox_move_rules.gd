extends GdUnitTestSuite
## Tests for [SandboxMoveRules] free-movement validation.

const PIECE_ID: int = 1
const ORIGIN: Vector2i = Vector2i(0, 0)

var _rules: SandboxMoveRules
var _board: BoardState


## Creates a board with one piece at [constant ORIGIN] before each test.
func before_test() -> void:
	_rules = SandboxMoveRules.new()
	_board = BoardState.new()
	_board.place_piece(Piece.new(PIECE_ID), ORIGIN)


## Moving to an empty dark square is accepted.
func test_accepts_move_to_empty_dark_square() -> void:
	assert_int(_validate(Vector2i(2, 2))).is_equal(MoveRules.Verdict.ACCEPTED)


## Moving to a light square is accepted.
func test_accepts_move_to_light_square() -> void:
	var light_square: Vector2i = Vector2i(1, 0)
	assert_bool(BoardCoord.is_dark(light_square)).is_false()
	assert_int(_validate(light_square)).is_equal(MoveRules.Verdict.ACCEPTED)


## Moving onto an occupied square is accepted, allowing stacks.
func test_accepts_move_to_occupied_square() -> void:
	_board.place_piece(Piece.new(2), Vector2i(4, 4))
	assert_int(_validate(Vector2i(4, 4))).is_equal(MoveRules.Verdict.ACCEPTED)


## Long-distance jumps across the board are accepted.
func test_accepts_move_to_opposite_corner() -> void:
	assert_int(_validate(Vector2i(7, 7))).is_equal(MoveRules.Verdict.ACCEPTED)


## Staying on the same square is not a move.
func test_rejects_move_to_same_square() -> void:
	assert_int(_validate(ORIGIN)).is_equal(MoveRules.Verdict.SAME_SQUARE)


## Destinations outside the board are rejected.
func test_rejects_destination_outside_board() -> void:
	assert_int(_validate(Vector2i(8, 0))).is_equal(MoveRules.Verdict.OUT_OF_BOUNDS)
	assert_int(_validate(Vector2i(0, -1))).is_equal(MoveRules.Verdict.OUT_OF_BOUNDS)


## Moves of pieces that are not on the board are rejected.
func test_rejects_unknown_piece() -> void:
	var move: Move = Move.single(99, ORIGIN, Vector2i(1, 1))
	assert_int(_rules.validate(_board, move)).is_equal(MoveRules.Verdict.UNKNOWN_PIECE)


## Moves whose origin does not match the board are rejected.
func test_rejects_stale_origin() -> void:
	var move: Move = Move.single(PIECE_ID, Vector2i(3, 3), Vector2i(1, 1))
	assert_int(_rules.validate(_board, move)).is_equal(MoveRules.Verdict.ORIGIN_MISMATCH)


## Moving a whole stack together is accepted.
func test_accepts_stack_move() -> void:
	_board.place_piece(Piece.new(2), ORIGIN)
	var move: Move = Move.new(PackedInt32Array([PIECE_ID, 2]), ORIGIN, Vector2i(5, 5))
	assert_int(_rules.validate(_board, move)).is_equal(MoveRules.Verdict.ACCEPTED)


## A move without pieces is rejected.
func test_rejects_empty_move() -> void:
	var move: Move = Move.new(PackedInt32Array(), ORIGIN, Vector2i(5, 5))
	assert_int(_rules.validate(_board, move)).is_equal(MoveRules.Verdict.EMPTY_MOVE)


## A move listing the same piece twice is rejected.
func test_rejects_duplicate_piece() -> void:
	var move: Move = Move.new(PackedInt32Array([PIECE_ID, PIECE_ID]), ORIGIN, Vector2i(5, 5))
	assert_int(_rules.validate(_board, move)).is_equal(MoveRules.Verdict.DUPLICATE_PIECE)


## A group move is rejected when any piece is not on the origin square.
func test_rejects_group_move_with_piece_elsewhere() -> void:
	_board.place_piece(Piece.new(2), Vector2i(6, 6))
	var move: Move = Move.new(PackedInt32Array([PIECE_ID, 2]), ORIGIN, Vector2i(5, 5))
	assert_int(_rules.validate(_board, move)).is_equal(MoveRules.Verdict.ORIGIN_MISMATCH)


## Validates moving the test piece from [constant ORIGIN] to
## [param destination].
func _validate(destination: Vector2i) -> MoveRules.Verdict:
	return _rules.validate(_board, Move.single(PIECE_ID, ORIGIN, destination))
