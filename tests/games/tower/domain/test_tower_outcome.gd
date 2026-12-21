extends GdUnitTestSuite
## Tests for [TowerOutcome] end-of-game detection.

const Boards: GDScript = preload("res://tests/games/tower/tower_test_boards.gd")
const DARK: Piece.Side = Piece.Side.DARK
const LIGHT: Piece.Side = Piece.Side.LIGHT


## The starting position is ongoing.
func test_start_is_ongoing() -> void:
	assert_int(TowerOutcome.evaluate(TowerSetup.create_board())).is_equal(TowerOutcome.Result.ONGOING)


## A side whose pieces are all buried under opponent towers has lost.
func test_side_without_towers_loses() -> void:
	var light_buried: BoardState = Boards.build({Vector2i(0, 0): [LIGHT, DARK], Vector2i(5, 5): [DARK]})
	var dark_buried: BoardState = Boards.build({Vector2i(0, 0): [DARK, DARK, LIGHT], Vector2i(5, 5): [LIGHT]})

	assert_int(TowerOutcome.evaluate(light_buried)).is_equal(TowerOutcome.Result.DARK_WINS)
	assert_int(TowerOutcome.evaluate(dark_buried)).is_equal(TowerOutcome.Result.LIGHT_WINS)


## With one tower each, the taller tower wins, whatever the piece colors.
func test_one_tower_each_taller_tower_wins() -> void:
	var dark_taller: BoardState = Boards.build({Vector2i(0, 0): [LIGHT, LIGHT, DARK], Vector2i(5, 5): [DARK, LIGHT]})
	var light_taller: BoardState = Boards.build({Vector2i(0, 0): [DARK], Vector2i(5, 5): [DARK, DARK, LIGHT]})

	assert_int(TowerOutcome.evaluate(dark_taller)).is_equal(TowerOutcome.Result.DARK_WINS)
	assert_int(TowerOutcome.evaluate(light_taller)).is_equal(TowerOutcome.Result.LIGHT_WINS)


## With one tower each, equal heights draw.
func test_one_tower_each_equal_height_is_a_draw() -> void:
	var board: BoardState = Boards.build({Vector2i(0, 0): [LIGHT, DARK], Vector2i(5, 5): [DARK, LIGHT]})
	assert_int(TowerOutcome.evaluate(board)).is_equal(TowerOutcome.Result.DRAW)


## One tower against two keeps the match going.
func test_one_against_two_is_ongoing() -> void:
	var board: BoardState = Boards.build({Vector2i(0, 0): [DARK], Vector2i(5, 5): [LIGHT], Vector2i(6, 6): [LIGHT]})
	assert_int(TowerOutcome.evaluate(board)).is_equal(TowerOutcome.Result.ONGOING)
