extends GdUnitTestSuite
## Tests for [TowerMatch]: turns, step planning by clicks, drag paths,
## stacking along the way, development, end of game, undo and reset.

const Boards: GDScript = preload("res://tests/games/tower/tower_test_boards.gd")
const DARK: Piece.Side = Piece.Side.DARK
const LIGHT: Piece.Side = Piece.Side.LIGHT
const D2: Vector2i = Vector2i(3, 1)
const D3: Vector2i = Vector2i(3, 2)
const D4: Vector2i = Vector2i(3, 3)
const D5: Vector2i = Vector2i(3, 4)
const C2: Vector2i = Vector2i(2, 1)
const D7: Vector2i = Vector2i(3, 6)
const D6: Vector2i = Vector2i(3, 5)

var _match: TowerMatch
var _game_over_results: Array[TowerOutcome.Result] = []


## Starts a match from the standard position before each test.
func before_test() -> void:
	_game_over_results.clear()
	_match = _create_match(TowerSetup.create_board)


## Dark moves first in an ongoing match with nothing to undo.
func test_starts_with_dark_to_move() -> void:
	assert_int(_match.get_side_to_move()).is_equal(DARK)
	assert_bool(_match.is_over()).is_false()
	assert_bool(_match.can_undo()).is_false()
	assert_array(_match.get_forced_rows()).is_empty()
	assert_bool(_match.uses_step_paths()).is_true()


## Selecting a tower and clicking three steps plays the move and passes the
## turn; the first two clicks only extend the planned path.
func test_three_clicked_steps_play_the_move() -> void:
	assert_int(_match.press_square(D2)).is_equal(PlayableBoard.ActionOutcome.SELECTED)
	assert_int(_match.press_square(D3)).is_equal(PlayableBoard.ActionOutcome.PATH_CHANGED)
	assert_int(_match.press_square(D4)).is_equal(PlayableBoard.ActionOutcome.PATH_CHANGED)
	assert_array(_match.get_planned_path()).contains_exactly([D3, D4])

	assert_int(_match.press_square(D5)).is_equal(PlayableBoard.ActionOutcome.MOVED)

	assert_int(_match.get_board().get_stack_height(D5)).is_equal(1)
	assert_int(_match.get_board().get_stack_height(D2)).is_equal(0)
	assert_int(_match.get_side_to_move()).is_equal(LIGHT)
	assert_array(_match.get_planned_path()).is_empty()
	assert_that(_match.get_selected_coord()).is_equal(BoardCoord.NONE)


## Clicking the current end of the path removes the last step.
func test_click_path_end_removes_last_step() -> void:
	_match.press_square(D2)
	_match.press_square(D3)
	_match.press_square(D4)

	assert_int(_match.press_square(D4)).is_equal(PlayableBoard.ActionOutcome.PATH_CHANGED)
	assert_array(_match.get_planned_path()).contains_exactly([D3])


## Clicking the selected tower before any step deselects it.
func test_click_selected_tower_deselects() -> void:
	_match.press_square(D2)
	assert_int(_match.press_square(D2)).is_equal(PlayableBoard.ActionOutcome.DESELECTED)
	assert_that(_match.get_selected_coord()).is_equal(BoardCoord.NONE)


## Clicking a distant own tower before any step switches the selection.
func test_click_distant_own_tower_switches_selection() -> void:
	_match.press_square(D2)
	assert_int(_match.press_square(Vector2i(6, 1))).is_equal(PlayableBoard.ActionOutcome.SELECTED)
	assert_that(_match.get_selected_coord()).is_equal(Vector2i(6, 1))


## A step to a square that is not a neighbour is rejected and the path kept.
func test_non_neighbouring_step_is_rejected() -> void:
	_match.press_square(D2)
	_match.press_square(D3)

	assert_int(_match.press_square(D5)).is_equal(PlayableBoard.ActionOutcome.REJECTED)
	assert_int(_match.get_last_verdict()).is_equal(MoveRules.Verdict.TOO_FAR)
	assert_array(_match.get_planned_path()).contains_exactly([D3])


