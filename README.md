# Classical Board

A collection of different games played on the classic 64-square board with
alternating colors, using checkers pieces. Each game keeps the board and the
pieces but has its own rules.

| Game | Folder | Status |
| --- | --- | --- |
| Tower | `games/tower/` | Playable (opens by default) |
| Board simulator | `games/simulator/` | Playable from the editor |

## Tower

Local two-player game (one device). The app opens on the Tower menu with
**Jogar**, **Regra** and **Sair**. See [games/tower/README.md](games/tower/README.md)
for the rules.

Match screen:

| Action | Input |
| --- | --- |
| Select an own tower | Left click / tap |
| Plan the three steps | Left click / tap three neighbouring squares in a row; the third plays the move |
| Remove the last planned step | Left click / tap the last step again |
| Move a tower by dragging | Press and drag through the three squares, release on the last |
| Cancel the selection | Tap the selected tower again, right click or `Esc` |
| Undo moves one by one | **Voltar** button |
| Start over | **Reiniciar** button |
| Read the rules | **Regra** button |
| Back to the menu | **Sair** button |

The lit strip on the board frame shows whose turn it is: bottom for dark,
top for light.

## Board simulator

Free-movement sandbox used to explore the board and the pieces. Open
`games/simulator/presentation/simulator_main.tscn` in the editor and press
**F6**.

- 8x8 board with light and dark squares (a1 is dark, as in checkers).
- Four pieces starting on a1, c1, e1 and g1.
- Any piece can move to any of the 64 squares, including light squares.
- Several pieces can share a square (stacking).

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
the Tower menu (`run/main_scene` in `project.godot`). To run another game,
open its main scene in the editor and press **F6**.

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
  domain/         Board, pieces (with optional side), moves, MoveRules. No nodes.
  application/    PlayableBoard contract and the simulator's GameSession.
  presentation/   Board layout, colors, pointer gestures, drag paths, BoardView.
games/
  simulator/      Free-movement rules, initial setup, scene, HUD and texts.
  tower/
    domain/       Setup, rules, development rule, end-of-game detection.
    application/  TowerMatch: turns, selection, undo, reset, result.
    presentation/ Menu, match screen, rules and end dialogs, texts.
tests/
  core/           Suites for core/, independent of any game.
  games/<game>/   Suites for each game.
```

- `BoardState` stores, for each square, a stack of piece ids (bottom to top),
  and can be duplicated for undo history.
- `MoveRules` is the abstract contract for move validation. Each game provides
  its own implementation (`SandboxMoveRules`, `TowerRules`).
- `Move` carries the pieces, origin and the path of squares walked (a single
  square for direct moves) so it can be validated against any board snapshot
  (for example, a move received from a server).
- `PlayableBoard` is what `BoardView` renders: the board, the selection and
  which squares can be dragged. `GameSession` (simulator) and `TowerMatch`
  (Tower) implement it. An online version can provide the same API while
  delegating moves to a server.
- `BoardView` only renders and reports clicks and drags; it never changes the
  game state.
- Class names are global in Godot, so game-specific classes are prefixed with
  the game name (`SimulatorHud`, `TowerMatch`, ...).

## Adding a game

1. Create `games/<game>/domain/` with a `MoveRules` implementation and a
   setup that builds the initial `BoardState`.
2. Create `games/<game>/application/` with a `PlayableBoard` implementation
   (or reuse `GameSession`).
3. Create `games/<game>/presentation/` with scenes that bind it to a
   `BoardView`.
4. Add tests under `tests/games/<game>/`.

## Roadmap

1. Local PC board simulator.
2. Tower, local two-player (current).
3. Online PC version (Web export and/or networked session).
4. Mobile version (Android/iOS export; the UI already uses tap-friendly input
   and the GL Compatibility renderer).
