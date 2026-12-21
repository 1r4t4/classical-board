class_name TowerBoard
extends RefCounted
## Tower-specific queries over a [BoardState].
##
## In Tower every stack is a tower that moves as a whole, and it belongs to
## the side of its top piece.


## Returns the side owning the tower at [param coord], or
## [constant Piece.Side.NONE] when the square is empty.
static func owner_at(board: BoardState, coord: Vector2i) -> Piece.Side:
	var top_piece: Piece = board.get_piece(board.get_top_piece_id(coord))
	if top_piece == null:
		return Piece.Side.NONE
	return top_piece.side


## Returns the squares of every tower owned by [param side].
static func tower_coords(board: BoardState, side: Piece.Side) -> Array[Vector2i]:
	var coords: Array[Vector2i] = []
	for coord: Vector2i in board.get_occupied_coords():
		if owner_at(board, coord) == side:
			coords.append(coord)
	return coords


## Walks the tower at the origin of [param move] through each square of its
## path. On every square it lands on top of whatever is there, and the whole
## resulting stack keeps walking as one tower.
static func apply_path(board: BoardState, move: Move) -> void:
	var current: Vector2i = move.origin
	for step: Vector2i in move.path:
		board.relocate_pieces(board.get_stack_at(current), step)
		current = step


## Returns the row step that moves [param side] toward the opponent: dark
## starts at the bottom and moves up, light starts at the top and moves down.
static func forward_step(side: Piece.Side) -> int:
	return 1 if side == Piece.Side.DARK else -1
