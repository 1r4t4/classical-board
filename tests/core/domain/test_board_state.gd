extends GdUnitTestSuite
## Tests for [BoardState] placement and stacking.

var _board: BoardState


## Creates an empty board before each test.
func before_test() -> void:
	_board = BoardState.new()


## A placed piece is retrievable by id and position.
func test_place_piece_records_piece_and_position() -> void:
	_board.place_piece(Piece.new(1), Vector2i(2, 3))

	assert_bool(_board.has_piece(1)).is_true()
	assert_int(_board.get_piece(1).id).is_equal(1)
	assert_that(_board.get_piece_position(1)).is_equal(Vector2i(2, 3))
	assert_int(_board.get_top_piece_id(Vector2i(2, 3))).is_equal(1)


## Unknown pieces report no position and empty squares report no top piece.
func test_queries_on_missing_data_return_sentinels() -> void:
	assert_bool(_board.has_piece(42)).is_false()
	assert_object(_board.get_piece(42)).is_null()
	assert_that(_board.get_piece_position(42)).is_equal(BoardCoord.NONE)
	assert_int(_board.get_top_piece_id(Vector2i(0, 0))).is_equal(Piece.NO_ID)
	assert_int(_board.get_stack_height(Vector2i(0, 0))).is_equal(0)


## Relocating moves the piece and frees the origin square.
func test_relocate_piece_to_empty_square() -> void:
	_board.place_piece(Piece.new(1), Vector2i(0, 0))

	_board.relocate_piece(1, Vector2i(5, 6))

	assert_that(_board.get_piece_position(1)).is_equal(Vector2i(5, 6))
	assert_int(_board.get_stack_height(Vector2i(0, 0))).is_equal(0)
	assert_array(_board.get_occupied_coords()).contains_exactly([Vector2i(5, 6)])


## Relocating onto an occupied square stacks the piece on top.
func test_relocate_piece_onto_occupied_square_stacks_on_top() -> void:
	_board.place_piece(Piece.new(1), Vector2i(0, 0))
	_board.place_piece(Piece.new(2), Vector2i(2, 0))

	_board.relocate_piece(1, Vector2i(2, 0))

	assert_that(_board.get_stack_at(Vector2i(2, 0))).is_equal(PackedInt32Array([2, 1]))
	assert_int(_board.get_top_piece_id(Vector2i(2, 0))).is_equal(1)
	assert_that(_board.get_piece_position(1)).is_equal(Vector2i(2, 0))


## Moving a piece out of the middle of a stack keeps the others in order.
func test_relocate_piece_from_middle_of_stack_preserves_order() -> void:
	var square: Vector2i = Vector2i(4, 4)
	for piece_id: int in [1, 2, 3]:
		_board.place_piece(Piece.new(piece_id), square)

	_board.relocate_piece(2, Vector2i(0, 7))

	assert_that(_board.get_stack_at(square)).is_equal(PackedInt32Array([1, 3]))
	assert_that(_board.get_stack_at(Vector2i(0, 7))).is_equal(PackedInt32Array([2]))


## Relocating a whole stack onto another keeps its order on top.
func test_relocate_pieces_keeps_order_on_top_of_destination() -> void:
	_board.place_piece(Piece.new(1), Vector2i(0, 0))
	_board.place_piece(Piece.new(2), Vector2i(0, 0))
	_board.place_piece(Piece.new(3), Vector2i(3, 3))

	_board.relocate_pieces(PackedInt32Array([1, 2]), Vector2i(3, 3))

	assert_that(_board.get_stack_at(Vector2i(3, 3))).is_equal(PackedInt32Array([3, 1, 2]))
	assert_int(_board.get_stack_height(Vector2i(0, 0))).is_equal(0)
	assert_that(_board.get_piece_position(2)).is_equal(Vector2i(3, 3))


## A duplicated board has the same stacks and evolves independently.
func test_duplicate_state_is_an_independent_copy() -> void:
	_board.place_piece(Piece.new(1), Vector2i(0, 0))
	_board.place_piece(Piece.new(2), Vector2i(0, 0))
	_board.place_piece(Piece.new(3), Vector2i(5, 5))

	var copy: BoardState = _board.duplicate_state()
	copy.relocate_pieces(PackedInt32Array([1, 2]), Vector2i(5, 5))

	assert_that(_board.get_stack_at(Vector2i(0, 0))).is_equal(PackedInt32Array([1, 2]))
	assert_that(_board.get_stack_at(Vector2i(5, 5))).is_equal(PackedInt32Array([3]))
	assert_that(copy.get_stack_at(Vector2i(5, 5))).is_equal(PackedInt32Array([3, 1, 2]))
	assert_array(copy.get_piece_ids()).contains_exactly([1, 2, 3])


## Mutating a returned stack does not change the board.
func test_get_stack_at_returns_a_copy() -> void:
	_board.place_piece(Piece.new(1), Vector2i(1, 1))

	var stack: PackedInt32Array = _board.get_stack_at(Vector2i(1, 1))
	stack.append(99)

	assert_int(_board.get_stack_height(Vector2i(1, 1))).is_equal(1)


## Piece ids are returned in ascending order.
func test_get_piece_ids_is_sorted() -> void:
	_board.place_piece(Piece.new(3), Vector2i(0, 0))
	_board.place_piece(Piece.new(1), Vector2i(1, 0))
	_board.place_piece(Piece.new(2), Vector2i(2, 0))

	assert_array(_board.get_piece_ids()).contains_exactly([1, 2, 3])
