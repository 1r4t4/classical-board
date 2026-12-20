class_name BoardView
extends Control
## Draws the board, the pieces and their stacks, and reports pointer input
## as board coordinates.
##
## The view is passive: it renders whatever [GameSession] it is bound to and
## never changes game state by itself.

## Emitted when the primary pointer (left click or touch) presses a square.
signal square_pressed(coord: Vector2i)

## Emitted when the user asks to drop the current selection (right click).
signal cancel_requested

const PIECE_RADIUS_RATIO: float = 0.36
const STACK_OFFSET_RATIO: float = 0.09
const LIFT_OFFSET_RATIO: float = 0.14
const MAX_VISIBLE_STACK_LAYERS: int = 4
const SELECTION_RING_WIDTH_RATIO: float = 0.06
const OUTLINE_WIDTH_RATIO: float = 0.025
const BADGE_RADIUS_RATIO: float = 0.15

var _session: GameSession
var _layout: BoardLayout = BoardLayout.new(Vector2.ZERO)
var _hovered_coord: Vector2i = BoardCoord.NONE


## Binds the view to [param session] and redraws on every state change.
func bind(session: GameSession) -> void:
	if _session != null and _session.state_changed.is_connected(queue_redraw):
		_session.state_changed.disconnect(queue_redraw)
	_session = session
	_session.state_changed.connect(queue_redraw)
	queue_redraw()


## Sets up the control so it receives pointer input and redraws on resize.
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_on_resized)
	_on_resized()


## Translates pointer events into board coordinates.
func _gui_input(event: InputEvent) -> void:
	var mouse_button: InputEventMouseButton = event as InputEventMouseButton
	if mouse_button != null and mouse_button.pressed:
		_handle_mouse_press(mouse_button)
		return
	var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
	if mouse_motion != null:
		_set_hovered_coord(_layout.coord_at(mouse_motion.position))


## Clears the hover highlight when the pointer leaves the board.
func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		_set_hovered_coord(BoardCoord.NONE)


## Renders the whole board.
func _draw() -> void:
	if _session == null or _layout.square_size <= 0.0:
		return
	_draw_frame()
	_draw_squares()
	_draw_square_highlights()
	_draw_coordinate_labels()
	_draw_pieces()


## Recomputes the layout for the current control size.
func _on_resized() -> void:
	_layout = BoardLayout.new(size)
	queue_redraw()


## Emits the signal matching the pressed mouse button.
func _handle_mouse_press(mouse_button: InputEventMouseButton) -> void:
	if mouse_button.button_index == MOUSE_BUTTON_LEFT:
		var coord: Vector2i = _layout.coord_at(mouse_button.position)
		if coord != BoardCoord.NONE:
			square_pressed.emit(coord)
		accept_event()
	elif mouse_button.button_index == MOUSE_BUTTON_RIGHT:
		cancel_requested.emit()
		accept_event()


## Updates the hovered square and redraws when it changes.
func _set_hovered_coord(coord: Vector2i) -> void:
	if coord == _hovered_coord:
		return
	_hovered_coord = coord
	queue_redraw()


## Draws the frame that surrounds the board and holds the labels.
func _draw_frame() -> void:
	var frame_rect: Rect2 = _layout.board_rect.grow(_layout.label_margin)
	draw_rect(frame_rect, BoardTheme.FRAME)


## Draws the 64 light and dark squares.
func _draw_squares() -> void:
	for coord: Vector2i in BoardCoord.all_coords():
		var color: Color = BoardTheme.DARK_SQUARE if BoardCoord.is_dark(coord) else BoardTheme.LIGHT_SQUARE
		draw_rect(_layout.square_rect(coord), color)


## Highlights the selected piece's square and the hovered destination.
func _draw_square_highlights() -> void:
	if not _session.has_selection():
		return
	var selected_coord: Vector2i = _session.get_board().get_piece_position(_session.get_selected_piece_id())
	draw_rect(_layout.square_rect(selected_coord), BoardTheme.SELECTED_SQUARE)
	if _hovered_coord != BoardCoord.NONE and _hovered_coord != selected_coord:
		draw_rect(_layout.square_rect(_hovered_coord), BoardTheme.HOVER_SQUARE)


