class_name BoardLayout
extends RefCounted
## Maps board coordinates to pixels and back for a given drawing area.
##
## The board is a centered square with row 0 at the bottom, leaving a margin
## around it for the file and rank labels.

const LABEL_MARGIN_RATIO: float = 0.06

var square_size: float:
	get:
		return _square_size

var board_rect: Rect2:
	get:
		return _board_rect

var label_margin: float:
	get:
		return _label_margin

var _square_size: float
var _board_rect: Rect2
var _label_margin: float


## Computes the layout that fits the board inside [param area_size].
func _init(area_size: Vector2) -> void:
	var shortest_side: float = maxf(minf(area_size.x, area_size.y), 0.0)
	_label_margin = shortest_side * LABEL_MARGIN_RATIO
	_square_size = floorf((shortest_side - 2.0 * _label_margin) / BoardCoord.BOARD_SIZE)
	_square_size = maxf(_square_size, 0.0)
	var board_side: float = _square_size * BoardCoord.BOARD_SIZE
	var board_origin: Vector2 = ((area_size - Vector2(board_side, board_side)) / 2.0).floor()
	_board_rect = Rect2(board_origin, Vector2(board_side, board_side))


## Returns the pixel rectangle of the square at [param coord].
func square_rect(coord: Vector2i) -> Rect2:
	var top_row_index: int = BoardCoord.BOARD_SIZE - 1 - coord.y
	var top_left: Vector2 = _board_rect.position + Vector2(coord.x, top_row_index) * _square_size
	return Rect2(top_left, Vector2(_square_size, _square_size))


## Returns the coordinate under [param point], or [constant BoardCoord.NONE]
## when the point is outside the board.
func coord_at(point: Vector2) -> Vector2i:
	if _square_size <= 0.0 or not _board_rect.has_point(point):
		return BoardCoord.NONE
	var local_point: Vector2 = point - _board_rect.position
	var column: int = clampi(floori(local_point.x / _square_size), 0, BoardCoord.BOARD_SIZE - 1)
	var top_row_index: int = clampi(floori(local_point.y / _square_size), 0, BoardCoord.BOARD_SIZE - 1)
	return Vector2i(column, BoardCoord.BOARD_SIZE - 1 - top_row_index)
