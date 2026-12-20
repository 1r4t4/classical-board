class_name Move
extends RefCounted
## Intent to move one piece from an origin square to a destination square.
##
## Carrying the origin makes a move self-describing, which allows it to be
## validated against a board snapshot (e.g. a move received over the network).

var piece_id: int:
	get:
		return _piece_id

var origin: Vector2i:
	get:
		return _origin

var destination: Vector2i:
	get:
		return _destination

var _piece_id: int
var _origin: Vector2i
var _destination: Vector2i


## Creates a move of [param moved_piece_id] from [param from_coord] to
## [param to_coord].
func _init(moved_piece_id: int, from_coord: Vector2i, to_coord: Vector2i) -> void:
	_piece_id = moved_piece_id
	_origin = from_coord
	_destination = to_coord
