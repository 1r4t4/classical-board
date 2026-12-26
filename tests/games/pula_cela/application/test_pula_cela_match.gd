extends GdUnitTestSuite
## Tests for [PulaCelaMatch]: turns, steps, chained jumps, stopping, win,
## undo and reset.

const Boards: GDScript = preload("res://tests/games/pula_cela/pula_cela_test_boards.gd")
const DARK: Piece.Side = Piece.Side.DARK
const LIGHT: Piece.Side = Piece.Side.LIGHT

var _match: PulaCelaMatch
var _game_over_results: Array[PulaCelaOutcome.Result] = []


## Starts a match from the standard position before each test.
func before_test() -> void:
	_game_over_results.clear()
	_match = _create_match(PulaCelaSetup.create_board)


## Dark moves first in an ongoing match with nothing to undo.
func test_starts_with_dark_to_move() -> void:
	assert_int(_match.get_side_to_move()).is_equal(DARK)
	assert_bool(_match.is_over()).is_false()
	assert_bool(_match.can_undo()).is_false()


## Selecting a piece and clicking a neighbour steps there and passes the
## turn.
func test_click_step_passes_turn() -> void:
	assert_int(_match.press_square(Vector2i(2, 2))).is_equal(PlayableBoard.ActionOutcome.SELECTED)
	assert_array(_match.get_destinations()).contains([Vector2i(3, 3), Vector2i(2, 3)])

	assert_int(_match.press_square(Vector2i(3, 3))).is_equal(PlayableBoard.ActionOutcome.MOVED)

	assert_int(PulaCelaSetup.side_at(_match.get_board(), Vector2i(3, 3))).is_equal(DARK)
	assert_int(_match.get_side_to_move()).is_equal(LIGHT)


## Opponent pieces can be neither selected nor dragged.
func test_opponent_pieces_are_ignored() -> void:
	assert_int(_match.press_square(Vector2i(5, 5))).is_equal(PlayableBoard.ActionOutcome.IGNORED)
	assert_bool(_match.can_drag_from(Vector2i(5, 5))).is_false()
	assert_int(_match.drag_piece(Vector2i(5, 5), Vector2i(4, 4))).is_equal(PlayableBoard.ActionOutcome.IGNORED)


## A step onto an occupied square is rejected and keeps the selection.
func test_step_onto_occupied_square_is_rejected() -> void:
	_match = _create_match(Boards.factory({Vector2i(2, 2): DARK, Vector2i(1, 2): LIGHT, Vector2i(7, 7): LIGHT}))
	_match.press_square(Vector2i(2, 2))

	assert_int(_match.press_square(Vector2i(1, 2))).is_equal(PlayableBoard.ActionOutcome.REJECTED)
	assert_int(_match.get_last_verdict()).is_equal(MoveRules.Verdict.SQUARE_OCCUPIED)
	assert_that(_match.get_selected_coord()).is_equal(Vector2i(2, 2))


## Dragging a piece to a neighbour moves it.
func test_drag_step() -> void:
	assert_int(_match.drag_piece(Vector2i(2, 2), Vector2i(3, 3))).is_equal(PlayableBoard.ActionOutcome.MOVED)
	assert_int(PulaCelaSetup.side_at(_match.get_board(), Vector2i(3, 3))).is_equal(DARK)


## A jump leaves the jumped piece in place. When the only further jump
## would go back to where the piece came from, the turn ends by itself.
func test_jump_ends_turn_when_only_going_back_is_left() -> void:
	_match = _create_match(Boards.factory({Vector2i(1, 1): DARK, Vector2i(2, 1): LIGHT, Vector2i(7, 7): LIGHT}))

	assert_int(_match.drag_piece(Vector2i(1, 1), Vector2i(3, 1))).is_equal(PlayableBoard.ActionOutcome.MOVED)

	assert_int(PulaCelaSetup.side_at(_match.get_board(), Vector2i(3, 1))).is_equal(DARK)
	assert_int(PulaCelaSetup.side_at(_match.get_board(), Vector2i(2, 1))).is_equal(LIGHT)
	assert_bool(_match.is_jumping()).is_false()
	assert_int(_match.get_side_to_move()).is_equal(LIGHT)


