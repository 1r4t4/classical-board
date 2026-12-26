extends GdUnitTestSuite
## Tests for [CollectionLayout] column and page math.

const TILE_WIDTH: float = 180.0
const SEPARATION: float = 20.0


## Wide windows use at most three columns.
func test_wide_window_caps_at_three_columns() -> void:
	assert_int(CollectionLayout.columns_for_width(2000.0, TILE_WIDTH, SEPARATION)).is_equal(3)


## Columns drop as the window narrows.
func test_columns_follow_available_width() -> void:
	assert_int(CollectionLayout.columns_for_width(580.0, TILE_WIDTH, SEPARATION)).is_equal(3)
	assert_int(CollectionLayout.columns_for_width(579.0, TILE_WIDTH, SEPARATION)).is_equal(2)
	assert_int(CollectionLayout.columns_for_width(380.0, TILE_WIDTH, SEPARATION)).is_equal(2)
	assert_int(CollectionLayout.columns_for_width(379.0, TILE_WIDTH, SEPARATION)).is_equal(1)


## Even a window narrower than one tile keeps one column.
func test_at_least_one_column() -> void:
	assert_int(CollectionLayout.columns_for_width(50.0, TILE_WIDTH, SEPARATION)).is_equal(1)
	assert_int(CollectionLayout.columns_for_width(0.0, TILE_WIDTH, SEPARATION)).is_equal(1)


## A page holds three rows of the current column count.
func test_page_size_is_three_rows() -> void:
	assert_int(CollectionLayout.page_size(3)).is_equal(9)
	assert_int(CollectionLayout.page_size(2)).is_equal(6)
	assert_int(CollectionLayout.page_size(1)).is_equal(3)


## Page count rounds up and is at least one.
func test_page_count() -> void:
	assert_int(CollectionLayout.page_count(0, 3)).is_equal(1)
	assert_int(CollectionLayout.page_count(9, 3)).is_equal(1)
	assert_int(CollectionLayout.page_count(10, 3)).is_equal(2)
	assert_int(CollectionLayout.page_count(13, 3)).is_equal(2)
	assert_int(CollectionLayout.page_count(13, 1)).is_equal(5)


## Pages are clamped to the valid range.
func test_clamp_page() -> void:
	assert_int(CollectionLayout.clamp_page(-1, 13, 3)).is_equal(0)
	assert_int(CollectionLayout.clamp_page(5, 13, 3)).is_equal(1)
	assert_int(CollectionLayout.clamp_page(1, 3, 3)).is_equal(0)


## Each page starts after the previous ones.
func test_page_start() -> void:
	assert_int(CollectionLayout.page_start(0, 3)).is_equal(0)
	assert_int(CollectionLayout.page_start(1, 3)).is_equal(9)
	assert_int(CollectionLayout.page_start(2, 2)).is_equal(12)
