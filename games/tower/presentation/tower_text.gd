class_name TowerText
extends RefCounted
## User-facing texts of Tower (Brazilian Portuguese).
##
## Centralized here so they can later be moved to Godot translation files.

const GAME_TITLE: String = "Torre"
const PLAY_BUTTON: String = "Jogar"
const RULES_BUTTON: String = "Regra"
const QUIT_BUTTON: String = "Sair"
const RESTART_BUTTON: String = "Reiniciar"
const UNDO_BUTTON: String = "Voltar"
const RULES_TITLE: String = "Regras da Torre"
const UNDERSTOOD_BUTTON: String = "Entendido"
const END_TITLE: String = "Fim de jogo"
const HANDSHAKE_BUTTON: String = "Apertar as mãos"

const RULES_TEXT: String = """Torre é jogada por duas pessoas, uma com as peças escuras e outra com as claras. As escuras começam.

Início: cada jogador tem 10 peças, 4 nas casas escuras da sua primeira fileira e 6 nas casas do meio (colunas b a g) da sua segunda fileira.

Torres: cada casa ocupada é uma torre, e ela pertence à cor da peça de cima. Uma torre sempre se move inteira e nunca se desfaz; ela só cresce.

Movimento: na sua vez, mova uma torre sua uma casa em qualquer direção, inclusive na diagonal. Se a casa de destino tiver peças, de qualquer cor e de qualquer altura, sua torre sobe por cima e passa a comandar a pilha. Até uma peça sozinha pode subir numa torre enorme.

Regra do desenvolvimento: se o seu lance completar uma fileira inteira (as 8 casas) com torres suas, na sua próxima vez você deve avançar uma torre dessa fileira uma casa para frente, reto ou na diagonal. Se nenhuma puder avançar, você joga normalmente.

Fim: perde quem ficar sem nenhuma torre. Se cada jogador ficar com apenas 1 torre, vence quem comanda a torre com mais peças (de qualquer cor). Se as duas torres tiverem a mesma altura, a partida termina empatada.

Controles: toque ou clique na sua torre e depois no destino, ou arraste a torre até o destino. A borda acesa do tabuleiro mostra de quem é a vez. Voltar desfaz o último lance."""

const VERDICT_MESSAGES: Dictionary[MoveRules.Verdict, String] = {
	MoveRules.Verdict.NOT_YOUR_TURN: "Essa torre não é sua.",
	MoveRules.Verdict.TOO_FAR: "A torre anda só uma casa por vez.",
	MoveRules.Verdict.SAME_SQUARE: "Escolha outra casa.",
	MoveRules.Verdict.OUT_OF_BOUNDS: "Destino fora do tabuleiro.",
	MoveRules.Verdict.FORCED_MOVE_PENDING: "Regra do desenvolvimento: avance uma torre da fileira completa.",
	MoveRules.Verdict.SPLIT_STACK: "A torre precisa se mover inteira.",
}


## Returns the plural name of [param side] ("Escuras" or "Claras").
static func side_name(side: Piece.Side) -> String:
	return "Escuras" if side == Piece.Side.DARK else "Claras"


## Returns whose turn it is, including any development obligation on
## [param forced_rows].
static func turn_status(side: Piece.Side, forced_rows: PackedInt32Array) -> String:
	if forced_rows.is_empty():
		return "Vez das %s." % side_name(side)
	return "Vez das %s: avance uma torre da %s." % [side_name(side), _rows_label(forced_rows)]


## Returns the message explaining [param verdict], with a generic fallback.
static func verdict_status(verdict: MoveRules.Verdict) -> String:
	return VERDICT_MESSAGES.get(verdict, "Lance inválido.")


## Returns the end-of-game message for [param result].
static func result_message(result: TowerOutcome.Result) -> String:
	match result:
		TowerOutcome.Result.DARK_WINS:
			return "Vitória das Escuras!"
		TowerOutcome.Result.LIGHT_WINS:
			return "Vitória das Claras!"
		TowerOutcome.Result.DRAW:
			return "Empate: as duas torres têm a mesma altura."
	return ""


## Formats [param rows] as rank numbers ("fileira 2", "fileiras 2 e 3").
static func _rows_label(rows: PackedInt32Array) -> String:
	var ranks: PackedStringArray = PackedStringArray()
	for row: int in rows:
		ranks.append(str(row + 1))
	if ranks.size() == 1:
		return "fileira %s" % ranks[0]
	return "fileiras %s e %s" % [", ".join(ranks.slice(0, ranks.size() - 1)), ranks[ranks.size() - 1]]
