class_name PulaCelaMatch
extends PlayableBoard
## A local two-player Pula-Cela match on a single device.
##
## Owns the board, the side to move, the selected piece, a jump sequence in
## progress and the turn history used by [method undo]. A turn is one step
## or a sequence of jumps; after each jump the player may jump again or call
## [method stop_jumping].

## Emitted once when a finished turn ends the match.
signal game_over(result: PulaCelaOutcome.Result)

## Snapshot of everything [method undo] needs to restore.
class Snapshot:
	extends RefCounted

	var board: BoardState
	var side_to_move: Piece.Side
	var result: PulaCelaOutcome.Result

	## Captures the given match state; [param board_state] is copied.
	func _init(board_state: BoardState, side: Piece.Side, match_result: PulaCelaOutcome.Result) -> void:
		board = board_state.duplicate_state()
		side_to_move = side
		result = match_result

const STARTING_SIDE: Piece.Side = Piece.Side.DARK

var _board_factory: Callable
var _rules: PulaCelaRules = PulaCelaRules.new()
var _board: BoardState
var _side_to_move: Piece.Side = STARTING_SIDE
var _result: PulaCelaOutcome.Result = PulaCelaOutcome.Result.ONGOING
var _selected_coord: Vector2i = BoardCoord.NONE
var _jumping: bool = false
var _jump_start: Vector2i = BoardCoord.NONE
var _jump_landings: Array[Vector2i] = []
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


## Returns the selected piece, or [constant Piece.NO_ID].
func get_selected_piece_id() -> int:
	if _selected_coord == BoardCoord.NONE:
		return Piece.NO_ID
	return _board.get_top_piece_id(_selected_coord)


## Returns the square of the selected piece, or [constant BoardCoord.NONE].
func get_selected_coord() -> Vector2i:
	return _selected_coord


## Only pieces of the side to move can be dragged, and during a jump
## sequence only the jumping piece.
func can_drag_from(coord: Vector2i) -> bool:
	if is_over() or PulaCelaSetup.side_at(_board, coord) != _side_to_move:
		return false
	return not _jumping or coord == _selected_coord


## Returns the side whose turn it is.
func get_side_to_move() -> Piece.Side:
	return _side_to_move


## Returns the current result.
func get_result() -> PulaCelaOutcome.Result:
	return _result


## Returns whether the match has ended.
func is_over() -> bool:
	return _result != PulaCelaOutcome.Result.ONGOING


## Returns the verdict of the most recent action.
func get_last_verdict() -> MoveRules.Verdict:
	return _last_verdict


## Returns whether a jump sequence is in progress and waiting for the next
## jump or for [method stop_jumping].
func is_jumping() -> bool:
	return _jumping


## Returns the squares the selected piece may move to right now: jump
## landings during a jump sequence, otherwise steps and jump landings.
func get_destinations() -> Array[Vector2i]:
	if _selected_coord == BoardCoord.NONE or is_over():
		return []
	var destinations: Array[Vector2i] = _jump_options(_selected_coord)
	if not _jumping:
		destinations.append_array(PulaCelaJumps.step_destinations(_board, _selected_coord))
	return destinations


## Returns whether there is a turn to undo.
func can_undo() -> bool:
	return not _history.is_empty()


## Restores the state before the last finished turn, cancelling any jump
## sequence in progress.
func undo() -> bool:
	if _history.is_empty():
		return false
	var snapshot: Snapshot = _history.pop_back()
	_board = snapshot.board
	_side_to_move = snapshot.side_to_move
	_result = snapshot.result
	_clear_turn_state()
	_last_verdict = MoveRules.Verdict.ACCEPTED
	state_changed.emit()
	return true


## Restores the initial position with dark to move and clears the history.
func reset() -> void:
	_start_new_match()
	state_changed.emit()


## Handles a click or tap on [param coord].
##
## Selects an own piece, deselects when pressing it again, switches to
## another own piece, or moves the selected piece to [param coord] with a
## step or a jump. During a jump sequence only further jumps are accepted.
func press_square(coord: Vector2i) -> PlayableBoard.ActionOutcome:
	if is_over() or not BoardCoord.is_inside(coord):
		return PlayableBoard.ActionOutcome.IGNORED
	if _selected_coord == BoardCoord.NONE:
		return _select_piece(coord)
	if coord == _selected_coord:
		if _jumping:
			return PlayableBoard.ActionOutcome.IGNORED
		_clear_turn_state()
		state_changed.emit()
		return PlayableBoard.ActionOutcome.DESELECTED
	if not _jumping and PulaCelaSetup.side_at(_board, coord) == _side_to_move:
		return _select_piece(coord)
	return _move_selected_to(coord)


## Moves the dragged piece from [param origin] to [param destination] with
## a step or a jump.
func drag_piece(origin: Vector2i, destination: Vector2i) -> PlayableBoard.ActionOutcome:
	if is_over() or origin == destination or not can_drag_from(origin):
		return PlayableBoard.ActionOutcome.IGNORED
	_selected_coord = origin
	return _move_selected_to(destination)


