extends GdUnitTestSuite
## Tests for [TowerDevelopment], the development rule helpers.

const Boards: GDScript = preload("res://tests/games/tower/tower_test_boards.gd")
const DARK: Piece.Side = Piece.Side.DARK
const LIGHT: Piece.Side = Piece.Side.LIGHT


## A row counts as complete when every square holds a tower owned by the
## side, even if lower pieces belong to the opponent.
func test_row_complete_with_owned_towers() -> void:
	var stacks: Dictionary = _full_row(1, [DARK])
	stacks[Vector2i(4, 1)] = [LIGHT, DARK]
	var board: BoardState = Boards.build(stacks)

	assert_bool(TowerDevelopment.is_row_complete(board, DARK, 1)).is_true()
	assert_bool(TowerDevelopment.is_row_complete(board, LIGHT, 1)).is_false()
	assert_that(TowerDevelopment.completed_rows(board, DARK)).is_equal(PackedInt32Array([1]))


## An empty square or an opponent-owned tower breaks the row.
func test_row_incomplete_with_gap_or_opponent_tower() -> void:
	var with_gap: Dictionary = _full_row(1, [DARK])
	with_gap.erase(Vector2i(7, 1))
	var with_opponent: Dictionary = _full_row(1, [DARK])
	with_opponent[Vector2i(0, 1)] = [DARK, LIGHT]

	assert_bool(TowerDevelopment.is_row_complete(Boards.build(with_gap), DARK, 1)).is_false()
	assert_bool(TowerDevelopment.is_row_complete(Boards.build(with_opponent), DARK, 1)).is_false()


## Only rows that were not complete before count as newly completed.
func test_newly_completed_rows() -> void:
	var rows: PackedInt32Array = TowerDevelopment.newly_completed_rows(PackedInt32Array([0]), PackedInt32Array([0, 3]))
	assert_that(rows).is_equal(PackedInt32Array([3]))


## Each tower of a full row can advance straight or diagonally.
func test_development_moves_from_full_row() -> void:
	var board: BoardState = Boards.build(_full_row(1, [DARK]))

	var moves: Array[Move] = TowerDevelopment.development_moves(board, DARK, PackedInt32Array([1]))

	assert_int(moves.size()).is_equal(2 * 2 + 6 * 3)
	for move: Move in moves:
		assert_int(move.destination.y).is_equal(2)


## Towers on the far edge cannot advance, so no development move exists.
func test_no_development_moves_on_far_edge() -> void:
	var board: BoardState = Boards.build(_full_row(7, [DARK]))
	assert_array(TowerDevelopment.development_moves(board, DARK, PackedInt32Array([7]))).is_empty()


## Forward squares point toward the opponent and stay on the board.
func test_forward_squares_by_side() -> void:
	assert_array(TowerDevelopment.forward_squares(Vector2i(0, 3), DARK)).contains_exactly_in_any_order([Vector2i(0, 4), Vector2i(1, 4)])
	assert_array(TowerDevelopment.forward_squares(Vector2i(4, 3), LIGHT)).contains_exactly_in_any_order([Vector2i(3, 2), Vector2i(4, 2), Vector2i(5, 2)])


## Returns stacks filling every square of [param row] with [param sides].
func _full_row(row: int, sides: Array) -> Dictionary:
	var stacks: Dictionary = {}
	for column: int in BoardCoord.BOARD_SIZE:
		stacks[Vector2i(column, row)] = sides.duplicate()
	return stacks
