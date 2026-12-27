# Classical Board

A console for games played on the classic 64-square board with alternating
colors. Each game keeps the board and the pieces but has its own rules.

Current version: **1.0.1** (`application/config/version` in `project.godot`).

The app opens on the collection menu, which discovers every installed game
and shows its icon and name. **Sair** inside a game returns to the
collection.

| Game | Folder | Status |
| --- | --- | --- |
| Tower | `games/tower/` | Playable |
| Pula-Cela | `games/pula_cela/` | Playable |
| Board simulator | `games/simulator/` | Playable |

## Game packages

Each folder under `games/` is one installable game:

```
games/<game_id>/
  game.cfg        Manifest: name, entry scene, icon, order.
  icon.svg        Icon shown in the collection.
  domain/         Rules, setup, win detection.
  application/    Match or session logic (implements PlayableBoard).
  presentation/   Scenes, dialogs and texts.
```

`game.cfg` example:

```
[game]
name="Pula-Cela"
entry_scene="presentation/pula_cela_menu.tscn"
icon="icon.svg"
order=20
```

Paths in the manifest are relative to the game folder. A folder without a
valid manifest is skipped. Today the console scans `res://games`; the same
discovery code accepts any folder, so downloaded games can live elsewhere
later.

## Requirements

- [Godot 4.8](https://godotengine.org/download/) (standard build, not .NET).
- `git` and `bash` to install the test framework.

## Running

```bash
godot --path .
```

Or open `project.godot` in the Godot editor and press **F5**. To run one
game directly, open its entry scene and press **F6**.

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

## Export

Desktop and web packages are produced from the presets in
`export_presets.cfg`. Install the Godot 4.8 export templates first
(**Editor > Manage Export Templates**), then run:

```bash
./scripts/export_builds.sh
```

The script writes:

- `build/dist/classical-board-<version>-linux-x86_64.tar.gz`
- `build/dist/classical-board-<version>-windows-x86_64.zip`
- `build/dist/classical-board-<version>-web.zip`
- unpacked web files in `build/web/`

`build/` stays out of git. Desktop archives and the playable web link are
meant for GitHub Releases and GitHub Pages, not for the source tree.

On Linux, install the applications-menu launcher after extracting the
archive:

```bash
./install_linux_desktop.sh
```

That writes `~/.local/share/applications/tabuleiro-classico-app.desktop` and the
hicolor icon, so **Tabuleiro clássico** appears in the Ubuntu program
menu. The raw `.x86_64` file still looks like a generic executable in the
file manager; use the `.desktop` shortcut instead.

To try the web build locally:

```bash
python3 -m http.server 8000 --directory build/web
```

Then open `http://127.0.0.1:8000`. The web preset keeps thread support off,
so GitHub Pages can host it without extra HTTP headers.

## Architecture

A single Godot project. Shared code lives in `core/` and `console/`; each
game lives in its own folder under `games/` and depends only on `core/`
(plus `ConsoleScenes` to return to the collection).

```
console/                Collection menu and console texts.
core/
  domain/               Board, pieces, moves, MoveRules. No nodes.
  application/          PlayableBoard contract, game descriptor and catalog.
  presentation/         Board layout, colors, gestures, drag paths, BoardView.
games/<game>/           One folder per game (see Game packages).
tests/
  core/                 Suites for core/, independent of any game.
  games/<game>/         Suites for each game.
  fixtures/             Sample game folders for catalog tests.
```

- `BoardState` stores, for each square, a stack of piece ids (bottom to top),
  and can be duplicated for undo history and rule simulation.
- `MoveRules` is the abstract contract for move validation. Each game provides
  its own implementation.
- `Move` carries the pieces, origin and the path of squares walked.
- `PlayableBoard` is what `BoardView` renders: the board, the selection and
  which squares can be dragged. Each game implements it.
- `BoardView` only renders and reports clicks and drags; games can tint
  squares through `set_marked_squares`.
- `GameCatalog` discovers games from their manifests.
- Class names are global in Godot, so game-specific classes are prefixed with
  the game name (`TowerMatch`, `PulaCelaMatch`, ...).

## Adding a game

1. Create `games/<game_id>/` with `game.cfg` and `icon.svg`.
2. Add `domain/` with a `MoveRules` implementation and a setup.
3. Add `application/` with a `PlayableBoard` implementation.
4. Add `presentation/` with the entry scene named in the manifest; its exit
   button returns to `ConsoleScenes.COLLECTION_MENU`.
5. Add tests under `tests/games/<game_id>/`.

## Roadmap

1. Local board simulator.
2. Tower and Pula-Cela, local two-player (current).
3. Downloadable game packages.
4. Online PC version (Web export and/or networked session).
5. Mobile version (Android/iOS export; the UI already uses tap-friendly input
   and the GL Compatibility renderer).


## Language

The playable interface is in Brazilian Portuguese. That is a deliberate
choice to value Brazilian game-development culture. Source code, comments,
tests and this repository stay in English, so the project remains easy to
read and contribute to internationally.

### TODO: English interface

Contributions for an English version of the player-facing texts are welcome.
Today those strings live in:

- `console/console_text.gd`
- `games/tower/presentation/tower_text.gd`
- `games/pula_cela/presentation/pula_cela_text.gd`
- `games/simulator/presentation/simulator_text.gd`

A natural next step is to move them to Godot translation files, keep
Brazilian Portuguese as the fallback, and add English as a second locale.
The project already reserves this configuration in `project.godot`:

```
[internationalization]

locale/fallback="pt_BR"
```

When English translations exist, they can be registered like this:

```
[internationalization]

locale/translations=PackedStringArray("res://locale/classical_board.en.translation")
locale/fallback="pt_BR"
```

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).
Copyright (c) 2026 Iratã Campos.
