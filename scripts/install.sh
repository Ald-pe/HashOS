#!/usr/bin/env bash
# scripts/install.sh - memasang paket dari packages/custom.list (khusus Ubuntu VM)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
source "${SCRIPT_DIR}/lib/common.sh"

parse_mutation_args "$@"
[[ "${MODE}" == "vm" ]] || { echo "ERROR: install.sh hanya untuk --mode vm" >&2; exit 64; }
require_root
require_supported_target
load_project_config "${PROJECT_ROOT}"

LIST="${PROJECT_ROOT}/packages/custom.list"
[[ -f "${LIST}" ]] || { echo "ERROR: ${LIST} tidak ada" >&2; exit 1; }

# baca daftar paket: abaikan baris kosong dan komentar (#)
mapfile -t PKGS < <(grep -Ev '^\s*(#|$)' "${LIST}")
[[ ${#PKGS[@]} -gt 0 ]] || { echo "ERROR: daftar paket kosong" >&2; exit 1; }

echo "Memasang ${#PKGS[@]} paket untuk ${OS_NAME} (${BUILD_ID})"
run_cmd apt-get update
run_cmd env DEBIAN_FRONTEND=noninteractive apt-get install -y "${PKGS[@]}"
echo "install.sh selesai (dry-run=${DRY_RUN})"