## A jump sequence stays open while a jump other than going back exists;
## going back is rejected, and stopping ends the turn.
func test_jump_sequence_stays_open_and_rejects_going_back() -> void:
	_match = _create_match(Boards.factory({
		Vector2i(1, 1): DARK, Vector2i(2, 1): LIGHT, Vector2i(3, 2): DARK, Vector2i(7, 7): LIGHT,
	}))

	assert_int(_match.drag_piece(Vector2i(1, 1), Vector2i(3, 1))).is_equal(PlayableBoard.ActionOutcome.PATH_CHANGED)
	assert_array(_match.get_destinations()).contains_exactly([Vector2i(3, 3)])
	assert_int(_match.press_square(Vector2i(1, 1))).is_equal(PlayableBoard.ActionOutcome.REJECTED)
	assert_int(_match.get_last_verdict()).is_equal(MoveRules.Verdict.INVALID_JUMP)
	assert_int(PulaCelaSetup.side_at(_match.get_board(), Vector2i(3, 1))).is_equal(DARK)

	assert_int(_match.stop_jumping()).is_equal(PlayableBoard.ActionOutcome.MOVED)
	assert_int(_match.get_side_to_move()).is_equal(LIGHT)


## Stopping is only possible during a jump sequence.
func test_stop_without_jump_sequence_is_ignored() -> void:
	assert_int(_match.stop_jumping()).is_equal(PlayableBoard.ActionOutcome.IGNORED)
	assert_int(_match.get_side_to_move()).is_equal(DARK)


## After a jump the player may chain another jump in a new direction; the
## turn ends by itself once only going back would be left.
	_match = _create_match(Boards.factory({
		Vector2i(1, 1): DARK, Vector2i(2, 1): LIGHT, Vector2i(3, 2): DARK, Vector2i(0, 1): LIGHT, Vector2i(7, 7): LIGHT,
	}))
	_match.press_square(Vector2i(1, 1))

	assert_int(_match.press_square(Vector2i(3, 1))).is_equal(PlayableBoard.ActionOutcome.PATH_CHANGED)
	assert_bool(_match.is_jumping()).is_true()
	assert_array(_match.get_destinations()).contains_exactly([Vector2i(3, 3)])
	assert_int(_match.get_side_to_move()).is_equal(DARK)

	assert_int(_match.press_square(Vector2i(3, 3))).is_equal(PlayableBoard.ActionOutcome.MOVED)

	assert_int(PulaCelaSetup.side_at(_match.get_board(), Vector2i(3, 3))).is_equal(DARK)
	assert_bool(_match.is_jumping()).is_false()
	assert_int(_match.get_side_to_move()).is_equal(LIGHT)


## A sequence can stop after its first jump even when more jumps exist.
func test_stop_after_first_jump_of_sequence() -> void:
	_match = _create_match(Boards.factory({
		Vector2i(1, 1): DARK, Vector2i(2, 1): LIGHT, Vector2i(3, 2): DARK, Vector2i(7, 7): LIGHT,
	}))
	_match.drag_piece(Vector2i(1, 1), Vector2i(3, 1))

	assert_int(_match.stop_jumping()).is_equal(PlayableBoard.ActionOutcome.MOVED)
	assert_int(_match.get_side_to_move()).is_equal(LIGHT)


## During a jump sequence, a step or another piece is not accepted.
func test_jump_sequence_rejects_non_jumps() -> void:
	_match = _create_match(Boards.factory({
		Vector2i(1, 1): DARK, Vector2i(2, 1): LIGHT, Vector2i(3, 2): DARK, Vector2i(0, 0): DARK, Vector2i(7, 7): LIGHT,
	}))
	_match.drag_piece(Vector2i(1, 1), Vector2i(3, 1))

	assert_int(_match.press_square(Vector2i(4, 1))).is_equal(PlayableBoard.ActionOutcome.REJECTED)
	assert_int(_match.get_last_verdict()).is_equal(MoveRules.Verdict.INVALID_JUMP)
	assert_int(_match.press_square(Vector2i(0, 0))).is_equal(PlayableBoard.ActionOutcome.REJECTED)
	assert_bool(_match.can_drag_from(Vector2i(0, 0))).is_false()
	assert_int(_match.cancel_selection()).is_equal(PlayableBoard.ActionOutcome.IGNORED)


## A full jump sequence sent as one move is applied.
func test_try_move_jump_sequence() -> void:
	_match = _create_match(Boards.factory({Vector2i(1, 1): DARK, Vector2i(2, 1): LIGHT, Vector2i(4, 2): LIGHT, Vector2i(7, 7): LIGHT}))
	var piece_id: int = _match.get_board().get_top_piece_id(Vector2i(1, 1))
	var steps: Array[Vector2i] = [Vector2i(3, 1), Vector2i(5, 3)]

	assert_int(_match.try_move(Move.along_path(PackedInt32Array([piece_id]), Vector2i(1, 1), steps))).is_equal(MoveRules.Verdict.ACCEPTED)
	assert_int(PulaCelaSetup.side_at(_match.get_board(), Vector2i(5, 3))).is_equal(DARK)


