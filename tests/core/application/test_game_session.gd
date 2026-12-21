extends GdUnitTestSuite
## Tests for [GameSession] selection, movement, stacking and reset.

const PIECE_ONE_START: Vector2i = Vector2i(0, 0)
const PIECE_TWO_START: Vector2i = Vector2i(2, 0)
const PIECE_THREE_START: Vector2i = Vector2i(4, 0)

var _session: GameSession
var _state_change_count: int


## Creates a session on the fixture board and starts counting state notifications.
func before_test() -> void:
	_session = GameSession.new(AcceptInsideBoardRules.new(), _create_fixture_board)
	_state_change_count = 0
	_session.state_changed.connect(_on_state_changed)


## The session starts with the fixture position and no selection.
func test_starts_with_initial_board_and_no_selection() -> void:
	assert_bool(_session.has_selection()).is_false()
	assert_int(_session.get_selected_piece_id()).is_equal(Piece.NO_ID)
	assert_array(_session.get_board().get_piece_ids()).contains_exactly([1, 2, 3, 4])


## Pressing a square with a piece selects it.
func test_press_on_piece_selects_it() -> void:
	var outcome: PlayableBoard.ActionOutcome = _session.press_square(PIECE_ONE_START)

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.SELECTED)
	assert_int(_session.get_selected_piece_id()).is_equal(1)
	assert_int(_state_change_count).is_equal(1)


## Pressing an empty square without a selection does nothing.
func test_press_on_empty_square_without_selection_is_ignored() -> void:
	var outcome: PlayableBoard.ActionOutcome = _session.press_square(Vector2i(3, 3))

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.IGNORED)
	assert_bool(_session.has_selection()).is_false()
	assert_int(_state_change_count).is_equal(0)


## Presses outside the board are ignored.
func test_press_outside_board_is_ignored() -> void:
	_session.press_square(PIECE_ONE_START)

	var outcome: PlayableBoard.ActionOutcome = _session.press_square(Vector2i(9, 9))

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.IGNORED)
	assert_int(_session.get_selected_piece_id()).is_equal(1)


## Selecting then pressing an empty square moves the piece there.
func test_second_press_moves_piece_to_empty_square() -> void:
	_session.press_square(PIECE_ONE_START)

	var outcome: PlayableBoard.ActionOutcome = _session.press_square(Vector2i(5, 4))

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.MOVED)
	assert_that(_session.get_board().get_piece_position(1)).is_equal(Vector2i(5, 4))
	assert_bool(_session.has_selection()).is_false()


## Pieces can move to light squares.
func test_moves_piece_to_light_square() -> void:
	_session.press_square(PIECE_ONE_START)

	var outcome: PlayableBoard.ActionOutcome = _session.press_square(Vector2i(1, 0))

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.MOVED)
	assert_that(_session.get_board().get_piece_position(1)).is_equal(Vector2i(1, 0))


## Moving onto another piece stacks the moved piece on top.
func test_moving_onto_occupied_square_stacks_piece() -> void:
	_session.press_square(PIECE_ONE_START)

	var outcome: PlayableBoard.ActionOutcome = _session.press_square(PIECE_TWO_START)

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.MOVED)
	assert_that(_session.get_board().get_stack_at(PIECE_TWO_START)).is_equal(PackedInt32Array([2, 1]))


## Repeated presses on a stacked square walk down the stack and then deselect.
func test_pressing_selected_stack_cycles_from_top_to_bottom_then_deselects() -> void:
	_stack_pieces_one_and_three_on_piece_two()

	assert_int(_session.press_square(PIECE_TWO_START)).is_equal(PlayableBoard.ActionOutcome.SELECTED)
	assert_int(_session.get_selected_piece_id()).is_equal(3)
	assert_int(_session.press_square(PIECE_TWO_START)).is_equal(PlayableBoard.ActionOutcome.SELECTED)
	assert_int(_session.get_selected_piece_id()).is_equal(1)
	assert_int(_session.press_square(PIECE_TWO_START)).is_equal(PlayableBoard.ActionOutcome.SELECTED)
	assert_int(_session.get_selected_piece_id()).is_equal(2)
	assert_int(_session.press_square(PIECE_TWO_START)).is_equal(PlayableBoard.ActionOutcome.DESELECTED)
	assert_bool(_session.has_selection()).is_false()


