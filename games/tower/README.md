# Tower

A game of the Classical Board collection: a local two-player game, one
side with dark pieces and the other with light pieces. Dark moves first.
The package manifest is `game.cfg` and the collection icon is `icon.svg`.

## Rules

- **Setup:** each side has 12 pieces on the six central squares (files b to
  g) of its first and second rows (b1 to g2 for dark; b7 to g8 for light).
- **Towers:** every occupied square is a tower, owned by the side of its top
  piece. A tower always moves as a whole and is never split; it only grows.
- **Movement:** on your turn, move one of your towers through exactly three
  steps, each to a neighbouring square in any of the eight directions.
  Squares may be visited again, but the tower cannot end on its origin. On
  every square it steps on, if there are pieces (any side, any height), the
  tower lands on top and keeps walking with them.
- **Development rule:** when your move completes a full row (all 8 squares)
  with towers you own, your next move must take a tower from that row and
  end its three steps on any row ahead of it. If no tower of that row has a
  row ahead, the obligation lapses.
- **End:** a side that owns no tower loses. If each side owns exactly one
  tower, the side commanding the taller tower (more pieces of any color)
  wins; towers of equal height draw. A dialog announces the result with the
  **Apertar as mãos** button.

## Layout

```
games/tower/
  domain/
    tower_board.gd        Tower ownership and direction helpers.
    tower_setup.gd        Starting position.
    tower_rules.gd        Move validation (MoveRules implementation).
    tower_development.gd  Full-row detection and forced development moves.
    tower_outcome.gd      Win, loss and draw detection.
  application/
    tower_match.gd        Turns, selection, moves, undo history, reset.
  presentation/
    tower_menu.*          Start menu (Jogar, Regra, Sair).
    tower_match_screen.*  Board, status, Reiniciar, Voltar, Regra, Sair.
    tower_rules_dialog.gd Rules dialog with the Entendido button.
    tower_end_dialog.gd   End-of-match dialog.
    tower_text.gd         User-facing texts (Portuguese).
    tower_scenes.gd       Scene paths for navigation.
tests/games/tower/
```

Tower code may depend on `core/`, but `core/` and other games must never
depend on Tower.
