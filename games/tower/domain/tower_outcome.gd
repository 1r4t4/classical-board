class_name TowerOutcome
extends RefCounted
## End-of-game detection for Tower, evaluated after every move.

## State of a match.
enum Result {
	ONGOING,
	DARK_WINS,
	LIGHT_WINS,
	DRAW,
}


## Returns the result for [param board]. A side owning no tower loses. When
## each side owns exactly one tower, the taller tower (more pieces of any
## color) wins, and towers of equal height draw.
static func evaluate(board: BoardState) -> TowerOutcome.Result:
	var dark_towers: Array[Vector2i] = TowerBoard.tower_coords(board, Piece.Side.DARK)
	var light_towers: Array[Vector2i] = TowerBoard.tower_coords(board, Piece.Side.LIGHT)
	if dark_towers.is_empty():
		return TowerOutcome.Result.LIGHT_WINS
	if light_towers.is_empty():
		return TowerOutcome.Result.DARK_WINS
	if dark_towers.size() == 1 and light_towers.size() == 1:
		return _compare_heights(board.get_stack_height(dark_towers[0]), board.get_stack_height(light_towers[0]))
	return TowerOutcome.Result.ONGOING


## Returns the result of a one-tower-each finish from the tower heights.
static func _compare_heights(dark_height: int, light_height: int) -> TowerOutcome.Result:
	if dark_height > light_height:
		return TowerOutcome.Result.DARK_WINS
	if light_height > dark_height:
		return TowerOutcome.Result.LIGHT_WINS
	return TowerOutcome.Result.DRAW
