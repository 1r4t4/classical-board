extends GdUnitTestSuite
## Tests for [TowerBoard] ownership queries and walking a tower along a path.

const Boards: GDScript = preload("res://tests/games/tower/tower_test_boards.gd")
const DARK: Piece.Side = Piece.Side.DARK
const LIGHT: Piece.Side = Piece.Side.LIGHT


## A tower belongs to the side of its top piece; empty squares to nobody.
func test_owner_is_top_piece_side() -> void:
	var board: BoardState = Boards.build({Vector2i(0, 0): [DARK, LIGHT], Vector2i(1, 1): [LIGHT, DARK]})

	assert_int(TowerBoard.owner_at(board, Vector2i(0, 0))).is_equal(LIGHT)
	assert_int(TowerBoard.owner_at(board, Vector2i(1, 1))).is_equal(DARK)
	assert_int(TowerBoard.owner_at(board, Vector2i(5, 5))).is_equal(Piece.Side.NONE)
	assert_array(TowerBoard.tower_coords(board, DARK)).contains_exactly([Vector2i(1, 1)])


## Walking a path picks up every stack on the way; the moving tower stays on
## top and the collected pieces keep their order.
func test_apply_path_collects_stacks_along_the_way() -> void:
	var board: BoardState = Boards.build({
		Vector2i(0, 0): [DARK],
		Vector2i(1, 0): [LIGHT, LIGHT],
		Vector2i(2, 0): [DARK],
	})
	var steps: Array[Vector2i] = [Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, 1)]

	TowerBoard.apply_path(board, Move.along_path(board.get_stack_at(Vector2i(0, 0)), Vector2i(0, 0), steps))

	assert_that(board.get_stack_at(Vector2i(2, 1))).is_equal(PackedInt32Array([4, 2, 3, 1]))
	assert_array(board.get_occupied_coords()).contains_exactly([Vector2i(2, 1)])


## A path that comes back over an emptied square leaves nothing behind.
func test_apply_path_with_revisit() -> void:
	var board: BoardState = Boards.build({Vector2i(3, 3): [DARK], Vector2i(3, 4): [LIGHT]})
	var steps: Array[Vector2i] = [Vector2i(3, 4), Vector2i(3, 3), Vector2i(3, 4)]

	TowerBoard.apply_path(board, Move.along_path(board.get_stack_at(Vector2i(3, 3)), Vector2i(3, 3), steps))

	assert_that(board.get_stack_at(Vector2i(3, 4))).is_equal(PackedInt32Array([2, 1]))
	assert_int(board.get_stack_height(Vector2i(3, 3))).is_equal(0)


## Dark moves up the board and light moves down.
func test_forward_step_by_side() -> void:
	assert_int(TowerBoard.forward_step(DARK)).is_equal(1)
	assert_int(TowerBoard.forward_step(LIGHT)).is_equal(-1)
