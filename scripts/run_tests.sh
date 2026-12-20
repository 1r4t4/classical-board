#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
godot_bin="${GODOT_BIN:-$(command -v godot || true)}"

if [[ -z "${godot_bin}" ]]; then
  echo "Godot binary not found. Set GODOT_BIN or add 'godot' to PATH." >&2
  exit 1
fi

if [[ ! -d "${project_root}/addons/gdUnit4" ]]; then
  "${project_root}/scripts/install_gdunit4.sh"
fi

cd "${project_root}"
"${godot_bin}" --headless --path . --import >/dev/null 2>&1 || true
"${godot_bin}" --headless --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd \
  -a res://tests \
  -rd res://reports \
  -c
