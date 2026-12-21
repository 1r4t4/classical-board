class_name Piece
extends RefCounted
## A game piece identified by a stable, unique id and an optional side.
##
## Kept separate from its position so rules can attach attributes without
## touching the board storage. Games without players (like the simulator)
## leave the side as [constant Side.NONE].

const NO_ID: int = -1

## Player a piece belongs to.
enum Side {
	NONE,
	DARK,
	LIGHT,
}

var id: int:
	get:
		return _id

var side: Piece.Side:
	get:
		return _side

var _id: int
var _side: Piece.Side


## Creates a piece with the given unique [param piece_id], owned by
## [param piece_side].
func _init(piece_id: int, piece_side: Piece.Side = Piece.Side.NONE) -> void:
	_id = piece_id
	_side = piece_side


## Returns the opponent of [param of_side], or [constant Side.NONE] for
## pieces without a player.
static func opposite_side(of_side: Piece.Side) -> Piece.Side:
	match of_side:
		Piece.Side.DARK:
			return Piece.Side.LIGHT
		Piece.Side.LIGHT:
			return Piece.Side.DARK
	return Piece.Side.NONE
