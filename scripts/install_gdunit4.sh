#!/usr/bin/env bash
set -euo pipefail

readonly GDUNIT4_REPOSITORY="https://github.com/godot-gdunit-labs/gdUnit4.git"
readonly GDUNIT4_COMMIT="0cd4eb79228fb36f61200905fa4c02afc8cfee10"

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target_dir="${project_root}/addons/gdUnit4"
work_dir="$(mktemp -d)"
trap 'rm -rf "${work_dir}"' EXIT

echo "Installing gdUnit4 ${GDUNIT4_COMMIT} into ${target_dir}"
git clone --quiet --filter=blob:none "${GDUNIT4_REPOSITORY}" "${work_dir}/gdUnit4"
git -C "${work_dir}/gdUnit4" checkout --quiet "${GDUNIT4_COMMIT}"

rm -rf "${target_dir}"
mkdir -p "${project_root}/addons"
cp -R "${work_dir}/gdUnit4/addons/gdUnit4" "${target_dir}"
rm -rf "${target_dir}/test"

echo "gdUnit4 installed."
