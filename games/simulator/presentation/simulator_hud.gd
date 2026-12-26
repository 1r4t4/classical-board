class_name SimulatorHud
extends VBoxContainer
## Header with title, instructions, current status, and the reset and exit
## buttons.

## Emitted when the user presses the reset button.
signal reset_requested

## Emitted when the user presses the exit button.
signal exit_requested

@onready var _title_label: Label = %TitleLabel
@onready var _instructions_label: Label = %InstructionsLabel
@onready var _status_label: Label = %StatusLabel
@onready var _reset_button: Button = %ResetButton
@onready var _exit_button: Button = %ExitButton


## Fills the static texts and wires the buttons.
func _ready() -> void:
	_title_label.text = SimulatorText.TITLE
	_instructions_label.text = SimulatorText.INSTRUCTIONS
	_reset_button.text = SimulatorText.RESET_BUTTON
	_exit_button.text = SimulatorText.EXIT_BUTTON
	_reset_button.pressed.connect(reset_requested.emit)
	_exit_button.pressed.connect(exit_requested.emit)
	show_status(SimulatorText.READY_STATUS)


## Displays [param message] in the status line.
func show_status(message: String) -> void:
	_status_label.text = message
