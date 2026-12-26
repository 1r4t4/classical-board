@abstract
class_name MoveRules
extends RefCounted
## Contract for deciding whether a [Move] is allowed on a [BoardState].
##
## Each game variant provides its own implementation, so the board, the
## session and the presentation stay unchanged when rules evolve.

## Outcome of validating a move.
enum Verdict {
	ACCEPTED,
	EMPTY_MOVE,
	DUPLICATE_PIECE,
	UNKNOWN_PIECE,
	ORIGIN_MISMATCH,
	OUT_OF_BOUNDS,
	SAME_SQUARE,
	NOT_YOUR_TURN,
	TOO_FAR,
	SPLIT_STACK,
	FORCED_MOVE_PENDING,
	WRONG_STEP_COUNT,
	SQUARE_OCCUPIED,
	INVALID_JUMP,
	TURN_INCOMPLETE,
}


## Returns the [enum Verdict] for applying [param move] to [param board].
@abstract func validate(board: BoardState, move: Move) -> Verdict
