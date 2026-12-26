class_name PulaCelaOutcome
extends RefCounted
## Win detection for Pula-Cela, evaluated at the end of every turn.

## State of a match.
enum Result {
	ONGOING,
	DARK_WINS,
	LIGHT_WINS,
}


## Returns whether [param side] dominates its target quadrant: every square
## is occupied and at least one holds a piece of [param side].
static func dominates_target(board: BoardState, side: Piece.Side) -> bool:
	var has_own_piece: bool = false
	for coord: Vector2i in PulaCelaSetup.target_quadrant(side):
		var occupant: Piece.Side = PulaCelaSetup.side_at(board, coord)
		if occupant == Piece.Side.NONE:
			return false
		if occupant == side:
			has_own_piece = true
	return has_own_piece


## Returns the result after [param mover] finished a turn. The mover wins if
## it dominates its target; otherwise the opponent wins if the move left it
## dominating its own target.
static func evaluate(board: BoardState, mover: Piece.Side) -> PulaCelaOutcome.Result:
	if dominates_target(board, mover):
		return _win_result(mover)
	var opponent: Piece.Side = Piece.opposite_side(mover)
	if dominates_target(board, opponent):
		return _win_result(opponent)
	return PulaCelaOutcome.Result.ONGOING


## Returns the winning result for [param side].
static func _win_result(side: Piece.Side) -> PulaCelaOutcome.Result:
	return PulaCelaOutcome.Result.DARK_WINS if side == Piece.Side.DARK else PulaCelaOutcome.Result.LIGHT_WINS
