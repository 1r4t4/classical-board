class_name CollectionLayout
extends RefCounted
## Paging math for the collection grid.
##
## The grid never shows more than [constant MAX_COLUMNS] columns nor
## [constant MAX_ROWS] rows; games beyond one page go to the next page.

const MAX_COLUMNS: int = 3
const MAX_ROWS: int = 3


## Returns how many columns fit in [param available_width], given tiles
## [param tile_width] wide separated by [param separation]. Always between
## 1 and [constant MAX_COLUMNS].
static func columns_for_width(available_width: float, tile_width: float, separation: float) -> int:
	if tile_width <= 0.0:
		return 1
	var fitting: int = floori((available_width + separation) / (tile_width + separation))
	return clampi(fitting, 1, MAX_COLUMNS)


## Returns how many games fit on one page with [param columns] columns.
static func page_size(columns: int) -> int:
	return maxi(columns, 1) * MAX_ROWS


## Returns how many pages are needed for [param item_count] games.
static func page_count(item_count: int, columns: int) -> int:
	if item_count <= 0:
		return 1
	return ceili(float(item_count) / float(page_size(columns)))


## Returns [param page] clamped to the valid range for the given counts.
static func clamp_page(page: int, item_count: int, columns: int) -> int:
	return clampi(page, 0, page_count(item_count, columns) - 1)


## Returns the index of the first game shown on [param page].
static func page_start(page: int, columns: int) -> int:
	return page * page_size(columns)
