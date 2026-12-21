class_name TowerRules
extends MoveRules
## Movement rules of Tower.
##
## A move carries a whole tower owned by the side to move through exactly
## three steps, each to a neighbouring square in any of the eight directions.
## Squares may be visited again, but the tower cannot end on its origin.
## Every square it steps on may hold any tower, of any height and side; the
## moving tower lands on top and keeps walking with it. While a development
## obligation is active, only development moves are allowed.
##
## The turn context ([member side_to_move] and [member forced_rows]) is set
## by the match before each validation.

const STEPS_PER_MOVE: int = 3

var side_to_move: Piece.Side = Piece.Side.DARK
var forced_rows: PackedInt32Array = PackedInt32Array()


## Returns the [enum MoveRules.Verdict] for [param move] on [param board]
## under the current turn context.
func validate(board: BoardState, move: Move) -> Verdict:
	var tower_verdict: Verdict = _validate_tower(board, move)
	if tower_verdict != Verdict.ACCEPTED:
		return tower_verdict
	var path_verdict: Verdict = validate_path(move.origin, move.path)
	if path_verdict != Verdict.ACCEPTED:
		return path_verdict
	if not forced_rows.is_empty() and not TowerDevelopment.is_development_move(move, side_to_move, forced_rows):
		return Verdict.FORCED_MOVE_PENDING
	return Verdict.ACCEPTED


## Returns whether a single step from [param from_coord] to [param to_coord]
## stays on the board and reaches a neighbouring square.
static func is_valid_step(from_coord: Vector2i, to_coord: Vector2i) -> bool:
	return BoardCoord.is_inside(to_coord) and BoardCoord.step_distance(from_coord, to_coord) == 1


## Checks the shape of a full path from [param origin]: exactly
## [constant STEPS_PER_MOVE] neighbouring steps on the board, not ending on
## the origin.
static func validate_path(origin: Vector2i, steps: Array[Vector2i]) -> Verdict:
	if steps.size() != STEPS_PER_MOVE:
		return Verdict.WRONG_STEP_COUNT
	var previous: Vector2i = origin
	for step: Vector2i in steps:
		if not BoardCoord.is_inside(step):
			return Verdict.OUT_OF_BOUNDS
		if BoardCoord.step_distance(previous, step) != 1:
			return Verdict.TOO_FAR
		previous = step
	if previous == origin:
		return Verdict.SAME_SQUARE
	return Verdict.ACCEPTED


## Checks that [param move] carries the whole tower at its origin and that
## the tower belongs to the side to move.
func _validate_tower(board: BoardState, move: Move) -> Verdict:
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
	return Verdict.ACCEPTED
