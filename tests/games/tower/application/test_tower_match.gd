extends GdUnitTestSuite
## Tests for [TowerMatch]: turns, selection, moves, development, end of game,
## undo and reset.

const Boards: GDScript = preload("res://tests/games/tower/tower_test_boards.gd")
const DARK: Piece.Side = Piece.Side.DARK
const LIGHT: Piece.Side = Piece.Side.LIGHT
const D2: Vector2i = Vector2i(3, 1)
const D3: Vector2i = Vector2i(3, 2)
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


## Clicking an own tower selects it; clicking a neighbour moves it and passes
## the turn.
func test_click_select_then_move_passes_turn() -> void:
	assert_int(_match.press_square(D2)).is_equal(PlayableBoard.ActionOutcome.SELECTED)
	assert_that(_match.get_selected_coord()).is_equal(D2)

	assert_int(_match.press_square(D3)).is_equal(PlayableBoard.ActionOutcome.MOVED)

	assert_int(_match.get_board().get_stack_height(D3)).is_equal(1)
	assert_int(_match.get_board().get_stack_height(D2)).is_equal(0)
	assert_int(_match.get_side_to_move()).is_equal(LIGHT)
	assert_that(_match.get_selected_coord()).is_equal(BoardCoord.NONE)


## Opponent towers can be neither selected nor dragged.
func test_opponent_towers_are_ignored() -> void:
	assert_int(_match.press_square(D7)).is_equal(PlayableBoard.ActionOutcome.IGNORED)
	assert_bool(_match.can_drag_from(D7)).is_false()
	assert_bool(_match.can_drag_from(D2)).is_true()
	assert_int(_match.drag_tower(D7, D6)).is_equal(PlayableBoard.ActionOutcome.IGNORED)
	assert_int(_match.get_board().get_stack_height(D7)).is_equal(1)


## Clicking the selected tower again deselects it.
func test_click_selected_tower_deselects() -> void:
	_match.press_square(D2)
	assert_int(_match.press_square(D2)).is_equal(PlayableBoard.ActionOutcome.DESELECTED)
	assert_that(_match.get_selected_coord()).is_equal(BoardCoord.NONE)


## Clicking a distant own tower switches the selection instead of moving.
func test_click_distant_own_tower_switches_selection() -> void:
	_match.press_square(D2)
	assert_int(_match.press_square(Vector2i(6, 1))).is_equal(PlayableBoard.ActionOutcome.SELECTED)
	assert_that(_match.get_selected_coord()).is_equal(Vector2i(6, 1))


## Clicking an adjacent own tower stacks onto it.
func test_click_adjacent_own_tower_stacks() -> void:
	_match.press_square(D2)
	assert_int(_match.press_square(C2)).is_equal(PlayableBoard.ActionOutcome.MOVED)
	assert_int(_match.get_board().get_stack_height(C2)).is_equal(2)


## A move that is too long is rejected and keeps the selection.
func test_too_long_click_move_is_rejected() -> void:
	_match.press_square(D2)

	assert_int(_match.press_square(Vector2i(3, 3))).is_equal(PlayableBoard.ActionOutcome.REJECTED)
	assert_int(_match.get_last_verdict()).is_equal(MoveRules.Verdict.TOO_FAR)
	assert_that(_match.get_selected_coord()).is_equal(D2)
	assert_int(_match.get_side_to_move()).is_equal(DARK)


## Dragging moves the whole tower and stacking on the opponent takes it over.
func test_drag_moves_whole_tower_onto_opponent() -> void:
	_match = _create_match(Boards.factory({
		Vector2i(0, 0): [LIGHT, DARK],
		Vector2i(1, 1): [LIGHT],
		Vector2i(6, 6): [LIGHT],
		Vector2i(7, 0): [DARK],
	}))
	var moving: PackedInt32Array = _match.get_board().get_stack_at(Vector2i(0, 0))

	assert_int(_match.drag_tower(Vector2i(0, 0), Vector2i(1, 1))).is_equal(PlayableBoard.ActionOutcome.MOVED)

	var landed: PackedInt32Array = _match.get_board().get_stack_at(Vector2i(1, 1))
	assert_int(landed.size()).is_equal(3)
	assert_that(landed.slice(1)).is_equal(moving)
	assert_int(TowerBoard.owner_at(_match.get_board(), Vector2i(1, 1))).is_equal(DARK)


## Completing a row forces the next own move to develop from it.
func test_completing_a_row_forces_development() -> void:
	_match = _create_match(Boards.factory(_development_stacks()))
	_match.drag_tower(Vector2i(7, 0), Vector2i(7, 1))
	_match.drag_tower(Vector2i(0, 6), Vector2i(0, 5))

	assert_that(_match.get_forced_rows()).is_equal(PackedInt32Array([1]))
	assert_int(_match.drag_tower(Vector2i(7, 1), Vector2i(7, 0))).is_equal(PlayableBoard.ActionOutcome.REJECTED)
	assert_int(_match.get_last_verdict()).is_equal(MoveRules.Verdict.FORCED_MOVE_PENDING)
	assert_int(_match.drag_tower(D2, D3)).is_equal(PlayableBoard.ActionOutcome.MOVED)
	_match.drag_tower(Vector2i(0, 5), Vector2i(0, 4))
	assert_array(_match.get_forced_rows()).is_empty()


