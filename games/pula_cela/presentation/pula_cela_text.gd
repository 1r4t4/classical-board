class_name PulaCelaText
extends RefCounted
## User-facing texts of Pula-Cela (Brazilian Portuguese).

const GAME_TITLE: String = "Pula-Cela"
const PLAY_BUTTON: String = "Jogar"
const RULES_BUTTON: String = "Regra"
const QUIT_BUTTON: String = "Sair"
const RESTART_BUTTON: String = "Reiniciar"
const UNDO_BUTTON: String = "Voltar"
const STOP_BUTTON: String = "Parar"
const RULES_TITLE: String = "Regras do Pula-Cela"
const UNDERSTOOD_BUTTON: String = "Entendido"
const END_TITLE: String = "Fim de jogo"
const HANDSHAKE_BUTTON: String = "Apertar as mãos"

const RULES_TEXT: String = """Pula-Cela é jogado por duas pessoas, uma com as peças escuras e outra com as claras. As escuras começam.

Início: cada jogador tem 9 peças. As escuras preenchem o quadrado 3x3 do canto inferior esquerdo (a1-c3) e as claras o quadrado 3x3 do canto oposto (f6-h8).

Objetivo: dominar o quadrado 3x3 onde o adversário começou. O quadrado está dominado quando todas as 9 casas têm uma peça e pelo menos uma delas é sua.

Movimento: na sua vez, mova uma peça sua 1 casa para qualquer direção, para uma casa vazia. Se houver uma peça ao lado (sua ou do adversário) e a casa logo depois estiver vazia, você pode saltar por cima dela. A peça saltada não é capturada.

Saltos em sequência: depois de um salto, você pode saltar de novo com a mesma peça, inclusive mudando de direção, quantas vezes quiser. Não é permitido voltar para a casa de onde a peça acabou de saltar. Se o único salto possível for voltar, o turno termina. Você decide quando parar. Não é permitido misturar passo e salto no mesmo turno.

Controles: toque ou clique na peça e depois no destino, ou arraste a peça. Durante os saltos, os destinos possíveis ficam destacados; use Parar para encerrar a sequência. A borda acesa do tabuleiro mostra de quem é a vez. Voltar desfaz o último turno."""

const VERDICT_MESSAGES: Dictionary[MoveRules.Verdict, String] = {
	MoveRules.Verdict.NOT_YOUR_TURN: "Essa peça não é sua.",
	MoveRules.Verdict.TOO_FAR: "A peça anda 1 casa, ou salta por cima de uma peça vizinha.",
	MoveRules.Verdict.SAME_SQUARE: "Escolha outra casa.",
	MoveRules.Verdict.OUT_OF_BOUNDS: "Destino fora do tabuleiro.",
	MoveRules.Verdict.SQUARE_OCCUPIED: "Essa casa já está ocupada.",
	MoveRules.Verdict.INVALID_JUMP: "Durante os saltos, só é possível saltar de novo ou parar.",
}


## Returns the plural name of [param side] ("Escuras" or "Claras").
static func side_name(side: Piece.Side) -> String:
	return "Escuras" if side == Piece.Side.DARK else "Claras"


## Returns whose turn it is, mentioning a jump sequence when
## [param jumping] is true.
static func turn_status(side: Piece.Side, jumping: bool) -> String:
	if jumping:
		return "Vez das %s: salte de novo ou toque em Parar." % side_name(side)
	return "Vez das %s." % side_name(side)


## Returns the message explaining [param verdict], with a generic fallback.
static func verdict_status(verdict: MoveRules.Verdict) -> String:
	return VERDICT_MESSAGES.get(verdict, "Lance inválido.")


## Returns the end-of-game message for [param result].
static func result_message(result: PulaCelaOutcome.Result) -> String:
	match result:
		PulaCelaOutcome.Result.DARK_WINS:
			return "Vitória das Escuras!"
		PulaCelaOutcome.Result.LIGHT_WINS:
			return "Vitória das Claras!"
	return ""
