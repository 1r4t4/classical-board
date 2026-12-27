#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project_root="$(cd "${script_dir}/.." && pwd)"

if [[ -x "${script_dir}/classical-board.x86_64" ]]; then
  install_dir="${1:-${script_dir}}"
  icon_source="${script_dir}/classical-board.png"
  desktop_template="${script_dir}/classical-board.desktop"
else
  install_dir="${1:-${HOME}/Jogos/classical-board}"
  icon_source="${project_root}/linux/classical-board.png"
  desktop_template="${project_root}/linux/classical-board.desktop"
fi

binary_path="${install_dir}/classical-board.x86_64"

copy_if_different() {
  local source_path="$1"
  local destination_path="$2"
  if [[ "$(realpath "${source_path}")" == "$(realpath "${destination_path}")" ]]; then
    return 0
  fi
  cp "${source_path}" "${destination_path}"
}

write_desktop_file() {
  local destination_path="$1"
  local contents="$2"
  local temporary_path="${destination_path}.tmp"
  printf '%s\n' "${contents}" > "${temporary_path}"
  mv -f "${temporary_path}" "${destination_path}"
}

if [[ ! -x "${binary_path}" ]]; then
  echo "Linux binary not found or not executable: ${binary_path}" >&2
  exit 1
fi

if [[ ! -f "${icon_source}" || ! -f "${desktop_template}" ]]; then
  echo "Desktop assets not found." >&2
  exit 1
fi

applications_dir="${HOME}/.local/share/applications"
icons_dir="${HOME}/.local/share/icons/hicolor/256x256/apps"
desktop_target="${applications_dir}/tabuleiro-classico-app.desktop"
legacy_desktop_target="${applications_dir}/classical-board.desktop"
stale_desktop_target="${applications_dir}/tabuleiro-classico.desktop"
icon_target="${icons_dir}/classical-board.png"
local_desktop="${install_dir}/classical-board.desktop"
local_icon="${install_dir}/classical-board.png"

mkdir -p "${applications_dir}" "${icons_dir}" "${install_dir}"
copy_if_different "${icon_source}" "${icon_target}"
copy_if_different "${icon_source}" "${local_icon}"
desktop_contents="$(sed \
  -e "s|@EXEC@|${binary_path}|g" \
  -e "s|@ICON@|classical-board|g" \
  -e "s|^Exec=.*|Exec=${binary_path}|" \
  "${desktop_template}")"
rm -f "${desktop_target}" "${legacy_desktop_target}" "${stale_desktop_target}"
write_desktop_file "${desktop_target}" "${desktop_contents}"

local_desktop_contents="$(sed \
  -e "s|@EXEC@|${binary_path}|g" \
  -e "s|@ICON@|${local_icon}|g" \
  -e "s|^Exec=.*|Exec=${binary_path}|" \
  "${desktop_template}")"
write_desktop_file "${local_desktop}" "${local_desktop_contents}"
chmod +x "${local_desktop}"

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "${applications_dir}" >/dev/null 2>&1 || true
fi

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f -t "${HOME}/.local/share/icons/hicolor" >/dev/null 2>&1 || true
fi

echo "Installed launcher: ${desktop_target}"
echo "Installed folder shortcut: ${local_desktop}"
