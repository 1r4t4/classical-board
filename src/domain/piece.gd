class_name Piece
extends RefCounted
## A game piece identified by a stable, unique id.
##
## Kept separate from its position so future rules can attach attributes
## (owner, promotion, special powers) without touching the board storage.

const NO_ID: int = -1

var id: int:
	get:
		return _id

var _id: int


## Creates a piece with the given unique [param piece_id].
func _init(piece_id: int) -> void:
	_id = piece_id
