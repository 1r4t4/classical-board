# Classical Board Agent Rules

## Versioning

- Every change set on a branch must bump the project version before the task is complete.
- The official version lives in `project.godot` as `application/config/version`.
- Keep these files in sync with that value:
  - `README.md`
  - `tests/core/application/test_project_metadata.gd`
- Use semantic versioning:
  - patch (`1.0.1`) for fixes and small adjustments
  - minor (`1.1.0`) for new features that stay compatible
  - major (`2.0.0`) for incompatible changes
- Every branch must be associated with exactly one target version.
- Do not reuse a version that already exists on `main` or in a published release.
- Export package names come from `project.godot`, so the bump must happen before building release artifacts.
