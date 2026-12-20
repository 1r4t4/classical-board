class_name SandboxMoveRules
extends MoveRules
## Free-movement rules: any piece, or group of pieces sharing a square, may
## go to any other square, stacking on top of whatever is already there.


## Accepts the move unless it carries no pieces, repeats a piece, refers to
## an unknown piece or one that is not on the origin square, leaves the
## board, or would not move.
func validate(board: BoardState, move: Move) -> Verdict:
	var piece_ids: PackedInt32Array = move.piece_ids
	if piece_ids.is_empty():
		return Verdict.EMPTY_MOVE
	if _has_duplicates(piece_ids):
		return Verdict.DUPLICATE_PIECE
	for piece_id: int in piece_ids:
		if not board.has_piece(piece_id):
			return Verdict.UNKNOWN_PIECE
		if board.get_piece_position(piece_id) != move.origin:
			return Verdict.ORIGIN_MISMATCH
	if not BoardCoord.is_inside(move.destination):
		return Verdict.OUT_OF_BOUNDS
	if move.origin == move.destination:
		return Verdict.SAME_SQUARE
	return Verdict.ACCEPTED


## Returns whether [param piece_ids] lists any id more than once.
func _has_duplicates(piece_ids: PackedInt32Array) -> bool:
	var seen_ids: Dictionary[int, bool] = {}
	for piece_id: int in piece_ids:
		if seen_ids.has(piece_id):
			return true
		seen_ids[piece_id] = true
	return false
