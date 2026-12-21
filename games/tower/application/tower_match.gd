class_name TowerMatch
extends PlayableBoard
## A local two-player Tower match on a single device.
##
## Owns the board, the side to move, pending development obligations, the
## selected tower with its planned steps, and the move history used by
## [method undo]. A turn moves a whole tower through exactly three steps,
## either clicked one by one or traced in a single drag.

## Emitted once when a move ends the match.
signal game_over(result: TowerOutcome.Result)

## Snapshot of everything [method undo] needs to restore.
class Snapshot:
	extends RefCounted

	var board: BoardState
	var side_to_move: Piece.Side
	var pending_rows: Dictionary[Piece.Side, PackedInt32Array]
	var result: TowerOutcome.Result

	## Captures the given match state; [param board_state] is copied.
	func _init(
		board_state: BoardState,
		side: Piece.Side,
		rows: Dictionary[Piece.Side, PackedInt32Array],
		match_result: TowerOutcome.Result,
	) -> void:
		board = board_state.duplicate_state()
		side_to_move = side
		pending_rows = rows.duplicate(true)
		result = match_result

const STARTING_SIDE: Piece.Side = Piece.Side.DARK

var _board_factory: Callable
var _rules: TowerRules = TowerRules.new()
var _board: BoardState
var _side_to_move: Piece.Side = STARTING_SIDE
var _pending_rows: Dictionary[Piece.Side, PackedInt32Array] = {}
var _result: TowerOutcome.Result = TowerOutcome.Result.ONGOING
var _selected_coord: Vector2i = BoardCoord.NONE
var _planned_path: Array[Vector2i] = []
var _last_verdict: MoveRules.Verdict = MoveRules.Verdict.ACCEPTED
var _history: Array[Snapshot] = []


## Creates a match whose initial position comes from [param board_factory],
## a callable returning a fresh [BoardState] (used again by [method reset]).
func _init(board_factory: Callable) -> void:
	_board_factory = board_factory
	_start_new_match()


## Returns the current board. Callers must treat it as read-only.
func get_board() -> BoardState:
	return _board


## Towers are highlighted by square, never as a single lifted piece.
func get_selected_piece_id() -> int:
	return Piece.NO_ID


## Returns the square of the selected tower, or [constant BoardCoord.NONE].
func get_selected_coord() -> Vector2i:
	return _selected_coord


## Only towers of the side to move can be dragged, and only while the match
## is ongoing.
func can_drag_from(coord: Vector2i) -> bool:
	return not is_over() and TowerBoard.owner_at(_board, coord) == _side_to_move


## Returns the steps clicked so far for the selected tower.
func get_planned_path() -> Array[Vector2i]:
	return _planned_path.duplicate()


## Tower moves are made of steps.
func uses_step_paths() -> bool:
	return true


## Returns the side whose turn it is.
func get_side_to_move() -> Piece.Side:
	return _side_to_move


## Returns the current result.
func get_result() -> TowerOutcome.Result:
	return _result


## Returns whether the match has ended.
func is_over() -> bool:
	return _result != TowerOutcome.Result.ONGOING


## Returns the verdict of the most recent move attempt.
func get_last_verdict() -> MoveRules.Verdict:
	return _last_verdict


## Returns the rows the side to move must develop from this turn. Empty when
## there is no obligation or when no tower of those rows can advance.
func get_forced_rows() -> PackedInt32Array:
	var rows: PackedInt32Array = _pending_rows.get(_side_to_move, PackedInt32Array())
	if rows.is_empty() or not TowerDevelopment.has_development_option(_board, _side_to_move, rows):
		return PackedInt32Array()
	return rows


## Returns whether there is a move to undo.
func can_undo() -> bool:
	return not _history.is_empty()


## Restores the state before the last move.
func undo() -> bool:
	if _history.is_empty():
		return false
	var snapshot: Snapshot = _history.pop_back()
	_board = snapshot.board
	_side_to_move = snapshot.side_to_move
	_pending_rows = snapshot.pending_rows
	_result = snapshot.result
	_clear_selection()
	_last_verdict = MoveRules.Verdict.ACCEPTED
	state_changed.emit()
	return true


## Restores the initial position with dark to move and clears the history.
func reset() -> void:
	_start_new_match()
	state_changed.emit()

## Handles a click or tap on [param coord].
##
## Without a selection, selects an own tower. With a selected tower and no
## step yet, pressing it again deselects and pressing a distant own tower
## switches the selection. Otherwise the press adds the next step (a
## neighbour of the current path end) or, on the current path end, removes
## the last step. The third step completes and plays the move.
func press_square(coord: Vector2i) -> PlayableBoard.ActionOutcome:
	if is_over() or not BoardCoord.is_inside(coord):
		return PlayableBoard.ActionOutcome.IGNORED
	if _selected_coord == BoardCoord.NONE:
		return _select_tower(coord)
	if _planned_path.is_empty():
		if coord == _selected_coord:
			_clear_selection()
			state_changed.emit()
			return PlayableBoard.ActionOutcome.DESELECTED
		var is_own_tower: bool = TowerBoard.owner_at(_board, coord) == _side_to_move
		if is_own_tower and BoardCoord.step_distance(_selected_coord, coord) > 1:
			return _select_tower(coord)
	elif coord == _path_end():
		_planned_path.pop_back()
		state_changed.emit()
		return PlayableBoard.ActionOutcome.PATH_CHANGED
	return _add_step(coord)