## Draws file letters below the board and rank numbers on its left.
func _draw_coordinate_labels() -> void:
	var font: Font = get_theme_default_font()
	var font_size: int = maxi(int(_layout.label_margin * 0.6), 8)
	for index: int in BoardCoord.BOARD_SIZE:
		var file_rect: Rect2 = _layout.square_rect(Vector2i(index, 0))
		var file_center: Vector2 = Vector2(file_rect.get_center().x, file_rect.end.y + _layout.label_margin / 2.0)
		_draw_centered_text(font, font_size, BoardCoord.FILE_LETTERS[index], file_center, BoardTheme.LABEL)
		var rank_rect: Rect2 = _layout.square_rect(Vector2i(0, index))
		var rank_center: Vector2 = Vector2(rank_rect.position.x - _layout.label_margin / 2.0, rank_rect.get_center().y)
		_draw_centered_text(font, font_size, str(index + 1), rank_center, BoardTheme.LABEL)


## Draws every stack of pieces on the board.
func _draw_pieces() -> void:
	var board: BoardState = _session.get_board()
	for coord: Vector2i in board.get_occupied_coords():
		_draw_stack(coord, board.get_stack_at(coord))


## Draws the pieces of one square from bottom to top, slightly offset so
## stacked pieces stay visible, plus a badge with the stack height.
##
## The selected piece is drawn lifted above the stack so it stays visible
## even when it is not the top piece.
func _draw_stack(coord: Vector2i, stack: PackedInt32Array) -> void:
	var square: Rect2 = _layout.square_rect(coord)
	var radius: float = _layout.square_size * PIECE_RADIUS_RATIO
	var layer_offset: float = _layout.square_size * STACK_OFFSET_RATIO
	var selected_piece_id: int = _session.get_selected_piece_id()
	var resting_pieces: PackedInt32Array = stack.duplicate()
	var holds_selection: bool = resting_pieces.has(selected_piece_id)
	if holds_selection:
		resting_pieces.remove_at(resting_pieces.find(selected_piece_id))
	var visible_layers: int = mini(resting_pieces.size(), MAX_VISIBLE_STACK_LAYERS)
	var base_center: Vector2 = square.get_center() + Vector2(0.0, layer_offset * maxi(visible_layers - 1, 0) / 2.0)
	var first_visible_index: int = resting_pieces.size() - visible_layers
	for index: int in range(first_visible_index, resting_pieces.size()):
		var layer: int = index - first_visible_index
		_draw_piece(resting_pieces[index], base_center - Vector2(0.0, layer_offset * layer), radius, false)
	if holds_selection:
		var lifted_center: Vector2 = square.get_center() - Vector2(0.0, _layout.square_size * LIFT_OFFSET_RATIO)
		_draw_piece(selected_piece_id, lifted_center, radius, true)
	if stack.size() > 1:
		_draw_stack_badge(square, stack.size())


## Draws a single piece disc with its id, with a highlight ring when
## [param is_selected] is true.
func _draw_piece(piece_id: int, center: Vector2, radius: float, is_selected: bool) -> void:
	var outline_width: float = maxf(radius * OUTLINE_WIDTH_RATIO * 2.0, 1.0)
	var shadow_offset: float = _layout.square_size * LIFT_OFFSET_RATIO if is_selected else outline_width * 2.0
	draw_circle(center + Vector2(0.0, shadow_offset), radius, BoardTheme.PIECE_SHADOW)
	draw_circle(center, radius, BoardTheme.piece_color(piece_id))
	draw_circle(center, radius, BoardTheme.PIECE_OUTLINE, false, outline_width, true)
	draw_circle(center, radius * 0.72, BoardTheme.PIECE_OUTLINE, false, outline_width * 0.6, true)
	if is_selected:
		var ring_width: float = _layout.square_size * SELECTION_RING_WIDTH_RATIO
		draw_circle(center, radius + ring_width / 2.0, BoardTheme.SELECTION_RING, false, ring_width, true)
	var font_size: int = maxi(int(radius * 0.9), 8)
	_draw_centered_text(get_theme_default_font(), font_size, str(piece_id), center, BoardTheme.PIECE_LABEL)


## Draws a badge in the top-right corner of [param square] showing
## [param stack_height].
func _draw_stack_badge(square: Rect2, stack_height: int) -> void:
	var badge_radius: float = _layout.square_size * BADGE_RADIUS_RATIO
	var badge_center: Vector2 = Vector2(square.end.x - badge_radius, square.position.y + badge_radius)
	draw_circle(badge_center, badge_radius, BoardTheme.BADGE_BACKGROUND)
	var font_size: int = maxi(int(badge_radius * 1.2), 8)
	_draw_centered_text(get_theme_default_font(), font_size, str(stack_height), badge_center, BoardTheme.BADGE_TEXT)


## Draws [param text] centered on [param center].
func _draw_centered_text(font: Font, font_size: int, text: String, center: Vector2, color: Color) -> void:
	var text_size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var baseline: Vector2 = Vector2(center.x - text_size.x / 2.0, center.y + (font.get_ascent(font_size) - font.get_descent(font_size)) / 2.0)
	draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