## A third step ending on the origin is rejected and removed, so another
## final step can be chosen.
func test_third_step_back_to_origin_is_rejected() -> void:
	_match.press_square(D2)
	_match.press_square(D3)
	_match.press_square(Vector2i(4, 2))

	assert_int(_match.press_square(D2)).is_equal(PlayableBoard.ActionOutcome.REJECTED)
	assert_int(_match.get_last_verdict()).is_equal(MoveRules.Verdict.SAME_SQUARE)
	assert_array(_match.get_planned_path()).contains_exactly([D3, Vector2i(4, 2)])
	assert_int(_match.get_side_to_move()).is_equal(DARK)


## Opponent towers can be neither selected nor dragged.
func test_opponent_towers_are_ignored() -> void:
	assert_int(_match.press_square(D7)).is_equal(PlayableBoard.ActionOutcome.IGNORED)
	assert_bool(_match.can_drag_from(D7)).is_false()
	assert_int(_match.drag_path(D7, _steps([D6, Vector2i(3, 4), Vector2i(3, 3)]))).is_equal(PlayableBoard.ActionOutcome.IGNORED)
	assert_int(_match.get_board().get_stack_height(D7)).is_equal(1)


## Dragging through three squares plays the move.
func test_drag_path_plays_the_move() -> void:
	assert_int(_match.drag_path(D2, _steps([D3, D4, D5]))).is_equal(PlayableBoard.ActionOutcome.MOVED)
	assert_int(_match.get_board().get_stack_height(D5)).is_equal(1)
	assert_int(_match.get_side_to_move()).is_equal(LIGHT)


## A drag that does not walk exactly three steps is rejected.
func test_drag_with_wrong_step_count_is_rejected() -> void:
	assert_int(_match.drag_path(D2, _steps([D3, D4]))).is_equal(PlayableBoard.ActionOutcome.REJECTED)
	assert_int(_match.get_last_verdict()).is_equal(MoveRules.Verdict.WRONG_STEP_COUNT)
	assert_int(_match.get_board().get_stack_height(D2)).is_equal(1)


## The tower picks up every stack it steps on and keeps command of them.
func test_tower_collects_stacks_along_the_path() -> void:
	_match = _create_match(Boards.factory({
		Vector2i(0, 0): [DARK],
		Vector2i(1, 1): [LIGHT],
		Vector2i(2, 2): [DARK],
		Vector2i(7, 7): [LIGHT],
		Vector2i(6, 7): [LIGHT],
	}))

	_match.drag_path(Vector2i(0, 0), _steps([Vector2i(1, 1), Vector2i(2, 2), Vector2i(3, 3)]))

	assert_int(_match.get_board().get_stack_height(Vector2i(3, 3))).is_equal(3)
	assert_int(TowerBoard.owner_at(_match.get_board(), Vector2i(3, 3))).is_equal(DARK)
	for emptied: Vector2i in [Vector2i(0, 0), Vector2i(1, 1), Vector2i(2, 2)]:
		assert_int(_match.get_board().get_stack_height(emptied)).is_equal(0)