## A piece from the middle of a stack can be moved out of it.
func test_moving_piece_out_of_middle_of_stack() -> void:
	_stack_pieces_one_and_three_on_piece_two()
	_session.press_square(PIECE_TWO_START)
	_session.press_square(PIECE_TWO_START)

	var outcome: PlayableBoard.ActionOutcome = _session.press_square(Vector2i(7, 7))

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.MOVED)
	assert_that(_session.get_board().get_piece_position(1)).is_equal(Vector2i(7, 7))
	assert_that(_session.get_board().get_stack_at(PIECE_TWO_START)).is_equal(PackedInt32Array([2, 3]))


## Pressing the square of a lone selected piece deselects it.
func test_pressing_selected_single_piece_deselects_it() -> void:
	_session.press_square(PIECE_ONE_START)

	var outcome: PlayableBoard.ActionOutcome = _session.press_square(PIECE_ONE_START)

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.DESELECTED)
	assert_bool(_session.has_selection()).is_false()
	assert_that(_session.get_board().get_piece_position(1)).is_equal(PIECE_ONE_START)


## Cancel clears an existing selection and ignores a missing one.
func test_cancel_selection() -> void:
	assert_int(_session.cancel_selection()).is_equal(PlayableBoard.ActionOutcome.IGNORED)
	_session.press_square(PIECE_ONE_START)

	assert_int(_session.cancel_selection()).is_equal(PlayableBoard.ActionOutcome.DESELECTED)
	assert_bool(_session.has_selection()).is_false()


## Rejected moves leave the board untouched and expose the verdict.
func test_try_move_rejects_invalid_move_without_changing_board() -> void:
	var verdict: MoveRules.Verdict = _session.try_move(Move.single(1, PIECE_ONE_START, Vector2i(8, 8)))

	assert_int(verdict).is_equal(MoveRules.Verdict.OUT_OF_BOUNDS)
	assert_int(_session.get_last_verdict()).is_equal(MoveRules.Verdict.OUT_OF_BOUNDS)
	assert_that(_session.get_board().get_piece_position(1)).is_equal(PIECE_ONE_START)


## A press that the rules reject keeps the selection so the user can retry.
func test_rejected_press_keeps_selection() -> void:
	var rejecting_session: GameSession = GameSession.new(RejectAllRules.new(), _create_fixture_board)
	rejecting_session.press_square(PIECE_ONE_START)

	var outcome: PlayableBoard.ActionOutcome = rejecting_session.press_square(Vector2i(3, 3))

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.REJECTED)
	assert_int(rejecting_session.get_selected_piece_id()).is_equal(1)
	assert_that(rejecting_session.get_board().get_piece_position(1)).is_equal(PIECE_ONE_START)


## A click-move from a stack takes only the top piece.
func test_click_move_from_stack_moves_only_top_piece() -> void:
	_stack_pieces_one_and_three_on_piece_two()
	_session.press_square(PIECE_TWO_START)

	var outcome: PlayableBoard.ActionOutcome = _session.press_square(Vector2i(5, 5))

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.MOVED)
	assert_that(_session.get_board().get_stack_at(Vector2i(5, 5))).is_equal(PackedInt32Array([3]))
	assert_that(_session.get_board().get_stack_at(PIECE_TWO_START)).is_equal(PackedInt32Array([2, 1]))


## Dragging a stack moves all of its pieces together, keeping their order.
func test_drag_stack_moves_whole_stack() -> void:
	_stack_pieces_one_and_three_on_piece_two()

	var outcome: PlayableBoard.ActionOutcome = _session.drag_stack(PIECE_TWO_START, Vector2i(5, 5))

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.MOVED)
	assert_that(_session.get_board().get_stack_at(Vector2i(5, 5))).is_equal(PackedInt32Array([2, 1, 3]))
	assert_int(_session.get_board().get_stack_height(PIECE_TWO_START)).is_equal(0)


## Dragging a stack onto another stack places it on top, in order.
func test_drag_stack_onto_occupied_square_stacks_on_top() -> void:
	_session.press_square(PIECE_ONE_START)
	_session.press_square(PIECE_TWO_START)

	var outcome: PlayableBoard.ActionOutcome = _session.drag_stack(PIECE_TWO_START, PIECE_THREE_START)

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.MOVED)
	assert_that(_session.get_board().get_stack_at(PIECE_THREE_START)).is_equal(PackedInt32Array([3, 2, 1]))


## Dragging a single piece moves just that piece.
func test_drag_single_piece_moves_it() -> void:
	var outcome: PlayableBoard.ActionOutcome = _session.drag_stack(PIECE_ONE_START, Vector2i(1, 6))

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.MOVED)
	assert_that(_session.get_board().get_piece_position(1)).is_equal(Vector2i(1, 6))


