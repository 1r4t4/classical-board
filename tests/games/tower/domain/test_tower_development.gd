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


## A full row with a row ahead of it offers a development option.
func test_development_option_exists_with_row_ahead() -> void:
	var board: BoardState = Boards.build(_full_row(1, [DARK]))
	assert_bool(TowerDevelopment.has_development_option(board, DARK, PackedInt32Array([1]))).is_true()


## Towers on the far edge have nowhere ahead to go.
func test_no_development_option_on_far_edge() -> void:
	var board: BoardState = Boards.build(_full_row(7, [DARK]))
	assert_bool(TowerDevelopment.has_development_option(board, DARK, PackedInt32Array([7]))).is_false()


## A development move leaves a forced row and ends on any row ahead.
func test_is_development_move() -> void:
	var rows: PackedInt32Array = PackedInt32Array([2])

	assert_bool(TowerDevelopment.is_development_move(_path_move(Vector2i(3, 2), [Vector2i(3, 3), Vector2i(3, 4), Vector2i(3, 5)]), DARK, rows)).is_true()
	assert_bool(TowerDevelopment.is_development_move(_path_move(Vector2i(3, 2), [Vector2i(3, 3), Vector2i(3, 2), Vector2i(4, 3)]), DARK, rows)).is_true()
	assert_bool(TowerDevelopment.is_development_move(_path_move(Vector2i(3, 2), [Vector2i(3, 3), Vector2i(3, 2), Vector2i(4, 2)]), DARK, rows)).is_false()
	assert_bool(TowerDevelopment.is_development_move(_path_move(Vector2i(3, 1), [Vector2i(3, 2), Vector2i(3, 3), Vector2i(3, 4)]), DARK, rows)).is_false()
	assert_bool(TowerDevelopment.is_development_move(_path_move(Vector2i(3, 2), [Vector2i(3, 1), Vector2i(3, 0), Vector2i(4, 0)]), LIGHT, rows)).is_true()


## Rows ahead exist until the far edge of each side.
func test_is_row_ahead() -> void:
	assert_bool(TowerDevelopment.is_row_ahead(6, DARK)).is_true()
	assert_bool(TowerDevelopment.is_row_ahead(7, DARK)).is_false()
	assert_bool(TowerDevelopment.is_row_ahead(1, LIGHT)).is_true()
	assert_bool(TowerDevelopment.is_row_ahead(0, LIGHT)).is_false()


## Returns stacks filling every square of [param row] with [param sides].
func _full_row(row: int, sides: Array) -> Dictionary:
	var stacks: Dictionary = {}
	for column: int in BoardCoord.BOARD_SIZE:
		stacks[Vector2i(column, row)] = sides.duplicate()
	return stacks


## Returns a one-piece move from [param origin] through [param steps].
func _path_move(origin: Vector2i, steps: Array) -> Move:
	var typed_steps: Array[Vector2i] = []
	typed_steps.assign(steps)
	return Move.along_path(PackedInt32Array([1]), origin, typed_steps)
