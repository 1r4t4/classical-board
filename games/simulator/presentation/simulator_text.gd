class_name SimulatorText
extends RefCounted
## User-facing texts of the simulator (Brazilian Portuguese).
##
## Centralized here so they can later be moved to Godot translation files.

const TITLE: String = "Simulador de Tabuleiro"
const INSTRUCTIONS: String = "Clique em uma peça e depois em qualquer casa para mover só a peça de cima. Arraste para mover a pilha inteira. Clique de novo na mesma casa para alternar entre as peças da pilha. Botão direito ou Esc cancela a seleção."
const RESET_BUTTON: String = "Reiniciar"
const EXIT_BUTTON: String = "Sair"
const READY_STATUS: String = "Selecione uma peça."
const DESELECTED_STATUS: String = "Seleção cancelada."
const RESET_STATUS: String = "Tabuleiro reiniciado."

const VERDICT_MESSAGES: Dictionary[MoveRules.Verdict, String] = {
	MoveRules.Verdict.ACCEPTED: "Movimento aceito.",
	MoveRules.Verdict.EMPTY_MOVE: "Nenhuma peça para mover.",
	MoveRules.Verdict.DUPLICATE_PIECE: "A mesma peça aparece mais de uma vez no movimento.",
	MoveRules.Verdict.UNKNOWN_PIECE: "Peça desconhecida.",
	MoveRules.Verdict.ORIGIN_MISMATCH: "A peça não está mais na casa de origem.",
	MoveRules.Verdict.OUT_OF_BOUNDS: "Destino fora do tabuleiro.",
	MoveRules.Verdict.SAME_SQUARE: "A peça já está nessa casa.",
}


## Returns the status shown after selecting [param piece_id] on
## [param coord].
static func selected_status(piece_id: int, coord: Vector2i) -> String:
	return "Peça %d selecionada em %s. Escolha a casa de destino." % [piece_id, BoardCoord.to_notation(coord)]


## Returns the status shown after moving [param piece_id] to [param coord]
## where the stack now has [param stack_height] pieces.
static func moved_status(piece_id: int, coord: Vector2i, stack_height: int) -> String:
	var notation: String = BoardCoord.to_notation(coord)
	if stack_height > 1:
		return "Peça %d movida para %s (pilha com %d peças)." % [piece_id, notation, stack_height]
	return "Peça %d movida para %s." % [piece_id, notation]


## Returns the status shown after dragging a stack of [param piece_count]
## pieces to [param coord], where the stack now has [param stack_height]
## pieces.
static func stack_moved_status(piece_count: int, coord: Vector2i, stack_height: int) -> String:
	var notation: String = BoardCoord.to_notation(coord)
	if stack_height > piece_count:
		return "Pilha de %d peças movida para %s (pilha com %d peças)." % [piece_count, notation, stack_height]
	return "Pilha de %d peças movida para %s." % [piece_count, notation]


## Returns the message explaining [param verdict].
static func verdict_status(verdict: MoveRules.Verdict) -> String:
	return VERDICT_MESSAGES.get(verdict, "")
