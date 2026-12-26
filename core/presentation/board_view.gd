class_name BoardView
extends Control
## Draws the board, the pieces and their stacks, and reports pointer input
## as board coordinates.
##
## The view is passive: it renders whatever [PlayableBoard] it is bound to and
## never changes game state by itself. While a stack is being dragged it is
## drawn under the pointer, but the board only changes once the game reacts
## to [signal stack_dragged].

## Emitted when the primary pointer (left click or tap) is pressed and
## released without dragging. [param coord] is the square where the press
## started.
signal square_pressed(coord: Vector2i)

## Emitted when the stack at [param origin] is dragged and dropped on
## [param destination].
signal stack_dragged(origin: Vector2i, destination: Vector2i)

## Emitted together with [signal stack_dragged], with the squares the stack
## walked through in order (see [DragPath]).
signal path_dragged(origin: Vector2i, steps: Array[Vector2i])

## Emitted when the user asks to drop the current selection (right click).
signal cancel_requested

const DRAG_THRESHOLD_RATIO: float = 0.15
const MIN_DRAG_THRESHOLD_PX: float = 6.0
const PIECE_RADIUS_RATIO: float = 0.36
const STACK_OFFSET_RATIO: float = 0.09
const LIFT_OFFSET_RATIO: float = 0.14
const MAX_VISIBLE_STACK_LAYERS: int = 4
const SELECTION_RING_WIDTH_RATIO: float = 0.06
const OUTLINE_WIDTH_RATIO: float = 0.025
const BADGE_RADIUS_RATIO: float = 0.15
const PATH_MARKER_RADIUS_RATIO: float = 0.12

## Part of the frame lit to show whose turn it is.
enum EdgeHighlight {
	NONE,
	BOTTOM,
	TOP,
}

const HIGHLIGHTED_EDGE_ROWS: int = 2
const EDGE_STRIP_RATIO: float = 0.12

var _playable: PlayableBoard
var _layout: BoardLayout = BoardLayout.new(Vector2.ZERO)
var _hovered_coord: Vector2i = BoardCoord.NONE
var _gesture: PointerGesture = PointerGesture.new()
var _drag_path: DragPath = DragPath.new()
var _edge_highlight: EdgeHighlight = EdgeHighlight.NONE
var _marked_squares: Dictionary[Vector2i, Color] = {}


## Binds the view to [param playable] and redraws on every state change.
func bind(playable: PlayableBoard) -> void:
	if _playable != null and _playable.state_changed.is_connected(queue_redraw):
		_playable.state_changed.disconnect(queue_redraw)
	_playable = playable
	_playable.state_changed.connect(queue_redraw)
	queue_redraw()


## Lights the frame around the two rows of [param edge] (e.g. the side of the
## player to move), or turns the light off with [constant EdgeHighlight.NONE].
func set_edge_highlight(edge: EdgeHighlight) -> void:
	if edge == _edge_highlight:
		return
	_edge_highlight = edge
	queue_redraw()


## Tints squares chosen by the game (e.g. legal destinations or goal areas).
## [param marks] maps each square to its tint color; it replaces any
## previous marks. The view does not interpret what the marks mean.
func set_marked_squares(marks: Dictionary[Vector2i, Color]) -> void:
	_marked_squares = marks.duplicate()
	queue_redraw()


## Sets up the control so it receives pointer input and redraws on resize.
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_on_resized)
	_on_resized()


## Translates pointer events into clicks, drags and hover updates.
func _gui_input(event: InputEvent) -> void:
	var mouse_button: InputEventMouseButton = event as InputEventMouseButton
	if mouse_button != null:
		_handle_mouse_button(mouse_button)
		return
	var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
	if mouse_motion != null:
		_handle_mouse_motion(mouse_motion)


## Clears the hover highlight when the pointer leaves the board.
func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		_set_hovered_coord(BoardCoord.NONE)


## Renders the whole board.
func _draw() -> void:
	if _playable == null or _layout.square_size <= 0.0:
		return
	_draw_frame()
	_draw_edge_highlight()
	_draw_squares()
	_draw_marked_squares()
	_draw_square_highlights()
	_draw_path_markers()
	_draw_coordinate_labels()
	_draw_pieces()