## Filling the target quadrant with at least one own piece wins.
func test_dominating_target_wins() -> void:
	var target: Array[Vector2i] = PulaCelaSetup.target_quadrant(DARK)
	var pieces: Dictionary = Boards.with_fill({}, target, LIGHT)
	pieces.erase(Vector2i(5, 5))
	pieces[Vector2i(4, 4)] = DARK
	pieces[Vector2i(0, 7)] = LIGHT
	_match = _create_match(Boards.factory(pieces))

	_match.drag_piece(Vector2i(4, 4), Vector2i(5, 5))

	assert_int(_match.get_result()).is_equal(PulaCelaOutcome.Result.DARK_WINS)
	assert_array(_game_over_results).contains_exactly([PulaCelaOutcome.Result.DARK_WINS])
	assert_int(_match.press_square(Vector2i(0, 7))).is_equal(PlayableBoard.ActionOutcome.IGNORED)


## A target quadrant with an empty square does not win.
func test_incomplete_target_does_not_win() -> void:
	var target: Array[Vector2i] = PulaCelaSetup.target_quadrant(DARK)
	var pieces: Dictionary = Boards.with_fill({}, target, DARK)
	pieces.erase(Vector2i(5, 5))
	pieces.erase(Vector2i(6, 5))
	pieces[Vector2i(4, 4)] = DARK
	pieces[Vector2i(0, 7)] = LIGHT
	_match = _create_match(Boards.factory(pieces))

	_match.drag_piece(Vector2i(4, 4), Vector2i(5, 5))

	assert_bool(_match.is_over()).is_false()


## Undo reverts whole turns, including a chained jump sequence.
func test_undo_reverts_turns() -> void:
	_match = _create_match(Boards.factory({
		Vector2i(1, 1): DARK, Vector2i(2, 1): LIGHT, Vector2i(3, 2): DARK, Vector2i(0, 1): LIGHT, Vector2i(7, 7): LIGHT,
	}))
	_match.drag_piece(Vector2i(1, 1), Vector2i(3, 1))
	_match.press_square(Vector2i(3, 3))
	_match.drag_piece(Vector2i(7, 7), Vector2i(6, 6))

	assert_bool(_match.undo()).is_true()
	assert_int(_match.get_side_to_move()).is_equal(LIGHT)
	assert_bool(_match.undo()).is_true()
	assert_int(PulaCelaSetup.side_at(_match.get_board(), Vector2i(1, 1))).is_equal(DARK)
	assert_int(_match.get_side_to_move()).is_equal(DARK)
	assert_bool(_match.undo()).is_false()


## Undo during a jump sequence cancels it and restores the turn.
func test_undo_during_jump_sequence() -> void:
	_match = _create_match(Boards.factory({
		Vector2i(1, 1): DARK, Vector2i(2, 1): LIGHT, Vector2i(3, 2): DARK, Vector2i(0, 1): LIGHT, Vector2i(7, 7): LIGHT,
	}))
	_match.drag_piece(Vector2i(1, 1), Vector2i(3, 1))
	assert_bool(_match.is_jumping()).is_true()

	_match.undo()

	assert_bool(_match.is_jumping()).is_false()
	assert_int(PulaCelaSetup.side_at(_match.get_board(), Vector2i(1, 1))).is_equal(DARK)


## Undo after the end of the match resumes it.
func test_undo_after_game_over_resumes() -> void:
	var target: Array[Vector2i] = PulaCelaSetup.target_quadrant(DARK)
	var pieces: Dictionary = Boards.with_fill({}, target, DARK)
	pieces.erase(Vector2i(5, 5))
	pieces[Vector2i(4, 4)] = DARK
	pieces[Vector2i(0, 7)] = LIGHT
	_match = _create_match(Boards.factory(pieces))
	_match.drag_piece(Vector2i(4, 4), Vector2i(5, 5))

	_match.undo()

	assert_bool(_match.is_over()).is_false()


## Reset restores the start position and clears the history.
func test_reset_restores_start() -> void:
	_match.drag_piece(Vector2i(2, 2), Vector2i(3, 3))

	_match.reset()

	assert_int(_match.get_side_to_move()).is_equal(DARK)
	assert_bool(_match.can_undo()).is_false()
	assert_int(PulaCelaSetup.side_at(_match.get_board(), Vector2i(2, 2))).is_equal(DARK)


## Creates a match from [param board_factory] and records game_over results.
func _create_match(board_factory: Callable) -> PulaCelaMatch:
	var pula_cela_match: PulaCelaMatch = PulaCelaMatch.new(board_factory)
	pula_cela_match.game_over.connect(_on_game_over)
	return pula_cela_match


## Records a finished match result.
func _on_game_over(result: PulaCelaOutcome.Result) -> void:
	_game_over_results.append(result)