## Completing a row forces the next own move to end ahead of it.
func test_completing_a_row_forces_development() -> void:
	_match = _create_match(Boards.factory(_development_stacks()))
	_match.drag_path(Vector2i(7, 0), _steps([Vector2i(6, 0), Vector2i(7, 0), Vector2i(7, 1)]))
	_match.drag_path(Vector2i(0, 6), _steps([Vector2i(0, 5), Vector2i(0, 4), Vector2i(0, 5)]))

	assert_that(_match.get_forced_rows()).is_equal(PackedInt32Array([1]))
	assert_int(_match.drag_path(Vector2i(7, 1), _steps([Vector2i(7, 0), Vector2i(6, 0), Vector2i(7, 0)]))).is_equal(PlayableBoard.ActionOutcome.REJECTED)
	assert_int(_match.get_last_verdict()).is_equal(MoveRules.Verdict.FORCED_MOVE_PENDING)
	assert_int(_match.drag_path(D2, _steps([D3, D4, D3]))).is_equal(PlayableBoard.ActionOutcome.MOVED)
	_match.drag_path(Vector2i(0, 5), _steps([Vector2i(0, 4), Vector2i(0, 3), Vector2i(0, 4)]))
	assert_array(_match.get_forced_rows()).is_empty()


## The obligation lapses when no tower of the row has a row ahead.
func test_development_lapses_on_far_edge() -> void:
	var stacks: Dictionary = {Vector2i(7, 6): [DARK], Vector2i(0, 0): [LIGHT], Vector2i(7, 0): [LIGHT]}
	for column: int in range(0, 7):
		stacks[Vector2i(column, 7)] = [DARK]
	_match = _create_match(Boards.factory(stacks))
	_match.drag_path(Vector2i(7, 6), _steps([Vector2i(6, 6), Vector2i(7, 6), Vector2i(7, 7)]))
	_match.drag_path(Vector2i(0, 0), _steps([Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 1)]))

	assert_array(_match.get_forced_rows()).is_empty()
	assert_int(_match.drag_path(Vector2i(0, 7), _steps([Vector2i(0, 6), Vector2i(0, 5), Vector2i(0, 6)]))).is_equal(PlayableBoard.ActionOutcome.MOVED)


## Collecting the last opponent tower wins and emits game_over once.
func test_collecting_last_tower_wins() -> void:
	_match = _create_match(Boards.factory({Vector2i(0, 0): [DARK], Vector2i(5, 5): [DARK], Vector2i(1, 1): [LIGHT]}))

	_match.drag_path(Vector2i(0, 0), _steps([Vector2i(1, 1), Vector2i(1, 2), Vector2i(1, 3)]))

	assert_int(_match.get_result()).is_equal(TowerOutcome.Result.DARK_WINS)
	assert_array(_game_over_results).contains_exactly([TowerOutcome.Result.DARK_WINS])
	assert_bool(_match.can_drag_from(Vector2i(1, 3))).is_false()
	assert_int(_match.press_square(Vector2i(5, 5))).is_equal(PlayableBoard.ActionOutcome.IGNORED)


## Reaching one tower each ends the match in favour of the taller tower.
func test_one_tower_each_taller_tower_wins() -> void:
	_match = _create_match(Boards.factory({Vector2i(0, 0): [DARK], Vector2i(0, 1): [DARK], Vector2i(7, 7): [LIGHT]}))

	_match.drag_path(Vector2i(0, 0), _steps([Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3)]))

	assert_int(_match.get_result()).is_equal(TowerOutcome.Result.DARK_WINS)
	assert_array(_game_over_results).contains_exactly([TowerOutcome.Result.DARK_WINS])


## Reaching one tower each with equal heights ends in a draw.
func test_one_tower_each_equal_height_draws() -> void:
	_match = _create_match(Boards.factory({Vector2i(0, 0): [DARK], Vector2i(0, 1): [DARK], Vector2i(7, 7): [LIGHT, LIGHT]}))

	_match.drag_path(Vector2i(0, 0), _steps([Vector2i(0, 1), Vector2i(0, 2), Vector2i(0, 3)]))

	assert_int(_match.get_result()).is_equal(TowerOutcome.Result.DRAW)
	assert_array(_game_over_results).contains_exactly([TowerOutcome.Result.DRAW])