## Dragging clears any selection once the move is applied.
func test_drag_stack_clears_selection() -> void:
	_session.press_square(PIECE_THREE_START)

	_session.drag_stack(PIECE_ONE_START, Vector2i(1, 6))

	assert_bool(_session.has_selection()).is_false()


## Dragging from an empty square or dropping back on the origin does nothing.
func test_drag_stack_ignores_empty_origin_and_same_square() -> void:
	assert_int(_session.drag_stack(Vector2i(3, 3), Vector2i(5, 5))).is_equal(PlayableBoard.ActionOutcome.IGNORED)
	assert_int(_session.drag_stack(PIECE_ONE_START, PIECE_ONE_START)).is_equal(PlayableBoard.ActionOutcome.IGNORED)
	assert_int(_state_change_count).is_equal(0)


## A drag rejected by the rules leaves the stack in place.
func test_rejected_drag_keeps_stack() -> void:
	var rejecting_session: GameSession = GameSession.new(RejectAllRules.new(), _create_fixture_board)

	var outcome: PlayableBoard.ActionOutcome = rejecting_session.drag_stack(PIECE_ONE_START, Vector2i(5, 5))

	assert_int(outcome).is_equal(PlayableBoard.ActionOutcome.REJECTED)
	assert_that(rejecting_session.get_board().get_piece_position(1)).is_equal(PIECE_ONE_START)


## The selected square follows the selected piece.
func test_selected_coord_follows_selection() -> void:
	assert_that(_session.get_selected_coord()).is_equal(BoardCoord.NONE)

	_session.press_square(PIECE_TWO_START)

	assert_that(_session.get_selected_coord()).is_equal(PIECE_TWO_START)


## The simulator uses direct moves, so it never plans a step path.
func test_has_no_step_paths() -> void:
	assert_bool(_session.uses_step_paths()).is_false()
	assert_array(_session.get_planned_path()).is_empty()


## Only squares holding pieces can start a drag.
func test_can_drag_only_occupied_squares() -> void:
	assert_bool(_session.can_drag_from(PIECE_ONE_START)).is_true()
	assert_bool(_session.can_drag_from(Vector2i(3, 3))).is_false()


## Reset restores the initial position and clears the selection.
func test_reset_restores_initial_position() -> void:
	_session.press_square(PIECE_ONE_START)
	_session.press_square(PIECE_TWO_START)
	_session.press_square(PIECE_THREE_START)

	_session.reset()

	var board: BoardState = _session.get_board()
	assert_bool(_session.has_selection()).is_false()
	assert_that(board.get_piece_position(1)).is_equal(PIECE_ONE_START)
	assert_that(board.get_piece_position(2)).is_equal(PIECE_TWO_START)
	assert_that(board.get_piece_position(3)).is_equal(PIECE_THREE_START)
	assert_int(board.get_stack_height(PIECE_TWO_START)).is_equal(1)


## Moves pieces 1 and 3 onto piece 2, leaving the stack [2, 1, 3].
func _stack_pieces_one_and_three_on_piece_two() -> void:
	_session.press_square(PIECE_ONE_START)
	_session.press_square(PIECE_TWO_START)
	_session.press_square(PIECE_THREE_START)
	_session.press_square(PIECE_TWO_START)
	assert_that(_session.get_board().get_stack_at(PIECE_TWO_START)).is_equal(PackedInt32Array([2, 1, 3]))


## Counts state change notifications.
func _on_state_changed() -> void:
	_state_change_count += 1


## Builds a board with pieces 1 to 4 on a1, c1, e1 and g1.
static func _create_fixture_board() -> BoardState:
	var board: BoardState = BoardState.new()
	var squares: Array[Vector2i] = [PIECE_ONE_START, PIECE_TWO_START, PIECE_THREE_START, Vector2i(6, 0)]
	for index: int in squares.size():
		board.place_piece(Piece.new(index + 1), squares[index])
	return board


## Test double that accepts any move whose destination is on the board.
class AcceptInsideBoardRules:
	extends MoveRules

	## Accepts the move unless the destination is outside the board.
	func validate(_board: BoardState, move: Move) -> Verdict:
		if not BoardCoord.is_inside(move.destination):
			return Verdict.OUT_OF_BOUNDS
		return Verdict.ACCEPTED


## Test double that rejects every move.
class RejectAllRules:
	extends MoveRules

	## Always rejects the move as out of bounds.
	func validate(_board: BoardState, _move: Move) -> Verdict:
		return Verdict.OUT_OF_BOUNDS
