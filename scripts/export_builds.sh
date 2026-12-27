#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
godot_bin="${GODOT_BIN:-$(command -v godot || true)}"

if [[ -z "${godot_bin}" ]]; then
  echo "Godot binary not found. Set GODOT_BIN or add 'godot' to PATH." >&2
  exit 1
fi

version="$(sed -n 's/^config\/version="\(.*\)"/\1/p' "${project_root}/project.godot")"
if [[ -z "${version}" ]]; then
  echo "Project version not found in project.godot." >&2
  exit 1
fi

linux_dir="${project_root}/build/linux"
windows_dir="${project_root}/build/windows"
web_dir="${project_root}/build/web"
dist_dir="${project_root}/build/dist"

rm -rf "${linux_dir}" "${windows_dir}" "${web_dir}" "${dist_dir}"
mkdir -p "${linux_dir}" "${windows_dir}" "${web_dir}" "${dist_dir}"

cd "${project_root}"
"${godot_bin}" --headless --path . --import >/dev/null 2>&1 || true
"${godot_bin}" --headless --path . --export-release "Linux" "build/linux/classical-board.x86_64"
"${godot_bin}" --headless --path . --export-release "Windows" "build/windows/classical-board.exe"
"${godot_bin}" --headless --path . --export-release "Web" "build/web/index.html"

cp "${project_root}/linux/classical-board.png" "${linux_dir}/classical-board.png"
cp "${project_root}/linux/classical-board.desktop" "${linux_dir}/classical-board.desktop"
cp "${project_root}/scripts/install_linux_desktop.sh" "${linux_dir}/install_linux_desktop.sh"
chmod +x "${linux_dir}/install_linux_desktop.sh"

linux_archive="${dist_dir}/classical-board-${version}-linux-x86_64.tar.gz"
windows_archive="${dist_dir}/classical-board-${version}-windows-x86_64.zip"
web_archive="${dist_dir}/classical-board-${version}-web.zip"

tar -C "${linux_dir}" -czf "${linux_archive}" \
  classical-board.x86_64 \
  classical-board.png \
  classical-board.desktop \
  install_linux_desktop.sh
(
  cd "${windows_dir}"
  zip -q -r "${windows_archive}" classical-board.exe
)
(
  cd "${web_dir}"
  zip -q -r "${web_archive}" .
)

echo "Linux: ${linux_archive}"
echo "Windows: ${windows_archive}"
echo "Web: ${web_archive}"
echo "Web files: ${web_dir}"
