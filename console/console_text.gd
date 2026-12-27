class_name ConsoleText
extends RefCounted
## User-facing texts of the console shell (Brazilian Portuguese).

const WINDOW_TITLE: String = "O tabuleiro clássico"
const TITLE: String = "Coleção de Jogos"
const QUIT_BUTTON: String = "Sair"
const EMPTY_COLLECTION: String = "Nenhum jogo instalado."
const PREVIOUS_PAGE: String = "Anterior"
const NEXT_PAGE: String = "Próxima"


## Returns the page indicator text, e.g. "Página 1 de 3".
static func page_label(page_number: int, page_count: int) -> String:
	return "Página %d de %d" % [page_number, page_count]
