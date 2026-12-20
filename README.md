# Classical Board

A collection of different games played on the classic 64-square board with
alternating colors, using checkers pieces. Each game keeps the board and the
pieces but has its own rules.

| Game | Folder | Status |
| --- | --- | --- |
| Board simulator | `games/simulator/` | Playable (opens by default) |
| Tower | `games/tower/` | Planned, rules not defined yet |

## Board simulator

Free-movement sandbox used to explore the board and the pieces:

- 8x8 board with light and dark squares (a1 is dark, as in checkers).
- Four pieces starting on a1, c1, e1 and g1.
- Any piece can move to any of the 64 squares, including light squares.
- Several pieces can share a square (stacking).
- Mouse and touch input, reset button.

Controls:

| Action | Input |
| --- | --- |
| Select the top piece of a square | Left click / tap |
| Move only the selected piece | Left click / tap on any other square |
| Move a whole stack (or a single piece) | Press, drag and drop on another square |
| Walk down a stack, then deselect | Left click / tap the selected square again |
| Cancel the selection | Right click or `Esc` |
| Restore the initial position | **Reiniciar** button |

## Requirements

- [Godot 4.8](https://godotengine.org/download/) (standard build, not .NET).
- `git` and `bash` to install the test framework.

## Running

```bash
godot --path .
```

Or open `project.godot` in the Godot editor and press **F5**. The app opens
the board simulator (`run/main_scene` in `project.godot`). To run another
game, open its main scene in the editor and press **F6**.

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

A single Godot project. Shared board code lives in `core/`; each game lives in
its own folder under `games/` and depends only on `core/`.

```
core/
  domain/         Board, pieces, moves and the MoveRules contract. No nodes.
  application/    GameSession: selection, move flow, reset.
  presentation/   Board layout, colors and the BoardView control.
games/
  simulator/      Free-movement rules, initial setup, scene, HUD and texts.
  tower/          First game (placeholder).
tests/
  core/           Suites for core/, independent of any game.
  games/<game>/   Suites for each game.
```

- `BoardState` stores, for each square, a stack of piece ids (bottom to top).
- `MoveRules` is the abstract contract for move validation. Each game provides
  its own implementation (the simulator uses `SandboxMoveRules`).
- `Move` carries the piece, origin and destination so it can be validated
  against any board snapshot (for example, a move received from a server).
- `GameSession` is the single entry point used by a game's UI. An online
  version can provide the same API while delegating `try_move` to a server.
- `BoardView` only renders a session and reports pressed squares; it never
  changes the game state.
- Class names are global in Godot, so game-specific classes are prefixed with
  the game name (`SimulatorHud`, `SimulatorText`, ...).

## Adding a game

1. Create `games/<game>/domain/` with a `MoveRules` implementation and a
   setup that builds the initial `BoardState`.
2. Create `games/<game>/presentation/` with a scene that creates a
   `GameSession` and binds it to a `BoardView`.
3. Add tests under `tests/games/<game>/`.

## Roadmap

1. Local PC board simulator (current).
2. Tower and other games as new `MoveRules` implementations.
3. Online PC version (Web export and/or networked session).
4. Mobile version (Android/iOS export; the UI already uses tap-friendly input
   and the GL Compatibility renderer).