## Recomputes the layout for the current control size.
func _on_resized() -> void:
	_layout = BoardLayout.new(size)
	queue_redraw()


## Starts or finishes a gesture with the left button and cancels with the
## right button.
func _handle_mouse_button(mouse_button: InputEventMouseButton) -> void:
	if mouse_button.button_index == MOUSE_BUTTON_LEFT:
		if mouse_button.pressed:
			_begin_gesture(mouse_button.position)
		else:
			_finish_gesture(mouse_button.position)
		accept_event()
	elif mouse_button.button_index == MOUSE_BUTTON_RIGHT and mouse_button.pressed:
		_gesture.cancel()
		_drag_path.clear()
		queue_redraw()
		cancel_requested.emit()
		accept_event()


## Updates the hover highlight and the dragged stack position. A gesture
## whose button release was missed (no button held anymore) is cancelled.
func _handle_mouse_motion(mouse_motion: InputEventMouseMotion) -> void:
	_set_hovered_coord(_layout.coord_at(mouse_motion.position))
	if _gesture.is_active and (mouse_motion.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
		_gesture.cancel()
		_drag_path.clear()
		queue_redraw()
		return
	if _gesture.update(mouse_motion.position):
		_register_drag_step(mouse_motion.position)
		queue_redraw()


## Adds the square under [param pointer_position] to the drag path when the
## pointer is close enough to its center.
func _register_drag_step(pointer_position: Vector2) -> void:
	var coord: Vector2i = _layout.coord_at(pointer_position)
	if coord == BoardCoord.NONE:
		return
	var distance: float = pointer_position.distance_to(_layout.square_rect(coord).get_center())
	_drag_path.register(coord, distance, _layout.square_size)


## Starts a gesture on the square under [param pointer_position]. Only squares that
## hold pieces can be dragged.
func _begin_gesture(pointer_position: Vector2) -> void:
	var coord: Vector2i = _layout.coord_at(pointer_position)
	if coord == BoardCoord.NONE:
		return
	var can_drag: bool = _playable.can_drag_from(coord)
	var drag_threshold: float = maxf(_layout.square_size * DRAG_THRESHOLD_RATIO, MIN_DRAG_THRESHOLD_PX)
	_gesture.begin(pointer_position, coord, can_drag, drag_threshold)
	_drag_path.begin(coord)


## Ends the gesture at [param pointer_position] and emits a click or a drop.
## Dropping outside the board cancels the drag.
func _finish_gesture(pointer_position: Vector2) -> void:
	var origin: Vector2i = _gesture.origin_coord
	var kind: PointerGesture.Kind = _gesture.finish(pointer_position)
	if kind == PointerGesture.Kind.DRAG:
		_register_drag_step(pointer_position)
	var steps: Array[Vector2i] = _drag_path.steps
	_drag_path.clear()
	queue_redraw()
	if kind == PointerGesture.Kind.CLICK:
		square_pressed.emit(origin)
	elif kind == PointerGesture.Kind.DRAG:
		var destination: Vector2i = _layout.coord_at(pointer_position)
		if destination != BoardCoord.NONE:
			stack_dragged.emit(origin, destination)
			path_dragged.emit(origin, steps)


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


## Lights a strip on the outer edge of the frame around the rows nearest to
## the highlighted edge, leaving the coordinate labels on the dark frame.
func _draw_edge_highlight() -> void:
	if _edge_highlight == EdgeHighlight.NONE:
		return
	var is_bottom: bool = _edge_highlight == EdgeHighlight.BOTTOM
	var first_row: int = 0 if is_bottom else BoardCoord.BOARD_SIZE - HIGHLIGHTED_EDGE_ROWS
	var last_row: int = first_row + HIGHLIGHTED_EDGE_ROWS - 1
	var lower_left: Rect2 = _layout.square_rect(Vector2i(0, first_row))
	var upper_right: Rect2 = _layout.square_rect(Vector2i(BoardCoord.BOARD_SIZE - 1, last_row))
	var rows_rect: Rect2 = lower_left.merge(upper_right)
	var margin: float = _layout.label_margin
	var inner_margin: float = margin * (1.0 - EDGE_STRIP_RATIO)
	var lit_rect: Rect2 = rows_rect.grow_individual(margin, 0.0 if is_bottom else margin, margin, margin if is_bottom else 0.0)
	var unlit_rect: Rect2 = rows_rect.grow_individual(inner_margin, 0.0 if is_bottom else inner_margin, inner_margin, inner_margin if is_bottom else 0.0)
	draw_rect(lit_rect, BoardTheme.EDGE_HIGHLIGHT)
	draw_rect(unlit_rect, BoardTheme.FRAME)


## Draws the 64 light and dark squares.
func _draw_squares() -> void:
	for coord: Vector2i in BoardCoord.all_coords():
		var color: Color = BoardTheme.DARK_SQUARE if BoardCoord.is_dark(coord) else BoardTheme.LIGHT_SQUARE
		draw_rect(_layout.square_rect(coord), color)


## Tints the squares marked by the game.
func _draw_marked_squares() -> void:
	for coord: Vector2i in _marked_squares:
		if BoardCoord.is_inside(coord):
			draw_rect(_layout.square_rect(coord), _marked_squares[coord])


## Highlights the square being moved from (dragged stack or selected piece)
## and the hovered destination.
func _draw_square_highlights() -> void:
	var active_coord: Vector2i = _active_origin_coord()
	if active_coord == BoardCoord.NONE:
		return
	draw_rect(_layout.square_rect(active_coord), BoardTheme.SELECTED_SQUARE)
	if _hovered_coord != BoardCoord.NONE and _hovered_coord != active_coord:
		draw_rect(_layout.square_rect(_hovered_coord), BoardTheme.HOVER_SQUARE)


## Marks each step of the dragged or planned path with its number. A square
## visited more than once shows one number per visit, side by side.
func _draw_path_markers() -> void:
	if not _playable.uses_step_paths():
		return
	var steps: Array[Vector2i] = _drag_path.steps if _gesture.is_dragging else _playable.get_planned_path()
	var visits: Dictionary[Vector2i, int] = {}
	var marker_radius: float = _layout.square_size * PATH_MARKER_RADIUS_RATIO
	var font_size: int = maxi(int(marker_radius * 1.3), 8)
	for index: int in steps.size():
		var square: Rect2 = _layout.square_rect(steps[index])
		var previous_visits: int = visits.get(steps[index], 0)
		visits[steps[index]] = previous_visits + 1
		draw_rect(square, BoardTheme.PATH_SQUARE)
		var marker_center: Vector2 = square.position + Vector2(marker_radius * (1.3 + 2.2 * previous_visits), marker_radius * 1.3)
		draw_circle(marker_center, marker_radius, BoardTheme.PATH_MARKER_BACKGROUND)
		_draw_centered_text(get_theme_default_font(), font_size, str(index + 1), marker_center, BoardTheme.PATH_MARKER_TEXT)


## Returns the square of the dragged stack, else the square of the selected
## piece, else [constant BoardCoord.NONE].
func _active_origin_coord() -> Vector2i:
	if _gesture.is_dragging:
		return _gesture.origin_coord
	return _playable.get_selected_coord()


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


## Draws every stack of pieces on the board, with the dragged stack (if any)
## following the pointer instead of resting on its square.
func _draw_pieces() -> void:
	var board: BoardState = _playable.get_board()
	for coord: Vector2i in board.get_occupied_coords():
		if _gesture.is_dragging and coord == _gesture.origin_coord:
			continue
		_draw_stack(coord, board.get_stack_at(coord))
	if _gesture.is_dragging:
		_draw_dragged_stack(board.get_stack_at(_gesture.origin_coord))


## Draws the stack resting on [param coord] plus a badge with its height.
##
## The selected piece is drawn lifted above the stack so it stays visible
## even when it is not the top piece.
func _draw_stack(coord: Vector2i, stack: PackedInt32Array) -> void:
	var square: Rect2 = _layout.square_rect(coord)
	var selected_piece_id: int = _playable.get_selected_piece_id()
	var resting_pieces: PackedInt32Array = stack.duplicate()
	var holds_selection: bool = resting_pieces.has(selected_piece_id)
	if holds_selection:
		resting_pieces.remove_at(resting_pieces.find(selected_piece_id))
	_draw_pile(square.get_center(), resting_pieces)
	if holds_selection:
		var lifted_center: Vector2 = square.get_center() - Vector2(0.0, _layout.square_size * LIFT_OFFSET_RATIO)
		_draw_piece(selected_piece_id, lifted_center, _piece_radius(), true)
	if stack.size() > 1:
		_draw_stack_badge(square, stack.size())


## Draws the stack being dragged centered on the pointer, lifted above the
## board with a ground shadow.
func _draw_dragged_stack(stack: PackedInt32Array) -> void:
	var pointer_center: Vector2 = _gesture.current_position
	var ground_offset: Vector2 = Vector2(0.0, _layout.square_size * LIFT_OFFSET_RATIO)
	draw_circle(pointer_center + ground_offset, _piece_radius(), BoardTheme.PIECE_SHADOW)
	_draw_pile(pointer_center, stack)
	if stack.size() > 1:
		var square_extent: Vector2 = Vector2(_layout.square_size, _layout.square_size)
		_draw_stack_badge(Rect2(pointer_center - square_extent / 2.0, square_extent), stack.size())


## Draws [param pieces] (bottom to top) around [param center], each layer
## slightly higher than the one below so stacked pieces stay visible.
func _draw_pile(center: Vector2, pieces: PackedInt32Array) -> void:
	var layer_offset: float = _layout.square_size * STACK_OFFSET_RATIO
	var visible_layers: int = mini(pieces.size(), MAX_VISIBLE_STACK_LAYERS)
	var base_center: Vector2 = center + Vector2(0.0, layer_offset * maxi(visible_layers - 1, 0) / 2.0)
	var first_visible_index: int = pieces.size() - visible_layers
	for index: int in range(first_visible_index, pieces.size()):
		var layer: int = index - first_visible_index
		_draw_piece(pieces[index], base_center - Vector2(0.0, layer_offset * layer), _piece_radius(), false)


## Returns the radius of a piece disc for the current layout.
func _piece_radius() -> float:
	return _layout.square_size * PIECE_RADIUS_RATIO


## Draws a single piece disc, with a highlight ring when [param is_selected]
## is true. Pieces with a side use the side color; pieces without a side use
## the palette color and show their id.
func _draw_piece(piece_id: int, center: Vector2, radius: float, is_selected: bool) -> void:
	var piece_side: Piece.Side = _piece_side(piece_id)
	var outline_width: float = maxf(radius * OUTLINE_WIDTH_RATIO * 2.0, 1.0)
	var shadow_offset: float = _layout.square_size * LIFT_OFFSET_RATIO if is_selected else outline_width * 2.0
	draw_circle(center + Vector2(0.0, shadow_offset), radius, BoardTheme.PIECE_SHADOW)
	draw_circle(center, radius, BoardTheme.piece_fill(piece_id, piece_side))
	draw_circle(center, radius, BoardTheme.PIECE_OUTLINE, false, outline_width, true)
	draw_circle(center, radius * 0.72, BoardTheme.PIECE_OUTLINE, false, outline_width * 0.6, true)
	if is_selected:
		var ring_width: float = _layout.square_size * SELECTION_RING_WIDTH_RATIO
		draw_circle(center, radius + ring_width / 2.0, BoardTheme.SELECTION_RING, false, ring_width, true)
	if piece_side == Piece.Side.NONE:
		var font_size: int = maxi(int(radius * 0.9), 8)
		_draw_centered_text(get_theme_default_font(), font_size, str(piece_id), center, BoardTheme.PIECE_LABEL)


## Returns the side of [param piece_id] on the bound board.
func _piece_side(piece_id: int) -> Piece.Side:
	var piece: Piece = _playable.get_board().get_piece(piece_id)
	if piece == null:
		return Piece.Side.NONE
	return piece.side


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
