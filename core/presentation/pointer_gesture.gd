class_name PointerGesture
extends RefCounted
## Tells a click from a drag for a single primary-pointer press.
##
## A press becomes a drag once the pointer travels farther than the drag
## threshold, but only when the pressed square allows dragging (e.g. it holds
## pieces). Otherwise releasing the pointer counts as a click on the square
## where the press started.

## How a finished gesture should be interpreted.
enum Kind {
	NONE,
	CLICK,
	DRAG,
}

var is_active: bool:
	get:
		return _is_active

var is_dragging: bool:
	get:
		return _is_dragging

var origin_coord: Vector2i:
	get:
		return _origin_coord

var current_position: Vector2:
	get:
		return _current_position

var _is_active: bool = false
var _is_dragging: bool = false
var _can_drag: bool = false
var _drag_threshold: float = 0.0
var _origin_coord: Vector2i = BoardCoord.NONE
var _press_position: Vector2 = Vector2.ZERO
var _current_position: Vector2 = Vector2.ZERO


## Starts a gesture at [param position] over [param coord]. Dragging is only
## possible when [param can_drag] is true and the pointer then moves more
## than [param drag_threshold] pixels.
func begin(position: Vector2, coord: Vector2i, can_drag: bool, drag_threshold: float) -> void:
	_is_active = true
	_is_dragging = false
	_can_drag = can_drag
	_drag_threshold = drag_threshold
	_origin_coord = coord
	_press_position = position
	_current_position = position


## Tracks the pointer at [param position]. Returns whether the gesture is a
## drag after this update.
func update(position: Vector2) -> bool:
	if not _is_active:
		return false
	_current_position = position
	if _can_drag and not _is_dragging and _press_position.distance_to(position) > _drag_threshold:
		_is_dragging = true
	return _is_dragging


## Ends the gesture at [param position] and returns how it should be
## interpreted. The gesture becomes inactive afterwards.
func finish(position: Vector2) -> Kind:
	if not _is_active:
		return Kind.NONE
	update(position)
	var kind: Kind = Kind.DRAG if _is_dragging else Kind.CLICK
	cancel()
	return kind


## Aborts the gesture without producing a click or a drag.
func cancel() -> void:
	_is_active = false
	_is_dragging = false
	_can_drag = false
