class_name SimulatorMain
extends Control
## Composition root of the simulator.
##
## Creates the local [GameSession] with sandbox rules, binds it to the board
## view and translates action outcomes into status messages.

@onready var _board_view: BoardView = %BoardView
@onready var _hud: SimulatorHud = %Hud

var _session: GameSession


## Builds the session and connects the views.
func _ready() -> void:
	_session = GameSession.new(SandboxMoveRules.new(), SandboxSetup.create_board)
	_board_view.bind(_session)
	_board_view.square_pressed.connect(_on_square_pressed)
	_board_view.stack_dragged.connect(_on_stack_dragged)
	_board_view.cancel_requested.connect(_on_cancel_requested)
	_hud.reset_requested.connect(_on_reset_requested)
	_hud.exit_requested.connect(_on_exit_requested)


## Cancels the selection when the "ui_cancel" action (Esc) is pressed.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_cancel_requested()
		get_viewport().set_input_as_handled()


## Forwards a click to the session (moves only the selected piece) and
## reports the outcome.
func _on_square_pressed(coord: Vector2i) -> void:
	var moving_piece_ids: PackedInt32Array = PackedInt32Array()
	if _session.has_selection():
		moving_piece_ids.append(_session.get_selected_piece_id())
	_report_outcome(_session.press_square(coord), moving_piece_ids)


## Forwards a drag to the session (moves the whole stack) and reports the
## outcome.
func _on_stack_dragged(origin: Vector2i, destination: Vector2i) -> void:
	var moving_piece_ids: PackedInt32Array = _session.get_board().get_stack_at(origin)
	_report_outcome(_session.drag_stack(origin, destination), moving_piece_ids)


## Clears the selection and reports it.
func _on_cancel_requested() -> void:
	_report_outcome(_session.cancel_selection(), PackedInt32Array())


## Restores the initial position.
func _on_reset_requested() -> void:
	_session.reset()
	_hud.show_status(SimulatorText.RESET_STATUS)


## Returns to the console's collection menu.
func _on_exit_requested() -> void:
	get_tree().change_scene_to_file(ConsoleScenes.COLLECTION_MENU)


## Shows the status message for [param outcome]. [param moving_piece_ids]
## are the pieces that the action tried to move, used to describe moves.
func _report_outcome(outcome: PlayableBoard.ActionOutcome, moving_piece_ids: PackedInt32Array) -> void:
	var board: BoardState = _session.get_board()
	match outcome:
		PlayableBoard.ActionOutcome.SELECTED:
			var selected_id: int = _session.get_selected_piece_id()
			_hud.show_status(SimulatorText.selected_status(selected_id, board.get_piece_position(selected_id)))
		PlayableBoard.ActionOutcome.MOVED:
			_hud.show_status(_moved_status(board, moving_piece_ids))
		PlayableBoard.ActionOutcome.DESELECTED:
			_hud.show_status(SimulatorText.DESELECTED_STATUS)
		PlayableBoard.ActionOutcome.REJECTED:
			_hud.show_status(SimulatorText.verdict_status(_session.get_last_verdict()))


## Describes where [param moved_piece_ids] ended up on [param board].
func _moved_status(board: BoardState, moved_piece_ids: PackedInt32Array) -> String:
	var destination: Vector2i = board.get_piece_position(moved_piece_ids[0])
	var stack_height: int = board.get_stack_height(destination)
	if moved_piece_ids.size() == 1:
		return SimulatorText.moved_status(moved_piece_ids[0], destination, stack_height)
	return SimulatorText.stack_moved_status(moved_piece_ids.size(), destination, stack_height)
