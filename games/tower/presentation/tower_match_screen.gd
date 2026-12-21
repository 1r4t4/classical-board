class_name TowerMatchScreen
extends Control
## Match screen of Tower.
##
## Creates a [TowerMatch], binds it to the board view, lights the frame on
## the side to move, shows the turn and feedback, and wires the restart,
## undo, rules and quit buttons plus the end-of-game dialog.

@onready var _status_label: Label = %StatusLabel
@onready var _board_view: BoardView = %BoardView
@onready var _restart_button: Button = %RestartButton
@onready var _undo_button: Button = %UndoButton
@onready var _rules_button: Button = %RulesButton
@onready var _quit_button: Button = %QuitButton

## Builds the starting board. Can be replaced before the screen enters the
## tree (e.g. to start from a custom position).
var board_factory: Callable = TowerSetup.create_board

var _match: TowerMatch
var _rules_dialog: TowerRulesDialog = TowerRulesDialog.new()
var _end_dialog: TowerEndDialog = TowerEndDialog.new()
var _feedback: String = ""


## Builds the match and connects views, buttons and dialogs.
func _ready() -> void:
	_match = TowerMatch.new(board_factory)
	_board_view.bind(_match)
	add_child(_rules_dialog)
	add_child(_end_dialog)
	_setup_buttons()
	_board_view.square_pressed.connect(_on_square_pressed)
	_board_view.path_dragged.connect(_on_tower_dragged)
	_board_view.cancel_requested.connect(_on_cancel_requested)
	_match.state_changed.connect(_refresh)
	_match.game_over.connect(_end_dialog.open)
	_refresh()


## Cancels the selection when the "ui_cancel" action (Esc) is pressed.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_cancel_requested()
		get_viewport().set_input_as_handled()


## Labels and connects the four match buttons.
func _setup_buttons() -> void:
	_restart_button.text = TowerText.RESTART_BUTTON
	_undo_button.text = TowerText.UNDO_BUTTON
	_rules_button.text = TowerText.RULES_BUTTON
	_quit_button.text = TowerText.QUIT_BUTTON
	_restart_button.pressed.connect(_on_restart_pressed)
	_undo_button.pressed.connect(_on_undo_pressed)
	_rules_button.pressed.connect(_rules_dialog.open)
	_quit_button.pressed.connect(_on_quit_pressed)


## Forwards a click or tap to the match.
func _on_square_pressed(coord: Vector2i) -> void:
	_report(_match.press_square(coord))


## Forwards a dropped drag, with the squares it walked through, to the
## match.
func _on_tower_dragged(origin: Vector2i, steps: Array[Vector2i]) -> void:
	_report(_match.drag_path(origin, steps))


## Clears the selection.
func _on_cancel_requested() -> void:
	_report(_match.cancel_selection())


## Starts the match over.
func _on_restart_pressed() -> void:
	_feedback = ""
	_match.reset()


## Undoes the last move.
func _on_undo_pressed() -> void:
	_feedback = ""
	_match.undo()


## Returns to the start menu.
func _on_quit_pressed() -> void:
	get_tree().change_scene_to_file(TowerScenes.MENU)


## Keeps the rejection reason of [param outcome] as feedback, clearing it
## after any other action, and refreshes the screen.
func _report(outcome: PlayableBoard.ActionOutcome) -> void:
	if outcome == PlayableBoard.ActionOutcome.REJECTED:
		_feedback = TowerText.verdict_status(_match.get_last_verdict())
	elif outcome != PlayableBoard.ActionOutcome.IGNORED:
		_feedback = ""
	_refresh()


## Updates the status line, the lit frame edge and the undo button.
func _refresh() -> void:
	_undo_button.disabled = not _match.can_undo()
	if _match.is_over():
		_status_label.text = TowerText.result_message(_match.get_result())
		_board_view.set_edge_highlight(BoardView.EdgeHighlight.NONE)
		return
	var side: Piece.Side = _match.get_side_to_move()
	var steps_taken: int = _match.get_planned_path().size() if _match.get_selected_coord() != BoardCoord.NONE else -1
	var status: String = TowerText.turn_status(side, _match.get_forced_rows(), steps_taken)
	_status_label.text = status if _feedback.is_empty() else "%s %s" % [status, _feedback]
	var edge: BoardView.EdgeHighlight = BoardView.EdgeHighlight.BOTTOM if side == Piece.Side.DARK else BoardView.EdgeHighlight.TOP
	_board_view.set_edge_highlight(edge)
