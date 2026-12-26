class_name PulaCelaRules
extends MoveRules
## Movement rules of Pula-Cela.
##
## A move carries one piece of the side to move. A single path square next
## to the origin is a step to an empty neighbour. Otherwise every leg must be
## a jump over an adjacent piece onto an empty square; jumps are checked in
## order on a copy of the board, since the piece moves between jumps. A jump
## may not land back on the square the piece came from with its previous
## jump.
##
## [member side_to_move] is set by the match before each validation.

var side_to_move: Piece.Side = Piece.Side.DARK


## Returns the [enum MoveRules.Verdict] for [param move] on [param board]
## under the current turn context.
func validate(board: BoardState, move: Move) -> Verdict:
	var piece_ids: PackedInt32Array = move.piece_ids
	if piece_ids.size() != 1:
		return Verdict.EMPTY_MOVE if piece_ids.is_empty() else Verdict.SPLIT_STACK
	var piece_id: int = piece_ids[0]
	if not board.has_piece(piece_id):
		return Verdict.UNKNOWN_PIECE
	if board.get_piece_position(piece_id) != move.origin:
		return Verdict.ORIGIN_MISMATCH
	if PulaCelaSetup.side_at(board, move.origin) != side_to_move:
		return Verdict.NOT_YOUR_TURN
	var steps: Array[Vector2i] = move.path
	if steps.size() == 1 and BoardCoord.step_distance(move.origin, steps[0]) <= 1:
		return _validate_step(board, move.origin, steps[0])
	return _validate_jumps(board, piece_id, move.origin, steps)


## Checks a single step from [param origin] to [param target].
func _validate_step(board: BoardState, origin: Vector2i, target: Vector2i) -> Verdict:
	if not BoardCoord.is_inside(target):
		return Verdict.OUT_OF_BOUNDS
	if target == origin:
		return Verdict.SAME_SQUARE
	if BoardCoord.step_distance(origin, target) != 1:
		return Verdict.TOO_FAR
	if board.get_stack_height(target) > 0:
		return Verdict.SQUARE_OCCUPIED
	return Verdict.ACCEPTED


## Checks that every leg of [param steps] is a legal jump, replaying them
## on a copy of [param board].
func _validate_jumps(board: BoardState, piece_id: int, origin: Vector2i, steps: Array[Vector2i]) -> Verdict:
	var replay: BoardState = board.duplicate_state()
	var current: Vector2i = origin
	var previous: Vector2i = BoardCoord.NONE
	for landing: Vector2i in steps:
		if not BoardCoord.is_inside(landing):
			return Verdict.OUT_OF_BOUNDS
		if not PulaCelaJumps.continuation_destinations(replay, current, previous).has(landing):
			return Verdict.INVALID_JUMP
		replay.relocate_piece(piece_id, landing)
		previous = current
		current = landing
	return Verdict.ACCEPTED
