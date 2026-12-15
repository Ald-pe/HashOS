#!/usr/bin/env bash
# scripts/configure.sh - menerapkan overlay HashOS lewat recipe.py
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
source "${SCRIPT_DIR}/lib/common.sh"

parse_mutation_args "$@"
require_root
require_supported_target
load_project_config "${PROJECT_ROOT}"

RECIPE="${PROJECT_ROOT}/tools/team-studio/recipe.py"
[[ -f "${RECIPE}" ]] || { echo "ERROR: ${RECIPE} tidak ada" >&2; exit 1; }
[[ -d "${PROJECT_ROOT}/build/team-overlay" ]] \
  || { echo "ERROR: jalankan 'recipe.py prepare' dulu" >&2; exit 1; }

ARGS=(apply --root "${PROJECT_ROOT}" --mode "${MODE}")
if [[ "${DRY_RUN}" == "true" ]]; then
  ARGS+=(--dry-run)
fi
if [[ -n "${SNAPSHOT_NAME}" ]]; then
  ARGS+=(--confirm-snapshot "${SNAPSHOT_NAME}")
fi

echo "Menerapkan overlay ${OS_NAME} (${BUILD_ID}), mode=${MODE}, dry-run=${DRY_RUN}"
python3 "${RECIPE}" "${ARGS[@]}"

# --- Login: LightDM sebagai display manager (khusus VM) ---
if [[ "${MODE}" == "vm" ]]; then
  run_cmd bash -c "echo 'lightdm shared/default-x-display-manager select lightdm' | debconf-set-selections"
  run_cmd dpkg-reconfigure -f noninteractive lightdm
  run_cmd systemctl enable lightdm.service
  run_cmd systemctl set-default graphical.target
fi

echo "configure.sh selesai"