## The obligation lapses when no tower of the row can advance.
func test_development_lapses_on_far_edge() -> void:
	var stacks: Dictionary = {Vector2i(7, 6): [DARK], Vector2i(0, 0): [LIGHT], Vector2i(7, 0): [LIGHT]}
	for column: int in range(0, 7):
		stacks[Vector2i(column, 7)] = [DARK]
	_match = _create_match(Boards.factory(stacks))
	_match.drag_tower(Vector2i(7, 6), Vector2i(7, 7))
	_match.drag_tower(Vector2i(0, 0), Vector2i(0, 1))

	assert_array(_match.get_forced_rows()).is_empty()
	assert_int(_match.drag_tower(Vector2i(0, 7), Vector2i(0, 6))).is_equal(PlayableBoard.ActionOutcome.MOVED)


## Taking over the last opponent tower wins and emits game_over once.
func test_capturing_last_tower_wins() -> void:
	_match = _create_match(Boards.factory({Vector2i(0, 0): [DARK], Vector2i(5, 5): [DARK], Vector2i(1, 1): [LIGHT]}))

	_match.drag_tower(Vector2i(0, 0), Vector2i(1, 1))

	assert_int(_match.get_result()).is_equal(TowerOutcome.Result.DARK_WINS)
	assert_array(_game_over_results).contains_exactly([TowerOutcome.Result.DARK_WINS])
	assert_bool(_match.can_drag_from(Vector2i(1, 1))).is_false()
	assert_int(_match.press_square(Vector2i(5, 5))).is_equal(PlayableBoard.ActionOutcome.IGNORED)


## Reaching one tower each ends the match in favour of the taller tower.
func test_one_tower_each_taller_tower_wins() -> void:
	_match = _create_match(Boards.factory({Vector2i(0, 0): [DARK], Vector2i(0, 1): [DARK], Vector2i(7, 7): [LIGHT]}))

	_match.drag_tower(Vector2i(0, 0), Vector2i(0, 1))

	assert_int(_match.get_result()).is_equal(TowerOutcome.Result.DARK_WINS)
	assert_array(_game_over_results).contains_exactly([TowerOutcome.Result.DARK_WINS])


## Reaching one tower each with equal heights ends in a draw.
func test_one_tower_each_equal_height_draws() -> void:
	_match = _create_match(Boards.factory({Vector2i(0, 0): [DARK], Vector2i(0, 1): [DARK], Vector2i(7, 7): [LIGHT, LIGHT]}))

	_match.drag_tower(Vector2i(0, 0), Vector2i(0, 1))

	assert_int(_match.get_result()).is_equal(TowerOutcome.Result.DRAW)
	assert_array(_game_over_results).contains_exactly([TowerOutcome.Result.DRAW])


## Undo walks back one move at a time, restoring board and turn.
func test_undo_is_progressive() -> void:
	_match.drag_tower(D2, D3)
	_match.drag_tower(D7, D6)

	assert_bool(_match.undo()).is_true()
	assert_int(_match.get_side_to_move()).is_equal(LIGHT)
	assert_int(_match.get_board().get_stack_height(D7)).is_equal(1)
	assert_int(_match.get_board().get_stack_height(D3)).is_equal(1)

	assert_bool(_match.undo()).is_true()
	assert_int(_match.get_side_to_move()).is_equal(DARK)
	assert_int(_match.get_board().get_stack_height(D2)).is_equal(1)
	assert_bool(_match.undo()).is_false()


## Undo also restores a pending development obligation.
func test_undo_restores_obligation() -> void:
	_match = _create_match(Boards.factory(_development_stacks()))
	_match.drag_tower(Vector2i(7, 0), Vector2i(7, 1))
	_match.drag_tower(Vector2i(0, 6), Vector2i(0, 5))
	_match.drag_tower(D2, D3)

	_match.undo()

	assert_that(_match.get_forced_rows()).is_equal(PackedInt32Array([1]))


## Undo after the end of the match resumes it.
func test_undo_after_game_over_resumes() -> void:
	_match = _create_match(Boards.factory({Vector2i(0, 0): [DARK], Vector2i(5, 5): [DARK], Vector2i(1, 1): [LIGHT]}))
	_match.drag_tower(Vector2i(0, 0), Vector2i(1, 1))

	_match.undo()

	assert_bool(_match.is_over()).is_false()
	assert_int(_match.get_side_to_move()).is_equal(DARK)


## Reset restores the start position and clears the history.
func test_reset_restores_start() -> void:
	_match.drag_tower(D2, D3)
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


## Dark owns a1 to g2 except h2, plus h1 ready to complete row 2; light
## has two towers far away.
func _development_stacks() -> Dictionary:
	var stacks: Dictionary = {Vector2i(7, 0): [DARK], Vector2i(0, 6): [LIGHT], Vector2i(7, 6): [LIGHT]}
	for column: int in range(0, 7):
		stacks[Vector2i(column, 1)] = [DARK]
	return stacks
