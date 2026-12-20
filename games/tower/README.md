# Tower

First game of the Classical Board collection. Rules are not defined yet.

Planned layout, mirroring `games/simulator/`:

```
games/tower/
  domain/         Tower rules (a MoveRules implementation) and initial setup.
  presentation/   Tower scene, HUD and texts.
tests/games/tower/
```

Tower code may depend on `core/`, but `core/` and other games must never
depend on Tower.