## Moves the tower dragged from [param origin] through [param steps], the
## squares it walked over in order.
func drag_path(origin: Vector2i, steps: Array[Vector2i]) -> PlayableBoard.ActionOutcome:
	if is_over() or steps.is_empty() or not can_drag_from(origin):
		return PlayableBoard.ActionOutcome.IGNORED
	_clear_selection()
	var move: Move = Move.along_path(_board.get_stack_at(origin), origin, steps)
	if try_move(move) != MoveRules.Verdict.ACCEPTED:
		return PlayableBoard.ActionOutcome.REJECTED
	return PlayableBoard.ActionOutcome.MOVED


## Clears the current selection and planned steps, if any.
func cancel_selection() -> PlayableBoard.ActionOutcome:
	if _selected_coord == BoardCoord.NONE:
		return PlayableBoard.ActionOutcome.IGNORED
	_clear_selection()
	state_changed.emit()
	return PlayableBoard.ActionOutcome.DESELECTED


## Validates [param move] for the side to move and applies it when accepted:
## records history, walks the tower along its path, updates development
## obligations, evaluates the result and passes the turn.
func try_move(move: Move) -> MoveRules.Verdict:
	if is_over():
		return MoveRules.Verdict.NOT_YOUR_TURN
	_rules.side_to_move = _side_to_move
	_rules.forced_rows = get_forced_rows()
	_last_verdict = _rules.validate(_board, move)
	if _last_verdict == MoveRules.Verdict.ACCEPTED:
		_apply(move)
	state_changed.emit()
	return _last_verdict


## Resets every field to the starting position.
func _start_new_match() -> void:
	_board = _board_factory.call()
	assert(_board != null, "The board factory must return a BoardState.")
	_side_to_move = STARTING_SIDE
	_pending_rows = {}
	_result = TowerOutcome.Result.ONGOING
	_clear_selection()
	_last_verdict = MoveRules.Verdict.ACCEPTED
	_history.clear()


## Applies an accepted [param move] and advances the match.
func _apply(move: Move) -> void:
	_history.append(Snapshot.new(_board, _side_to_move, _pending_rows, _result))
	var mover: Piece.Side = _side_to_move
	var rows_before: PackedInt32Array = TowerDevelopment.completed_rows(_board, mover)
	TowerBoard.apply_path(_board, move)
	var rows_after: PackedInt32Array = TowerDevelopment.completed_rows(_board, mover)
	_pending_rows[mover] = TowerDevelopment.newly_completed_rows(rows_before, rows_after)
	_clear_selection()
	_side_to_move = Piece.opposite_side(mover)
	_result = TowerOutcome.evaluate(_board)
	if is_over():
		game_over.emit(_result)


## Selects the tower at [param coord] when it belongs to the side to move,
## starting a fresh path.
func _select_tower(coord: Vector2i) -> PlayableBoard.ActionOutcome:
	if TowerBoard.owner_at(_board, coord) != _side_to_move:
		return PlayableBoard.ActionOutcome.IGNORED
	_selected_coord = coord
	_planned_path.clear()
	state_changed.emit()
	return PlayableBoard.ActionOutcome.SELECTED


## Appends [param coord] as the next step and plays the move once the path
## has all its steps. A rejected final step is removed so the player can
## pick another one.
func _add_step(coord: Vector2i) -> PlayableBoard.ActionOutcome:
	if not TowerRules.is_valid_step(_path_end(), coord):
		_last_verdict = MoveRules.Verdict.TOO_FAR
		state_changed.emit()
		return PlayableBoard.ActionOutcome.REJECTED
	_planned_path.append(coord)
	if _planned_path.size() < TowerRules.STEPS_PER_MOVE:
		state_changed.emit()
		return PlayableBoard.ActionOutcome.PATH_CHANGED
	var move: Move = Move.along_path(_board.get_stack_at(_selected_coord), _selected_coord, _planned_path)
	if try_move(move) != MoveRules.Verdict.ACCEPTED:
		_planned_path.pop_back()
		state_changed.emit()
		return PlayableBoard.ActionOutcome.REJECTED
	return PlayableBoard.ActionOutcome.MOVED


## Returns the square the planned path currently ends on (the selected tower
## when no step was taken).
func _path_end() -> Vector2i:
	if _planned_path.is_empty():
		return _selected_coord
	return _planned_path[_planned_path.size() - 1]


## Drops the selected tower and its planned steps without notifying.
func _clear_selection() -> void:
	_selected_coord = BoardCoord.NONE
	_planned_path.clear()