## Ends the jump sequence in progress, finishing the turn.
func stop_jumping() -> PlayableBoard.ActionOutcome:
	if not _jumping:
		return PlayableBoard.ActionOutcome.IGNORED
	_finish_turn()
	return PlayableBoard.ActionOutcome.MOVED


## Clears the selection. Ignored during a jump sequence, which must be
## finished with [method stop_jumping].
func cancel_selection() -> PlayableBoard.ActionOutcome:
	if _selected_coord == BoardCoord.NONE or _jumping:
		return PlayableBoard.ActionOutcome.IGNORED
	_clear_turn_state()
	state_changed.emit()
	return PlayableBoard.ActionOutcome.DESELECTED


## Validates [param move] for the side to move and, when accepted, applies
## it as a finished turn: records history, moves the piece along the path,
## evaluates the result and passes the turn.
func try_move(move: Move) -> MoveRules.Verdict:
	if is_over():
		return MoveRules.Verdict.NOT_YOUR_TURN
	_rules.side_to_move = _side_to_move
	_last_verdict = _rules.validate(_board, move)
	if _last_verdict == MoveRules.Verdict.ACCEPTED:
		_history.append(Snapshot.new(_board, _side_to_move, _result))
		for landing: Vector2i in move.path:
			_board.relocate_piece(move.piece_ids[0], landing)
		_finish_turn()
	else:
		state_changed.emit()
	return _last_verdict


## Resets every field to the starting position.
func _start_new_match() -> void:
	_board = _board_factory.call()
	assert(_board != null, "The board factory must return a BoardState.")
	_side_to_move = STARTING_SIDE
	_result = PulaCelaOutcome.Result.ONGOING
	_clear_turn_state()
	_last_verdict = MoveRules.Verdict.ACCEPTED
	_history.clear()


## Selects the piece at [param coord] when it belongs to the side to move.
func _select_piece(coord: Vector2i) -> PlayableBoard.ActionOutcome:
	if PulaCelaSetup.side_at(_board, coord) != _side_to_move:
		return PlayableBoard.ActionOutcome.IGNORED
	_selected_coord = coord
	state_changed.emit()
	return PlayableBoard.ActionOutcome.SELECTED


## Moves the selected piece to [param destination]: a step finishes the
## turn, a jump starts or continues a jump sequence.
func _move_selected_to(destination: Vector2i) -> PlayableBoard.ActionOutcome:
	var origin: Vector2i = _selected_coord
	if _jump_options(origin).has(destination):
		return _jump_to(destination)
	if _jumping:
		_last_verdict = MoveRules.Verdict.INVALID_JUMP
		state_changed.emit()
		return PlayableBoard.ActionOutcome.REJECTED
	var piece_id: int = _board.get_top_piece_id(origin)
	if try_move(Move.single(piece_id, origin, destination)) != MoveRules.Verdict.ACCEPTED:
		return PlayableBoard.ActionOutcome.REJECTED
	return PlayableBoard.ActionOutcome.MOVED


## Jumps the selected piece to [param landing]. The first jump of a turn
## records history; the sequence ends by itself when no further jump other
## than going back exists.
func _jump_to(landing: Vector2i) -> PlayableBoard.ActionOutcome:
	if not _jumping:
		_history.append(Snapshot.new(_board, _side_to_move, _result))
		_jumping = true
		_jump_start = _selected_coord
		_jump_landings.clear()
	var previous: Vector2i = _selected_coord
	_board.relocate_piece(_board.get_top_piece_id(_selected_coord), landing)
	_jump_landings.append(landing)
	_selected_coord = landing
	_last_verdict = MoveRules.Verdict.ACCEPTED
	if _jump_options(landing, previous).is_empty():
		_finish_turn()
		return PlayableBoard.ActionOutcome.MOVED
	state_changed.emit()
	return PlayableBoard.ActionOutcome.PATH_CHANGED


## Returns the jumps the piece at [param coord] may take now. During a jump
## sequence, jumping back to the square of the last jump is excluded;
## [param previous_coord] overrides that square right after a jump.
func _jump_options(coord: Vector2i, previous_coord: Vector2i = BoardCoord.NONE) -> Array[Vector2i]:
	if not _jumping:
		return PulaCelaJumps.jump_destinations(_board, coord)
	var previous: Vector2i = previous_coord
	if previous == BoardCoord.NONE:
		previous = _jump_start if _jump_landings.size() == 1 else _jump_landings[_jump_landings.size() - 2]
	return PulaCelaJumps.continuation_destinations(_board, coord, previous)


## Ends the turn: evaluates the result, passes the turn and notifies.
func _finish_turn() -> void:
	var mover: Piece.Side = _side_to_move
	_clear_turn_state()
	_side_to_move = Piece.opposite_side(mover)
	_result = PulaCelaOutcome.evaluate(_board, mover)
	state_changed.emit()
	if is_over():
		game_over.emit(_result)


## Clears the selection and any jump sequence in progress.
func _clear_turn_state() -> void:
	_selected_coord = BoardCoord.NONE
	_jumping = false
	_jump_start = BoardCoord.NONE
	_jump_landings.clear()
