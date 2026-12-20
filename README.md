# Board Game Simulator

Free-movement simulator built on the classic 8x8 checkers board. It is the
foundation of a board game that keeps the checkers board and pieces but uses
its own rules.

Current scope:

- 8x8 board with light and dark squares (a1 is dark, as in checkers).
- Four pieces starting on a1, c1, e1 and g1.
- Any piece can move to any of the 64 squares, including light squares.
- Several pieces can share a square (stacking).
- Mouse and touch input, reset button.

## Requirements

- [Godot 4.8](https://godotengine.org/download/) (standard build, not .NET).
- `git` and `bash` to install the test framework.

## Running

```bash
godot --path .
```

Or open `project.godot` in the Godot editor and press **F5**.

Controls:

| Action | Input |
| --- | --- |
| Select the top piece of a square | Left click / tap |
| Move the selected piece | Left click / tap on any other square |
| Walk down a stack, then deselect | Left click / tap the selected square again |
| Cancel the selection | Right click or `Esc` |
| Restore the initial position | **Reiniciar** button |

## Tests

Tests use [gdUnit4](https://github.com/godot-gdunit-labs/gdUnit4). The addon is
not committed; it is installed at a pinned commit (v7.0.0 line, the first one
supporting Godot 4.8) by:

```bash
./scripts/install_gdunit4.sh
```

Run the full suite headless (installs the addon automatically if missing):

```bash
./scripts/run_tests.sh
```

Set `GODOT_BIN` if the Godot binary is not on `PATH` as `godot`. Reports are
written to `reports/`.

## Architecture

```
src/
  domain/         Pure rules and state. No nodes, no input, testable headless.
  application/    GameSession: selection, move flow, reset.
  presentation/   Scenes, drawing, input and UI texts.
tests/            gdUnit4 suites mirroring src/.
```

- `BoardState` stores, for each square, a stack of piece ids (bottom to top).
- `MoveRules` is the abstract contract for move validation.
  `SandboxMoveRules` is the free-movement implementation used today; game
  variants will add new implementations without changing the board or views.
- `Move` carries the piece, origin and destination so it can be validated
  against any board snapshot (for example, a move received from a server).
- `GameSession` is the single entry point used by the UI. An online version
  can provide the same API while delegating `try_move` to a server.
- `BoardView` only renders a session and reports pressed squares; it never
  changes the game state.

## Roadmap

1. Local PC simulator (current).
2. Custom game rules as new `MoveRules` implementations.
3. Online PC version (Web export and/or networked session).
4. Mobile version (Android/iOS export; the UI already uses tap-friendly input
   and the GL Compatibility renderer).
