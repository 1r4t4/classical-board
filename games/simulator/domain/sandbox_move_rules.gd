class_name SandboxMoveRules
extends MoveRules
## Free-movement rules: any piece may go to any other square, stacking on
## top of whatever is already there.


## Accepts the move unless the piece is unknown, the origin does not match
## the board, the destination is off the board, or the piece would not move.
func validate(board: BoardState, move: Move) -> Verdict:
	if not board.has_piece(move.piece_id):
		return Verdict.UNKNOWN_PIECE
	if board.get_piece_position(move.piece_id) != move.origin:
		return Verdict.ORIGIN_MISMATCH
	if not BoardCoord.is_inside(move.destination):
		return Verdict.OUT_OF_BOUNDS
	if move.origin == move.destination:
		return Verdict.SAME_SQUARE
	return Verdict.ACCEPTED