## Undo walks back one move at a time, restoring board and turn.
func test_undo_is_progressive() -> void:
	_match.drag_path(D2, _steps([D3, D4, D5]))
	_match.drag_path(D7, _steps([D6, Vector2i(3, 4), D6]))

	assert_bool(_match.undo()).is_true()
	assert_int(_match.get_side_to_move()).is_equal(LIGHT)
	assert_int(_match.get_board().get_stack_height(D7)).is_equal(1)
	assert_int(_match.get_board().get_stack_height(D5)).is_equal(1)

	assert_bool(_match.undo()).is_true()
	assert_int(_match.get_side_to_move()).is_equal(DARK)
	assert_int(_match.get_board().get_stack_height(D2)).is_equal(1)
	assert_bool(_match.undo()).is_false()


## Undo also restores a pending development obligation.
func test_undo_restores_obligation() -> void:
	_match = _create_match(Boards.factory(_development_stacks()))
	_match.drag_path(Vector2i(7, 0), _steps([Vector2i(6, 0), Vector2i(7, 0), Vector2i(7, 1)]))
	_match.drag_path(Vector2i(0, 6), _steps([Vector2i(0, 5), Vector2i(0, 4), Vector2i(0, 5)]))
	_match.drag_path(D2, _steps([D3, D4, D3]))

	_match.undo()

	assert_that(_match.get_forced_rows()).is_equal(PackedInt32Array([1]))


## Undo after the end of the match resumes it.
func test_undo_after_game_over_resumes() -> void:
	_match = _create_match(Boards.factory({Vector2i(0, 0): [DARK], Vector2i(5, 5): [DARK], Vector2i(1, 1): [LIGHT]}))
	_match.drag_path(Vector2i(0, 0), _steps([Vector2i(1, 1), Vector2i(1, 2), Vector2i(1, 3)]))

	_match.undo()

	assert_bool(_match.is_over()).is_false()
	assert_int(_match.get_side_to_move()).is_equal(DARK)


## Undo and cancel drop any planned steps.
func test_undo_and_cancel_clear_planned_path() -> void:
	_match.drag_path(D2, _steps([D3, D4, D5]))
	_match.press_square(D7)
	_match.press_square(D6)

	assert_int(_match.cancel_selection()).is_equal(PlayableBoard.ActionOutcome.DESELECTED)
	assert_array(_match.get_planned_path()).is_empty()

	_match.press_square(D7)
	_match.press_square(D6)
	_match.undo()
	assert_array(_match.get_planned_path()).is_empty()
	assert_that(_match.get_selected_coord()).is_equal(BoardCoord.NONE)


## Reset restores the start position and clears the history.
func test_reset_restores_start() -> void:
	_match.drag_path(D2, _steps([D3, D4, D5]))
	_match.press_square(D7)

	_match.reset()

	assert_int(_match.get_side_to_move()).is_equal(DARK)
	assert_bool(_match.can_undo()).is_false()
	assert_int(_match.get_board().get_stack_height(D2)).is_equal(1)
	assert_that(_match.get_selected_coord()).is_equal(BoardCoord.NONE)


## Creates a match from [param board_factory] and records game_over results.
func _create_match(board_factory: Callable) -> TowerMatch:
	var tower_match: TowerMatch = TowerMatch.new(board_factory)
	tower_match.game_over.connect(_on_game_over)
	return tower_match


## Records a finished match result.
func _on_game_over(result: TowerOutcome.Result) -> void:
	_game_over_results.append(result)


## Converts [param squares] into a typed step list.
func _steps(squares: Array) -> Array[Vector2i]:
	var steps: Array[Vector2i] = []
	steps.assign(squares)
	return steps


## Dark owns a2 to g2 plus h1, ready to complete row 2; light has two
## towers far away.
func _development_stacks() -> Dictionary:
	var stacks: Dictionary = {Vector2i(7, 0): [DARK], Vector2i(0, 6): [LIGHT], Vector2i(7, 6): [LIGHT]}
	for column: int in range(0, 7):
		stacks[Vector2i(column, 1)] = [DARK]
	return stacks
