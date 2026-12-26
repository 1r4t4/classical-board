class_name PulaCelaMatchScreen
extends Control
## Match screen of Pula-Cela.
##
## Creates a [PulaCelaMatch], binds it to the board view, marks the goal
## quadrants and the possible destinations of the selected piece, lights the
## frame on the side to move, and wires the restart, undo, stop, rules and
## quit buttons plus the end-of-game dialog.

const DARK_GOAL_TINT: Color = Color(0.15, 0.15, 0.15, 0.22)
const LIGHT_GOAL_TINT: Color = Color(1.0, 1.0, 1.0, 0.28)
const DESTINATION_TINT: Color = Color(0.25, 0.85, 0.35, 0.45)

@onready var _status_label: Label = %StatusLabel
@onready var _board_view: BoardView = %BoardView
@onready var _restart_button: Button = %RestartButton
@onready var _undo_button: Button = %UndoButton
@onready var _stop_button: Button = %StopButton
@onready var _rules_button: Button = %RulesButton
@onready var _quit_button: Button = %QuitButton

## Builds the starting board. Can be replaced before the screen enters the
## tree (e.g. to start from a custom position).
var board_factory: Callable = PulaCelaSetup.create_board

var _match: PulaCelaMatch
var _rules_dialog: PulaCelaRulesDialog = PulaCelaRulesDialog.new()
var _end_dialog: PulaCelaEndDialog = PulaCelaEndDialog.new()
var _feedback: String = ""


## Builds the match and connects views, buttons and dialogs.
func _ready() -> void:
	_match = PulaCelaMatch.new(board_factory)
	_board_view.bind(_match)
	add_child(_rules_dialog)
	add_child(_end_dialog)
	_setup_buttons()
	_board_view.square_pressed.connect(_on_square_pressed)
	_board_view.stack_dragged.connect(_on_piece_dragged)
	_board_view.cancel_requested.connect(_on_cancel_requested)
	_match.state_changed.connect(_refresh)
	_match.game_over.connect(_end_dialog.open)
	_refresh()


## Cancels the selection when the "ui_cancel" action (Esc) is pressed.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_cancel_requested()
		get_viewport().set_input_as_handled()


## Labels and connects the match buttons.
func _setup_buttons() -> void:
	_restart_button.text = PulaCelaText.RESTART_BUTTON
	_undo_button.text = PulaCelaText.UNDO_BUTTON
	_stop_button.text = PulaCelaText.STOP_BUTTON
	_rules_button.text = PulaCelaText.RULES_BUTTON
	_quit_button.text = PulaCelaText.QUIT_BUTTON
	_restart_button.pressed.connect(_on_restart_pressed)
	_undo_button.pressed.connect(_on_undo_pressed)
	_stop_button.pressed.connect(_on_stop_pressed)
	_rules_button.pressed.connect(_rules_dialog.open)
	_quit_button.pressed.connect(_on_quit_pressed)


## Forwards a click or tap to the match.
func _on_square_pressed(coord: Vector2i) -> void:
	_report(_match.press_square(coord))


## Forwards a drop to the match as a step or a jump.
func _on_piece_dragged(origin: Vector2i, destination: Vector2i) -> void:
	_report(_match.drag_piece(origin, destination))


## Clears the selection.
func _on_cancel_requested() -> void:
	_report(_match.cancel_selection())


## Ends the jump sequence in progress.
func _on_stop_pressed() -> void:
	_report(_match.stop_jumping())


## Starts the match over.
func _on_restart_pressed() -> void:
	_feedback = ""
	_match.reset()


## Undoes the last turn.
func _on_undo_pressed() -> void:
	_feedback = ""
	_match.undo()


## Returns to the Pula-Cela menu.
func _on_quit_pressed() -> void:
	get_tree().change_scene_to_file(PulaCelaScenes.MENU)


## Keeps the rejection reason of [param outcome] as feedback, clearing it
## after any other action, and refreshes the screen.
func _report(outcome: PlayableBoard.ActionOutcome) -> void:
	if outcome == PlayableBoard.ActionOutcome.REJECTED:
		_feedback = PulaCelaText.verdict_status(_match.get_last_verdict())
	elif outcome != PlayableBoard.ActionOutcome.IGNORED:
		_feedback = ""
	_refresh()


## Updates the status line, marks, lit frame edge and buttons.
func _refresh() -> void:
	_undo_button.disabled = not _match.can_undo()
	_stop_button.visible = _match.is_jumping()
	_board_view.set_marked_squares(_build_marks())
	if _match.is_over():
		_status_label.text = PulaCelaText.result_message(_match.get_result())
		_board_view.set_edge_highlight(BoardView.EdgeHighlight.NONE)
		return
	var side: Piece.Side = _match.get_side_to_move()
	var status: String = PulaCelaText.turn_status(side, _match.is_jumping())
	_status_label.text = status if _feedback.is_empty() else "%s %s" % [status, _feedback]
	var edge: BoardView.EdgeHighlight = BoardView.EdgeHighlight.BOTTOM if side == Piece.Side.DARK else BoardView.EdgeHighlight.TOP
	_board_view.set_edge_highlight(edge)


## Returns the square tints: each side's goal quadrant, plus the possible
## destinations of the selected piece.
func _build_marks() -> Dictionary[Vector2i, Color]:
	var marks: Dictionary[Vector2i, Color] = {}
	for coord: Vector2i in PulaCelaSetup.home_quadrant(Piece.Side.LIGHT):
		marks[coord] = DARK_GOAL_TINT
	for coord: Vector2i in PulaCelaSetup.home_quadrant(Piece.Side.DARK):
		marks[coord] = LIGHT_GOAL_TINT
	for coord: Vector2i in _match.get_destinations():
		marks[coord] = DESTINATION_TINT
	return marks
