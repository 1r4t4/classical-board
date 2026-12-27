class_name TowerText
extends RefCounted
## User-facing texts of Tower (Brazilian Portuguese).
##
## Centralized here so they can later be moved to Godot translation files.

const GAME_TITLE: String = "Torre Maluca"
const PLAY_BUTTON: String = "Jogar"
const RULES_BUTTON: String = "Regra"
const QUIT_BUTTON: String = "Sair"
const RESTART_BUTTON: String = "Reiniciar"
const UNDO_BUTTON: String = "Voltar"
const RULES_TITLE: String = "Regras da Torre Maluca"
const UNDERSTOOD_BUTTON: String = "Entendido"
const END_TITLE: String = "Fim de jogo"
const HANDSHAKE_BUTTON: String = "Apertar as mãos"

const RULES_TEXT: String = """Torre Maluca é jogada por duas pessoas, uma com as peças escuras e outra com as claras. As escuras começam.

Início: cada jogador tem 12 peças, nas 6 casas centrais (colunas b a g) da sua primeira e da sua segunda fileira.

Torres: cada casa ocupada é uma torre, e ela pertence à cor da peça de cima. Uma torre sempre se move inteira e nunca se desfaz; ela só cresce.

Movimento: na sua vez, mova uma torre sua com exatamente 3 andadas. Cada andada vai para uma casa vizinha, em qualquer direção, inclusive na diagonal. Pode passar de novo por uma casa, mas não pode terminar na casa de onde saiu. Em cada casa por onde passa, se houver peças, de qualquer cor e de qualquer altura, sua torre sobe por cima e segue andando com elas. Até uma peça sozinha pode subir numa torre enorme.

Regra do desenvolvimento: se o seu lance completar uma fileira inteira (as 8 casas) com torres suas, na sua próxima vez você deve mover uma torre dessa fileira e terminar as 3 andadas em qualquer fileira à frente dela. Se nenhuma puder avançar, você joga normalmente.

Fim: perde quem ficar sem nenhuma torre. Se cada jogador ficar com apenas 1 torre, vence quem comanda a torre com mais peças (de qualquer cor). Se as duas torres tiverem a mesma altura, a partida termina empatada.

Controles: toque ou clique na sua torre e depois nas 3 casas do caminho, uma a uma (tocar de novo na última desfaz essa andada); ou arraste a torre passando pelas 3 casas e solte na última. A borda acesa do tabuleiro mostra de quem é a vez. Voltar desfaz o último lance."""

const VERDICT_MESSAGES: Dictionary[MoveRules.Verdict, String] = {
	MoveRules.Verdict.NOT_YOUR_TURN: "Essa torre não é sua.",
	MoveRules.Verdict.TOO_FAR: "Cada andada vai para uma casa vizinha.",
	MoveRules.Verdict.SAME_SQUARE: "A torre não pode terminar na casa de onde saiu.",
	MoveRules.Verdict.OUT_OF_BOUNDS: "Destino fora do tabuleiro.",
	MoveRules.Verdict.FORCED_MOVE_PENDING: "Regra do desenvolvimento: mova uma torre da fileira completa e termine à frente dela.",
	MoveRules.Verdict.SPLIT_STACK: "A torre precisa se mover inteira.",
	MoveRules.Verdict.WRONG_STEP_COUNT: "A torre precisa dar exatamente 3 andadas.",
}


## Returns the plural name of [param side] ("Escuras" or "Claras").
static func side_name(side: Piece.Side) -> String:
	return "Escuras" if side == Piece.Side.DARK else "Claras"


## Returns whose turn it is, including any development obligation on
## [param forced_rows] and, when a tower is selected, how many of its steps
## were taken ([param steps_taken] is negative when nothing is selected).
static func turn_status(side: Piece.Side, forced_rows: PackedInt32Array, steps_taken: int) -> String:
	var status: String = "Vez das %s." % side_name(side)
	if not forced_rows.is_empty():
		status = "Vez das %s: avance uma torre da %s." % [side_name(side), _rows_label(forced_rows)]
	if steps_taken >= 0:
		status += " Andadas: %d/%d." % [steps_taken, TowerRules.STEPS_PER_MOVE]
	return status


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
