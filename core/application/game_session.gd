class_name GameSession
extends PlayableBoard
## Local, single-device game session.
##
## Owns the board and the current selection, applies moves through the
## injected [MoveRules], and turns user actions into selections and moves:
## a square press (click or tap) moves a single piece, while dragging a
## square moves its whole stack. A future network session can expose the
## same API while delegating [method try_move] to a server.

var _rules: MoveRules
var _board_factory: Callable
var _board: BoardState
var _selected_piece_id: int = Piece.NO_ID
var _last_verdict: MoveRules.Verdict = MoveRules.Verdict.ACCEPTED


## Creates a session validated by [param rules]. [param board_factory] must
## return a fresh [BoardState] and is used for the initial position and for
## every [method reset].
func _init(rules: MoveRules, board_factory: Callable) -> void:
	_rules = rules
	_board_factory = board_factory
	_board = _create_board()


## Returns the current board. Callers must treat it as read-only and change
## it only through this session.
func get_board() -> BoardState:
	return _board


## Returns the selected piece id, or [constant Piece.NO_ID] if none.
func get_selected_piece_id() -> int:
	return _selected_piece_id


## Returns the square of the selected piece, or [constant BoardCoord.NONE].
func get_selected_coord() -> Vector2i:
	if not has_selection():
		return BoardCoord.NONE
	return _board.get_piece_position(_selected_piece_id)


## Any square holding pieces can be dragged.
func can_drag_from(coord: Vector2i) -> bool:
	return _board.get_stack_height(coord) > 0


## Returns whether a piece is currently selected.
func has_selection() -> bool:
	return _selected_piece_id != Piece.NO_ID


## Returns the verdict of the most recent move attempt.
func get_last_verdict() -> MoveRules.Verdict:
	return _last_verdict


## Restores the initial position and clears the selection.
func reset() -> void:
	_board = _create_board()
	_selected_piece_id = Piece.NO_ID
	_last_verdict = MoveRules.Verdict.ACCEPTED
	state_changed.emit()


## Handles a press on [param coord].
##
## Without a selection, selects the top piece of the square. Pressing the
## square of the selected piece walks down its stack and then deselects.
## Pressing any other square moves the selected piece there.
func press_square(coord: Vector2i) -> ActionOutcome:
	if not BoardCoord.is_inside(coord):
		return ActionOutcome.IGNORED
	if not has_selection():
		return _select_top_piece(coord)
	if _board.get_piece_position(_selected_piece_id) == coord:
		return _select_next_in_stack(coord)
	return _move_selected_piece(coord)


## Clears the current selection, if any.
func cancel_selection() -> ActionOutcome:
	if not has_selection():
		return ActionOutcome.IGNORED
	_set_selection(Piece.NO_ID)
	return ActionOutcome.DESELECTED


## Moves the whole stack at [param origin] to [param destination], keeping
## its order on top of any pieces already there.
##
## Dropping back on the origin or dragging an empty square is ignored. An
## accepted move clears the selection.
func drag_stack(origin: Vector2i, destination: Vector2i) -> ActionOutcome:
	var stack: PackedInt32Array = _board.get_stack_at(origin)
	if stack.is_empty() or origin == destination:
		return ActionOutcome.IGNORED
	if try_move(Move.new(stack, origin, destination)) != MoveRules.Verdict.ACCEPTED:
		return ActionOutcome.REJECTED
	_set_selection(Piece.NO_ID)
	return ActionOutcome.MOVED


## Validates [param move] with the session rules and applies it when
## accepted. Returns the resulting [enum MoveRules.Verdict].
func try_move(move: Move) -> MoveRules.Verdict:
	_last_verdict = _rules.validate(_board, move)
	if _last_verdict == MoveRules.Verdict.ACCEPTED:
		_board.relocate_pieces(move.piece_ids, move.destination)
	state_changed.emit()
	return _last_verdict


## Builds a fresh board from the injected factory.
func _create_board() -> BoardState:
	var board: BoardState = _board_factory.call()
	assert(board != null, "The board factory must return a BoardState.")
	return board


## Selects the top piece at [param coord], if any.
func _select_top_piece(coord: Vector2i) -> ActionOutcome:
	var top_piece_id: int = _board.get_top_piece_id(coord)
	if top_piece_id == Piece.NO_ID:
		return ActionOutcome.IGNORED
	_set_selection(top_piece_id)
	return ActionOutcome.SELECTED


## Selects the piece right below the current selection at [param coord], or
## clears the selection when the bottom of the stack was already selected.
func _select_next_in_stack(coord: Vector2i) -> ActionOutcome:
	var stack: PackedInt32Array = _board.get_stack_at(coord)
	var selected_index: int = stack.find(_selected_piece_id)
	if selected_index <= 0:
		_set_selection(Piece.NO_ID)
		return ActionOutcome.DESELECTED
	_set_selection(stack[selected_index - 1])
	return ActionOutcome.SELECTED


## Moves the selected piece to [param destination] and clears the selection
## when the move is accepted.
func _move_selected_piece(destination: Vector2i) -> ActionOutcome:
	var origin: Vector2i = _board.get_piece_position(_selected_piece_id)
	var move: Move = Move.single(_selected_piece_id, origin, destination)
	if try_move(move) != MoveRules.Verdict.ACCEPTED:
		return ActionOutcome.REJECTED
	_set_selection(Piece.NO_ID)
	return ActionOutcome.MOVED


## Updates the selection and notifies listeners.
func _set_selection(piece_id: int) -> void:
	_selected_piece_id = piece_id
	state_changed.emit()
