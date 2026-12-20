extends GdUnitTestSuite
## Tests for [GameSession] selection, movement, stacking and reset.

const PIECE_ONE_START: Vector2i = Vector2i(0, 0)
const PIECE_TWO_START: Vector2i = Vector2i(2, 0)
const PIECE_THREE_START: Vector2i = Vector2i(4, 0)

var _session: GameSession
var _state_change_count: int


## Creates a sandbox session and starts counting state notifications.
func before_test() -> void:
	_session = GameSession.new(SandboxMoveRules.new(), SandboxSetup.create_board)
	_state_change_count = 0
	_session.state_changed.connect(_on_state_changed)


## The session starts with the sandbox position and no selection.
func test_starts_with_initial_board_and_no_selection() -> void:
	assert_bool(_session.has_selection()).is_false()
	assert_int(_session.get_selected_piece_id()).is_equal(Piece.NO_ID)
	assert_array(_session.get_board().get_piece_ids()).contains_exactly([1, 2, 3, 4])


## Pressing a square with a piece selects it.
func test_press_on_piece_selects_it() -> void:
	var outcome: GameSession.PressOutcome = _session.press_square(PIECE_ONE_START)

	assert_int(outcome).is_equal(GameSession.PressOutcome.SELECTED)
	assert_int(_session.get_selected_piece_id()).is_equal(1)
	assert_int(_state_change_count).is_equal(1)


## Pressing an empty square without a selection does nothing.
func test_press_on_empty_square_without_selection_is_ignored() -> void:
	var outcome: GameSession.PressOutcome = _session.press_square(Vector2i(3, 3))

	assert_int(outcome).is_equal(GameSession.PressOutcome.IGNORED)
	assert_bool(_session.has_selection()).is_false()
	assert_int(_state_change_count).is_equal(0)


## Presses outside the board are ignored.
func test_press_outside_board_is_ignored() -> void:
	_session.press_square(PIECE_ONE_START)

	var outcome: GameSession.PressOutcome = _session.press_square(Vector2i(9, 9))

	assert_int(outcome).is_equal(GameSession.PressOutcome.IGNORED)
	assert_int(_session.get_selected_piece_id()).is_equal(1)


## Selecting then pressing an empty square moves the piece there.
func test_second_press_moves_piece_to_empty_square() -> void:
	_session.press_square(PIECE_ONE_START)

	var outcome: GameSession.PressOutcome = _session.press_square(Vector2i(5, 4))

	assert_int(outcome).is_equal(GameSession.PressOutcome.MOVED)
	assert_that(_session.get_board().get_piece_position(1)).is_equal(Vector2i(5, 4))
	assert_bool(_session.has_selection()).is_false()


## Pieces can move to light squares.
func test_moves_piece_to_light_square() -> void:
	_session.press_square(PIECE_ONE_START)

	var outcome: GameSession.PressOutcome = _session.press_square(Vector2i(1, 0))

	assert_int(outcome).is_equal(GameSession.PressOutcome.MOVED)
	assert_that(_session.get_board().get_piece_position(1)).is_equal(Vector2i(1, 0))


## Moving onto another piece stacks the moved piece on top.
func test_moving_onto_occupied_square_stacks_piece() -> void:
	_session.press_square(PIECE_ONE_START)

	var outcome: GameSession.PressOutcome = _session.press_square(PIECE_TWO_START)

	assert_int(outcome).is_equal(GameSession.PressOutcome.MOVED)
	assert_that(_session.get_board().get_stack_at(PIECE_TWO_START)).is_equal(PackedInt32Array([2, 1]))


## Repeated presses on a stacked square walk down the stack and then deselect.
func test_pressing_selected_stack_cycles_from_top_to_bottom_then_deselects() -> void:
	_stack_pieces_one_and_three_on_piece_two()

	assert_int(_session.press_square(PIECE_TWO_START)).is_equal(GameSession.PressOutcome.SELECTED)
	assert_int(_session.get_selected_piece_id()).is_equal(3)
	assert_int(_session.press_square(PIECE_TWO_START)).is_equal(GameSession.PressOutcome.SELECTED)
	assert_int(_session.get_selected_piece_id()).is_equal(1)
	assert_int(_session.press_square(PIECE_TWO_START)).is_equal(GameSession.PressOutcome.SELECTED)
	assert_int(_session.get_selected_piece_id()).is_equal(2)
	assert_int(_session.press_square(PIECE_TWO_START)).is_equal(GameSession.PressOutcome.DESELECTED)
	assert_bool(_session.has_selection()).is_false()


## A piece from the middle of a stack can be moved out of it.
func test_moving_piece_out_of_middle_of_stack() -> void:
	_stack_pieces_one_and_three_on_piece_two()
	_session.press_square(PIECE_TWO_START)
	_session.press_square(PIECE_TWO_START)

	var outcome: GameSession.PressOutcome = _session.press_square(Vector2i(7, 7))

	assert_int(outcome).is_equal(GameSession.PressOutcome.MOVED)
	assert_that(_session.get_board().get_piece_position(1)).is_equal(Vector2i(7, 7))
	assert_that(_session.get_board().get_stack_at(PIECE_TWO_START)).is_equal(PackedInt32Array([2, 3]))


## Pressing the square of a lone selected piece deselects it.
func test_pressing_selected_single_piece_deselects_it() -> void:
	_session.press_square(PIECE_ONE_START)

	var outcome: GameSession.PressOutcome = _session.press_square(PIECE_ONE_START)

	assert_int(outcome).is_equal(GameSession.PressOutcome.DESELECTED)
	assert_bool(_session.has_selection()).is_false()
	assert_that(_session.get_board().get_piece_position(1)).is_equal(PIECE_ONE_START)


## Cancel clears an existing selection and ignores a missing one.
func test_cancel_selection() -> void:
	assert_int(_session.cancel_selection()).is_equal(GameSession.PressOutcome.IGNORED)
	_session.press_square(PIECE_ONE_START)

	assert_int(_session.cancel_selection()).is_equal(GameSession.PressOutcome.DESELECTED)
	assert_bool(_session.has_selection()).is_false()


## Rejected moves leave the board untouched and expose the verdict.
func test_try_move_rejects_invalid_move_without_changing_board() -> void:
	var verdict: MoveRules.Verdict = _session.try_move(Move.new(1, PIECE_ONE_START, Vector2i(8, 8)))

	assert_int(verdict).is_equal(MoveRules.Verdict.OUT_OF_BOUNDS)
	assert_int(_session.get_last_verdict()).is_equal(MoveRules.Verdict.OUT_OF_BOUNDS)
	assert_that(_session.get_board().get_piece_position(1)).is_equal(PIECE_ONE_START)


## A press that the rules reject keeps the selection so the user can retry.
func test_rejected_press_keeps_selection() -> void:
	var rejecting_session: GameSession = GameSession.new(RejectAllRules.new(), SandboxSetup.create_board)
	rejecting_session.press_square(PIECE_ONE_START)

	var outcome: GameSession.PressOutcome = rejecting_session.press_square(Vector2i(3, 3))

	assert_int(outcome).is_equal(GameSession.PressOutcome.REJECTED)
	assert_int(rejecting_session.get_selected_piece_id()).is_equal(1)
	assert_that(rejecting_session.get_board().get_piece_position(1)).is_equal(PIECE_ONE_START)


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


## Test double that rejects every move.
class RejectAllRules:
	extends MoveRules

	## Always rejects the move as out of bounds.
	func validate(_board: BoardState, _move: Move) -> Verdict:
		return Verdict.OUT_OF_BOUNDS
