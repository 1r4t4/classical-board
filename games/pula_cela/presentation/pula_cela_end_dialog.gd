class_name PulaCelaEndDialog
extends AcceptDialog
## Dialog announcing the end of a match, closed with "Apertar as mãos".

const DIALOG_SIZE: Vector2i = Vector2i(420, 0)


## Fills the title and button label.
func _init() -> void:
	title = PulaCelaText.END_TITLE
	dialog_autowrap = true
	ok_button_text = PulaCelaText.HANDSHAKE_BUTTON


## Shows the message for [param result], centered on the screen.
func open(result: PulaCelaOutcome.Result) -> void:
	dialog_text = PulaCelaText.result_message(result)
	popup_centered(DIALOG_SIZE)
