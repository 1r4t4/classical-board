class_name BoardState
extends RefCounted
## Placement of pieces on the board, allowing several pieces per square.
##
## Each square holds a stack of piece ids ordered from bottom to top. The
## board does not judge whether a move is legal; that is the job of a
## [MoveRules] implementation.

var _pieces: Dictionary[int, Piece] = {}
var _positions: Dictionary[int, Vector2i] = {}
var _stacks: Dictionary[Vector2i, PackedInt32Array] = {}


## Places a new [param piece] on top of the stack at [param coord].
func place_piece(piece: Piece, coord: Vector2i) -> void:
	assert(BoardCoord.is_inside(coord), "Cannot place a piece outside the board.")
	assert(not _pieces.has(piece.id), "Piece id %d is already on the board." % piece.id)
	_pieces[piece.id] = piece
	_push_onto_stack(piece.id, coord)


## Moves the piece [param piece_id] to the top of the stack at
## [param destination], removing it from its current stack.
func relocate_piece(piece_id: int, destination: Vector2i) -> void:
	relocate_pieces(PackedInt32Array([piece_id]), destination)


## Moves [param piece_ids] to the top of the stack at [param destination],
## keeping their relative order (first id ends up lowest).
func relocate_pieces(piece_ids: PackedInt32Array, destination: Vector2i) -> void:
	assert(BoardCoord.is_inside(destination), "Cannot move pieces outside the board.")
	for piece_id: int in piece_ids:
		assert(has_piece(piece_id), "Unknown piece id %d." % piece_id)
		_remove_from_stack(piece_id, _positions[piece_id])
		_push_onto_stack(piece_id, destination)


## Returns an independent copy of this board with the same pieces in the
## same stacks. Pieces are immutable, so they are shared with the copy.
func duplicate_state() -> BoardState:
	var copy: BoardState = BoardState.new()
	for coord: Vector2i in _stacks:
		for piece_id: int in _stacks[coord]:
			copy.place_piece(_pieces[piece_id], coord)
	return copy


## Returns whether a piece with [param piece_id] is on the board.
func has_piece(piece_id: int) -> bool:
	return _pieces.has(piece_id)


## Returns the piece with [param piece_id], or [code]null[/code] if absent.
func get_piece(piece_id: int) -> Piece:
	return _pieces.get(piece_id)


## Returns the square of [param piece_id], or [constant BoardCoord.NONE] if
## the piece is not on the board.
func get_piece_position(piece_id: int) -> Vector2i:
	return _positions.get(piece_id, BoardCoord.NONE)


## Returns a copy of the stack at [param coord], ordered from bottom to top.
func get_stack_at(coord: Vector2i) -> PackedInt32Array:
	var stack: PackedInt32Array = _stacks.get(coord, PackedInt32Array())
	return stack.duplicate()


## Returns how many pieces are stacked at [param coord].
func get_stack_height(coord: Vector2i) -> int:
	return get_stack_at(coord).size()


## Returns the id of the piece on top of [param coord], or
## [constant Piece.NO_ID] when the square is empty.
func get_top_piece_id(coord: Vector2i) -> int:
	var stack: PackedInt32Array = get_stack_at(coord)
	if stack.is_empty():
		return Piece.NO_ID
	return stack[stack.size() - 1]


## Returns the ids of all pieces on the board in ascending order.
func get_piece_ids() -> Array[int]:
	var ids: Array[int] = []
	ids.assign(_pieces.keys())
	ids.sort()
	return ids


## Returns every square that holds at least one piece.
func get_occupied_coords() -> Array[Vector2i]:
	var coords: Array[Vector2i] = []
	coords.assign(_stacks.keys())
	return coords


## Puts [param piece_id] on top of the stack at [param coord] and records
## its new position.
func _push_onto_stack(piece_id: int, coord: Vector2i) -> void:
	var stack: PackedInt32Array = _stacks.get(coord, PackedInt32Array())
	stack.append(piece_id)
	_stacks[coord] = stack
	_positions[piece_id] = coord


## Takes [param piece_id] out of the stack at [param coord], dropping the
## stack entry once it becomes empty.
func _remove_from_stack(piece_id: int, coord: Vector2i) -> void:
	var stack: PackedInt32Array = _stacks[coord]
	stack.remove_at(stack.find(piece_id))
	if stack.is_empty():
		_stacks.erase(coord)
	else:
		_stacks[coord] = stack
