class_name TowerMatch
extends PlayableBoard
## A local two-player Tower match on a single device.
##
## Owns the board, the side to move, pending development obligations, the
## selected tower and the move history used by [method undo]. Clicks and
## drags both move whole towers.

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
	if rows.is_empty() or TowerDevelopment.development_moves(_board, _side_to_move, rows).is_empty():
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
	_selected_coord = BoardCoord.NONE
	_last_verdict = MoveRules.Verdict.ACCEPTED
	state_changed.emit()
	return true


## Restores the initial position with dark to move and clears the history.
func reset() -> void:
	_start_new_match()
	state_changed.emit()


## Handles a click or tap on [param coord].
##
## Selects an own tower, deselects when pressing the selected square again,
## switches selection to another own tower that is not adjacent, and
## otherwise tries to move the selected tower there.
func press_square(coord: Vector2i) -> PlayableBoard.ActionOutcome:
	if is_over() or not BoardCoord.is_inside(coord):
		return PlayableBoard.ActionOutcome.IGNORED
	if _selected_coord == BoardCoord.NONE:
		return _select_tower(coord)
	if coord == _selected_coord:
		_set_selection(BoardCoord.NONE)
		return PlayableBoard.ActionOutcome.DESELECTED
	var is_own_tower: bool = TowerBoard.owner_at(_board, coord) == _side_to_move
	if is_own_tower and BoardCoord.step_distance(_selected_coord, coord) > 1:
		return _select_tower(coord)
	return _move_tower(_selected_coord, coord)


## Moves the tower dragged from [param origin] to [param destination].
func drag_tower(origin: Vector2i, destination: Vector2i) -> PlayableBoard.ActionOutcome:
	if is_over() or origin == destination or not can_drag_from(origin):
		return PlayableBoard.ActionOutcome.IGNORED
	return _move_tower(origin, destination)


## Clears the current selection, if any.
func cancel_selection() -> PlayableBoard.ActionOutcome:
	if _selected_coord == BoardCoord.NONE:
		return PlayableBoard.ActionOutcome.IGNORED
	_set_selection(BoardCoord.NONE)
	return PlayableBoard.ActionOutcome.DESELECTED


## Validates [param move] for the side to move and applies it when accepted:
## records history, updates development obligations, evaluates the result
## and passes the turn.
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
	_selected_coord = BoardCoord.NONE
	_last_verdict = MoveRules.Verdict.ACCEPTED
	_history.clear()


## Applies an accepted [param move] and advances the match.
func _apply(move: Move) -> void:
	_history.append(Snapshot.new(_board, _side_to_move, _pending_rows, _result))
	var mover: Piece.Side = _side_to_move
	var rows_before: PackedInt32Array = TowerDevelopment.completed_rows(_board, mover)
	_board.relocate_pieces(move.piece_ids, move.destination)
	var rows_after: PackedInt32Array = TowerDevelopment.completed_rows(_board, mover)
	_pending_rows[mover] = TowerDevelopment.newly_completed_rows(rows_before, rows_after)
	_selected_coord = BoardCoord.NONE
	_side_to_move = Piece.opposite_side(mover)
	_result = TowerOutcome.evaluate(_board)
	if is_over():
		game_over.emit(_result)


## Selects the tower at [param coord] when it belongs to the side to move.
func _select_tower(coord: Vector2i) -> PlayableBoard.ActionOutcome:
	if TowerBoard.owner_at(_board, coord) != _side_to_move:
		return PlayableBoard.ActionOutcome.IGNORED
	_set_selection(coord)
	return PlayableBoard.ActionOutcome.SELECTED


## Tries to move the whole tower at [param origin] to [param destination].
func _move_tower(origin: Vector2i, destination: Vector2i) -> PlayableBoard.ActionOutcome:
	var move: Move = Move.new(_board.get_stack_at(origin), origin, destination)
	if try_move(move) != MoveRules.Verdict.ACCEPTED:
		return PlayableBoard.ActionOutcome.REJECTED
	return PlayableBoard.ActionOutcome.MOVED


## Updates the selected square and notifies listeners.
func _set_selection(coord: Vector2i) -> void:
	_selected_coord = coord
	state_changed.emit()
