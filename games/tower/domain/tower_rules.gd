class_name TowerRules
extends MoveRules
## Movement rules of Tower.
##
## A move must carry a whole tower owned by the side to move, one square in
## any of the eight directions. The destination may hold any tower, of any
## height and side; the moving tower lands on top of it. While a development
## obligation is active, only development moves are allowed.
##
## The turn context ([member side_to_move] and [member forced_rows]) is set
## by the match before each validation.

var side_to_move: Piece.Side = Piece.Side.DARK
var forced_rows: PackedInt32Array = PackedInt32Array()


## Returns the [enum MoveRules.Verdict] for [param move] on [param board]
## under the current turn context.
func validate(board: BoardState, move: Move) -> Verdict:
	var piece_ids: PackedInt32Array = move.piece_ids
	if piece_ids.is_empty():
		return Verdict.EMPTY_MOVE
	for piece_id: int in piece_ids:
		if not board.has_piece(piece_id):
			return Verdict.UNKNOWN_PIECE
		if board.get_piece_position(piece_id) != move.origin:
			return Verdict.ORIGIN_MISMATCH
	if piece_ids != board.get_stack_at(move.origin):
		return Verdict.SPLIT_STACK
	if TowerBoard.owner_at(board, move.origin) != side_to_move:
		return Verdict.NOT_YOUR_TURN
	if not BoardCoord.is_inside(move.destination):
		return Verdict.OUT_OF_BOUNDS
	if move.origin == move.destination:
		return Verdict.SAME_SQUARE
	if BoardCoord.step_distance(move.origin, move.destination) != 1:
		return Verdict.TOO_FAR
	if not forced_rows.is_empty() and not TowerDevelopment.is_development_move(move, side_to_move, forced_rows):
		return Verdict.FORCED_MOVE_PENDING
	return Verdict.ACCEPTED
