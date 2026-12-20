class_name SimulatorMain
extends Control
## Composition root of the simulator.
##
## Creates the local [GameSession] with sandbox rules, binds it to the board
## view and translates press outcomes into status messages.

@onready var _board_view: BoardView = %BoardView
@onready var _hud: SimulatorHud = %Hud

var _session: GameSession


## Builds the session and connects the views.
func _ready() -> void:
	_session = GameSession.new(SandboxMoveRules.new(), SandboxSetup.create_board)
	_board_view.bind(_session)
	_board_view.square_pressed.connect(_on_square_pressed)
	_board_view.cancel_requested.connect(_on_cancel_requested)
	_hud.reset_requested.connect(_on_reset_requested)


## Cancels the selection when the "ui_cancel" action (Esc) is pressed.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_cancel_requested()
		get_viewport().set_input_as_handled()


## Forwards a square press to the session and reports the outcome.
func _on_square_pressed(coord: Vector2i) -> void:
	var moving_piece_id: int = _session.get_selected_piece_id()
	var outcome: GameSession.PressOutcome = _session.press_square(coord)
	_report_outcome(outcome, moving_piece_id)


## Clears the selection and reports it.
func _on_cancel_requested() -> void:
	_report_outcome(_session.cancel_selection(), Piece.NO_ID)


## Restores the initial position.
func _on_reset_requested() -> void:
	_session.reset()
	_hud.show_status(SimulatorText.RESET_STATUS)


## Shows the status message for [param outcome]. [param moving_piece_id] is
## the piece that was selected before the press, used to describe moves.
func _report_outcome(outcome: GameSession.PressOutcome, moving_piece_id: int) -> void:
	var board: BoardState = _session.get_board()
	match outcome:
		GameSession.PressOutcome.SELECTED:
			var selected_id: int = _session.get_selected_piece_id()
			_hud.show_status(SimulatorText.selected_status(selected_id, board.get_piece_position(selected_id)))
		GameSession.PressOutcome.MOVED:
			var destination: Vector2i = board.get_piece_position(moving_piece_id)
			_hud.show_status(SimulatorText.moved_status(moving_piece_id, destination, board.get_stack_height(destination)))
		GameSession.PressOutcome.DESELECTED:
			_hud.show_status(SimulatorText.DESELECTED_STATUS)
		GameSession.PressOutcome.REJECTED:
			_hud.show_status(SimulatorText.verdict_status(_session.get_last_verdict()))
