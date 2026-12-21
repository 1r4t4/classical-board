class_name TowerDevelopment
extends RefCounted
## The development rule of Tower.
##
## A side completes a row when all eight squares hold towers it owns. After
## the move that completes a row, that side's next move must advance one of
## the towers of that row one square forward (straight or diagonally toward
## the opponent).


## Returns the rows that are complete for [param side].
static func completed_rows(board: BoardState, side: Piece.Side) -> PackedInt32Array:
	var rows: PackedInt32Array = PackedInt32Array()
	for row: int in BoardCoord.BOARD_SIZE:
		if is_row_complete(board, side, row):
			rows.append(row)
	return rows


## Returns whether every square of [param row] holds a tower owned by
## [param side].
static func is_row_complete(board: BoardState, side: Piece.Side, row: int) -> bool:
	for column: int in BoardCoord.BOARD_SIZE:
		if TowerBoard.owner_at(board, Vector2i(column, row)) != side:
			return false
	return true


## Returns the rows present in [param rows_after] but not in
## [param rows_before].
static func newly_completed_rows(rows_before: PackedInt32Array, rows_after: PackedInt32Array) -> PackedInt32Array:
	var new_rows: PackedInt32Array = PackedInt32Array()
	for row: int in rows_after:
		if not rows_before.has(row):
			new_rows.append(row)
	return new_rows


## Returns every move that advances a tower of [param side] from one of
## [param rows] one square forward without leaving the board.
static func development_moves(board: BoardState, side: Piece.Side, rows: PackedInt32Array) -> Array[Move]:
	var moves: Array[Move] = []
	for origin: Vector2i in TowerBoard.tower_coords(board, side):
		if not rows.has(origin.y):
			continue
		for destination: Vector2i in forward_squares(origin, side):
			moves.append(Move.new(board.get_stack_at(origin), origin, destination))
	return moves


## Returns whether [param move] advances a tower of [param side] from one of
## [param rows] one square forward.
static func is_development_move(move: Move, side: Piece.Side, rows: PackedInt32Array) -> bool:
	return rows.has(move.origin.y) and forward_squares(move.origin, side).has(move.destination)


## Returns the squares one step forward of [param origin] for [param side]
## (straight and both diagonals) that are on the board.
static func forward_squares(origin: Vector2i, side: Piece.Side) -> Array[Vector2i]:
	var squares: Array[Vector2i] = []
	var row: int = origin.y + TowerBoard.forward_step(side)
	for column_offset: int in [-1, 0, 1]:
		var square: Vector2i = Vector2i(origin.x + column_offset, row)
		if BoardCoord.is_inside(square):
			squares.append(square)
	return squares
