class_name Move
extends RefCounted
## Intent to move one or more pieces from an origin square to a destination
## square, optionally through intermediate steps.
##
## Moving several pieces at once (e.g. a whole stack) keeps their relative
## order. Carrying the origin and the path makes a move self-describing, which
## allows it to be validated against a board snapshot (e.g. a move received
## over the network).

var piece_ids: PackedInt32Array:
	get:
		return _piece_ids.duplicate()

var origin: Vector2i:
	get:
		return _origin

var destination: Vector2i:
	get:
		return _path[_path.size() - 1]

## Squares entered in order after leaving the origin; the last one is the
## destination. A direct move has a single-square path.
var path: Array[Vector2i]:
	get:
		return _path.duplicate()

var _piece_ids: PackedInt32Array
var _origin: Vector2i
var _path: Array[Vector2i] = []


## Creates a direct move of [param moved_piece_ids] (ordered bottom to top)
## from [param from_coord] to [param to_coord].
func _init(moved_piece_ids: PackedInt32Array, from_coord: Vector2i, to_coord: Vector2i) -> void:
	_piece_ids = moved_piece_ids.duplicate()
	_origin = from_coord
	_path = [to_coord]


## Creates a direct move of the single piece [param piece_id].
static func single(piece_id: int, from_coord: Vector2i, to_coord: Vector2i) -> Move:
	return Move.new(PackedInt32Array([piece_id]), from_coord, to_coord)


## Creates a move of [param moved_piece_ids] from [param from_coord] through
## the squares of [param steps], ending on the last one. [param steps] must
## not be empty.
static func along_path(moved_piece_ids: PackedInt32Array, from_coord: Vector2i, steps: Array[Vector2i]) -> Move:
	assert(not steps.is_empty(), "A path move needs at least one step.")
	var move: Move = Move.new(moved_piece_ids, from_coord, steps[steps.size() - 1])
	move._path = steps.duplicate()
	return move
