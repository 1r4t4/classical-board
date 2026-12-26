# Pula-Cela

Local two-player game. Dark starts in a1-c3, light in f6-h8. Dark moves
first.

## Rules

- **Setup:** nine pieces per side, one per square, filling each side's home
  3x3 quadrant.
- **Goal:** dominate the quadrant where the opponent started. A quadrant is
  dominated when all nine squares hold a piece and at least one of them is
  yours.
- **Turn:** either one step to an empty neighbouring square (any of the
  eight directions), or a sequence of jumps.
- **Jump:** jump over an adjacent piece of either side and land on the empty
  square right behind it. The jumped piece is not captured.
- **Chaining:** after a jump the same piece may jump again, changing
  direction freely, as many times as the player wants. A jump may not land
  back on the square the piece came from with its previous jump; if going
  back is the only jump left, the turn ends. Steps and jumps are never
  mixed in one turn.
- **End:** the side that finishes its turn dominating its target wins. The
  end dialog closes with **Apertar as mãos**.

## Layout

```
games/pula_cela/
  game.cfg, icon.svg
  domain/
    pula_cela_setup.gd     Starting position, quadrants, side lookup.
    pula_cela_jumps.gd     Step and jump destinations.
    pula_cela_rules.gd     Move validation (MoveRules implementation).
    pula_cela_outcome.gd   Win detection.
  application/
    pula_cela_match.gd     Turns, selection, jump sequences, undo, reset.
  presentation/
    pula_cela_menu.*       Jogar, Regra, Sair.
    pula_cela_match_screen.* Board, Parar, Reiniciar, Voltar, Regra, Sair.
    pula_cela_rules_dialog.gd
    pula_cela_end_dialog.gd
    pula_cela_text.gd
    pula_cela_scenes.gd
tests/games/pula_cela/
```
