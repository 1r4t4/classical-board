extends GdUnitTestSuite
## Tests for [Piece] identity and sides.


## Pieces without an explicit side have no player.
func test_side_defaults_to_none() -> void:
	var piece: Piece = Piece.new(7)

	assert_int(piece.id).is_equal(7)
	assert_int(piece.side).is_equal(Piece.Side.NONE)


## The side given at creation is kept.
func test_keeps_given_side() -> void:
	assert_int(Piece.new(1, Piece.Side.LIGHT).side).is_equal(Piece.Side.LIGHT)


## Dark and light are opponents; no side has no opponent.
func test_opposite_side() -> void:
	assert_int(Piece.opposite_side(Piece.Side.DARK)).is_equal(Piece.Side.LIGHT)
	assert_int(Piece.opposite_side(Piece.Side.LIGHT)).is_equal(Piece.Side.DARK)
	assert_int(Piece.opposite_side(Piece.Side.NONE)).is_equal(Piece.Side.NONE)
