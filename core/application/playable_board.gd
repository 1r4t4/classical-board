@abstract
class_name PlayableBoard
extends RefCounted
## Contract between a game's state holder and [BoardView].
##
## Each game (simulator session, Tower match, ...) implements it so the same
## view can render the board, highlight the selection and planned path, and
## decide which squares may start a drag.

## Emitted after any change that requires the board to be redrawn.
signal state_changed

## Result of a user action (square press or drag).
enum ActionOutcome {
	IGNORED,
	SELECTED,
	DESELECTED,
	PATH_CHANGED,
	MOVED,
	REJECTED,
}


## Returns the current board. Callers must treat it as read-only.
@abstract func get_board() -> BoardState


## Returns the piece to draw lifted as selected, or [constant Piece.NO_ID].
@abstract func get_selected_piece_id() -> int


## Returns the square to highlight as the selection origin, or
## [constant BoardCoord.NONE].
@abstract func get_selected_coord() -> Vector2i


## Returns whether a drag may start on [param coord].
@abstract func can_drag_from(coord: Vector2i) -> bool


## Returns the steps planned so far for the selected piece or tower, in
## order. Games without multi-step moves keep the default empty path.
func get_planned_path() -> Array[Vector2i]:
	return []


## Returns whether moves are made of steps, so the view numbers the squares
## walked through while dragging. Defaults to direct moves.
func uses_step_paths() -> bool:
	return false
