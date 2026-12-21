class_name DragPath
extends RefCounted
## Records the squares a dragged piece walks through.
##
## A square only counts once the pointer gets close to its center, so
## brushing the corner of a neighbouring square while dragging diagonally
## does not add an accidental step. Entering a square again later counts as
## a new step, which allows paths that come back.

const CENTER_TOLERANCE_RATIO: float = 0.35

var steps: Array[Vector2i]:
	get:
		return _steps.duplicate()

var _origin: Vector2i = BoardCoord.NONE
var _steps: Array[Vector2i] = []


## Starts a new path at [param origin].
func begin(origin: Vector2i) -> void:
	_origin = origin
	_steps.clear()


## Clears the path.
func clear() -> void:
	_origin = BoardCoord.NONE
	_steps.clear()


## Registers the pointer over [param coord], [param distance_to_center]
## pixels away from its center on a board of [param square_size] pixels.
## Returns whether a new step was added.
func register(coord: Vector2i, distance_to_center: float, square_size: float) -> bool:
	if _origin == BoardCoord.NONE or coord == BoardCoord.NONE:
		return false
	if coord == _last_square():
		return false
	if distance_to_center > square_size * CENTER_TOLERANCE_RATIO:
		return false
	_steps.append(coord)
	return true


## Returns the square the path currently ends on (the origin when empty).
func _last_square() -> Vector2i:
	if _steps.is_empty():
		return _origin
	return _steps[_steps.size() - 1]
