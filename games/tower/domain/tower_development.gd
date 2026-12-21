class_name TowerDevelopment
extends RefCounted
## The development rule of Tower.
##
## A side completes a row when all eight squares hold towers it owns. After
## the move that completes a row, that side's next move must take a tower
## from that row and finish its steps on any row ahead of it (toward the
## opponent).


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


## Returns whether [param side] owns a tower on one of [param rows] that has
## a row ahead of it to develop into (towers on the far edge cannot).
static func has_development_option(board: BoardState, side: Piece.Side, rows: PackedInt32Array) -> bool:
	for origin: Vector2i in TowerBoard.tower_coords(board, side):
		if rows.has(origin.y) and is_row_ahead(origin.y, side):
			return true
	return false


## Returns whether [param move] takes a tower from one of [param rows] and
## ends on a row ahead of it for [param side].
static func is_development_move(move: Move, side: Piece.Side, rows: PackedInt32Array) -> bool:
	if not rows.has(move.origin.y):
		return false
	return (move.destination.y - move.origin.y) * TowerBoard.forward_step(side) > 0


## Returns whether there is at least one row ahead of [param row] for
## [param side].
static func is_row_ahead(row: int, side: Piece.Side) -> bool:
	return BoardCoord.is_inside(Vector2i(0, row + TowerBoard.forward_step(side)))
