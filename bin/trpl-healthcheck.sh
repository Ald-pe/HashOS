#!/usr/bin/env bash
# Pemeriksaan lokal untuk prototype. Tidak mengubah sistem dan tidak membutuhkan sudo.
set -euo pipefail

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
CONFIG_FILE="$ROOT_DIR/configs/project.env"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "GAGAL: salin configs/project.env.example menjadi configs/project.env terlebih dahulu." >&2
  exit 2
fi

read_value() {
  local key="$1"
  awk -F= -v wanted="$key" '$1 == wanted && $2 ~ /^".*"$/ { value=$0; sub(/^[^=]*="/, "", value); sub(/"$/, "", value); print value; exit }' "$CONFIG_FILE"
}
OS_NAME="$(read_value OS_NAME)"
OS_ID="$(read_value OS_ID)"
OS_VERSION="$(read_value OS_VERSION)"
BUILD_ID="$(read_value BUILD_ID)"
for key in OS_NAME OS_ID OS_VERSION BUILD_ID; do
  [[ -n "${!key}" ]] || { echo "GAGAL: ${key} belum diisi dalam configs/project.env." >&2; exit 3; }
done

printf '=== TRPL Custom OS Project Check ===\n'
printf 'Nama OS       : %s\n' "$OS_NAME"
printf 'ID dan versi  : %s %s\n' "$OS_ID" "$OS_VERSION"
printf 'Build         : %s\n\n' "$BUILD_ID"

printf '%-20s %s\n' 'Hostname' "$(hostname)"
printf '%-20s %s\n' 'Kernel' "$(uname -r)"
printf '%-20s %s\n' 'Mesin' "$(uname -m)"
printf '%-20s %s\n' 'Home' "$HOME"
printf '%-20s %s\n' 'Ruang root' "$(df -h / | awk 'NR==2 {print $4 " tersedia dari " $2}')"

for command_name in bash hostname uname df; do
  if command -v "$command_name" >/dev/null 2>&1; then
    printf '%-20s %s\n' "Perintah $command_name" PASS
  else
    printf '%-20s %s\n' "Perintah $command_name" GAGAL
    exit 3
  fi
done

printf '\nSTATUS: PASS - konfigurasi proyek dapat dibaca dan pemeriksaan lokal selesai.\n'
