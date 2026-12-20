class_name SimulatorHud
extends VBoxContainer
## Header with title, instructions, current status and the reset button.

## Emitted when the user presses the reset button.
signal reset_requested

@onready var _title_label: Label = %TitleLabel
@onready var _instructions_label: Label = %InstructionsLabel
@onready var _status_label: Label = %StatusLabel
@onready var _reset_button: Button = %ResetButton


## Fills the static texts and wires the reset button.
func _ready() -> void:
	_title_label.text = SimulatorText.TITLE
	_instructions_label.text = SimulatorText.INSTRUCTIONS
	_reset_button.text = SimulatorText.RESET_BUTTON
	_reset_button.pressed.connect(reset_requested.emit)
	show_status(SimulatorText.READY_STATUS)


## Displays [param message] in the status line.
func show_status(message: String) -> void:
	_status_label.text = message
