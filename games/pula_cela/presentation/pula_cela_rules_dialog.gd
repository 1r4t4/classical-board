class_name PulaCelaRulesDialog
extends AcceptDialog
## Dialog showing the Pula-Cela rules with an "Entendido" button.
##
## The rules sit in a scrollable area and the dialog never grows past the
## screen, so the button stays reachable on small screens.

const MAX_DIALOG_SIZE: Vector2i = Vector2i(640, 720)
const SCREEN_MARGIN: int = 24


## Fills the title and button label and builds the scrollable rules text.
func _init() -> void:
	title = PulaCelaText.RULES_TITLE
	ok_button_text = PulaCelaText.UNDERSTOOD_BUTTON
	var rules_label: Label = Label.new()
	rules_label.text = PulaCelaText.RULES_TEXT
	rules_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(rules_label)
	add_child(scroll)


## Opens the dialog centered, sized to fit inside the screen.
func open() -> void:
	var screen_size: Vector2i = Vector2i(get_parent().get_viewport().get_visible_rect().size)
	var available: Vector2i = screen_size - Vector2i(SCREEN_MARGIN, SCREEN_MARGIN) * 2
	popup_centered(MAX_DIALOG_SIZE.min(available))
