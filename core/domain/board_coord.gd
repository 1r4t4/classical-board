class_name BoardCoord
extends RefCounted
## Geometry helpers for board coordinates.
##
## A coordinate is a [Vector2i] where [code]x[/code] is the column (0 = file "a")
## and [code]y[/code] is the row (0 = rank "1", the bottom row from the first
## player's point of view).

const BOARD_SIZE: int = 8
const NONE: Vector2i = Vector2i(-1, -1)
const FILE_LETTERS: String = "abcdefgh"


## Returns whether [param coord] lies inside the 8x8 board.
static func is_inside(coord: Vector2i) -> bool:
	return coord.x >= 0 and coord.x < BOARD_SIZE and coord.y >= 0 and coord.y < BOARD_SIZE


## Returns whether [param coord] is a dark square, following the checkers
## convention where "a1" is dark.
static func is_dark(coord: Vector2i) -> bool:
	return (coord.x + coord.y) % 2 == 0


## Returns how many king steps separate [param from_coord] and
## [param to_coord] (diagonal steps count as one).
static func step_distance(from_coord: Vector2i, to_coord: Vector2i) -> int:
	var delta: Vector2i = (to_coord - from_coord).abs()
	return maxi(delta.x, delta.y)


## Returns the algebraic notation of [param coord] (e.g. "c3"), or an empty
## string when the coordinate is outside the board.
static func to_notation(coord: Vector2i) -> String:
	if not is_inside(coord):
		return ""
	return "%s%d" % [FILE_LETTERS[coord.x], coord.y + 1]


## Returns every coordinate of the board, row by row from the bottom-left.
static func all_coords() -> Array[Vector2i]:
	var coords: Array[Vector2i] = []
	for row: int in BOARD_SIZE:
		for column: int in BOARD_SIZE:
			coords.append(Vector2i(column, row))
	return coords
