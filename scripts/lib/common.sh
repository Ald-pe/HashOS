#!/usr/bin/env bash
# scripts/lib/common.sh - di-source, tidak dijalankan langsung.

DRY_RUN=false
SNAPSHOT_NAME=""
MODE="vm"
BACKUP_STAMP="${BACKUP_STAMP:-$(date +%Y%m%d-%H%M%S)}"

load_project_config() {
  local root="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
  local env_file="${root}/configs/project.env"
  [[ -f "${env_file}" ]] || { echo "ERROR: ${env_file} tidak ditemukan" >&2; return 1; }
  set -a
  # shellcheck disable=SC1090
  source "${env_file}"
  set +a
}

require_root() {
  [[ "${EUID:-$(id -u)}" -eq 0 ]] || { echo "ERROR: jalankan dengan sudo." >&2; exit 1; }
}

require_supported_target() {
  [[ "$(uname -s)" == "Linux" ]] || { echo "ERROR: target harus Linux." >&2; exit 1; }
  grep -q '^ID=ubuntu' /etc/os-release \
    || { echo "ERROR: target harus Ubuntu." >&2; exit 1; }
  if [[ "${MODE}" == "vm" ]] && systemd-detect-virt --chroot >/dev/null 2>&1; then
    echo "ERROR: terdeteksi chroot, mode vm tidak boleh dijalankan di sini." >&2
    exit 1
  fi
}

parse_mutation_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --dry-run) DRY_RUN=true; shift ;;
      --confirm-snapshot)
        [[ $# -ge 2 && "$2" != --* ]] || { echo "ERROR: --confirm-snapshot memerlukan nama snapshot" >&2; exit 64; }
        SNAPSHOT_NAME="$2"; shift 2 ;;
      --mode)
        [[ $# -ge 2 ]] || { echo "ERROR: --mode memerlukan nilai vm|image" >&2; exit 64; }
        MODE="$2"; shift 2 ;;
      *) echo "ERROR: argumen tidak dikenal: $1" >&2; exit 64 ;;
    esac
  done
  case "${MODE}" in
    vm|image) ;;
    *) echo "ERROR: --mode harus vm atau image (diterima: ${MODE})" >&2; exit 64 ;;
  esac
  if [[ "${DRY_RUN}" != "true" && -z "${SNAPSHOT_NAME}" ]]; then
    echo "ERROR: penerapan nyata memerlukan --confirm-snapshot NAMA (atau gunakan --dry-run)." >&2
    echo "       Argumen ini pengakuan operator; snapshot VirtualBox tetap diperiksa manual." >&2
    exit 64
  fi
}

run_cmd() {
  if [[ "${DRY_RUN}" == "true" ]]; then
    echo "[DRY-RUN][${MODE}] $*"
  else
    "$@"
  fi
}

BACKUP_STAMP="${BACKUP_STAMP:-$(date +%Y%m%d-%H%M%S)}"

# Apakah target sudah sama dengan source (isi, mode, pemilik)?
_target_sesuai() {
  local src="$1" dst="$2" mode="$3" owner="$4" group="$5"
  [[ -f "${dst}" && ! -L "${dst}" ]] || return 1
  cmp -s "${src}" "${dst}" || return 1
  [[ "$(stat -c '%a %U %G' "${dst}")" == "$(printf '%o' "$((8#${mode}))") ${owner} ${group}" ]]
}

install_file() {
  local src="$1" dst="$2" mode="${3:-0644}" owner="${4:-root}" group="${5:-root}"
  if [[ ! -f "${src}" ]]; then
    echo "ERROR: source tidak ada: ${src}" >&2
    return 1
  fi
  if _target_sesuai "${src}" "${dst}" "${mode}" "${owner}" "${group}"; then
    if [[ "${DRY_RUN}" == "true" ]]; then
      echo "[DRY-RUN] sudah sesuai, dilewati: ${dst}"
    else
      echo "[SKIP] sudah sesuai: ${dst}"
    fi
    return 0
  fi
  if [[ "${DRY_RUN}" == "true" ]]; then
    echo "[DRY-RUN] install -o ${owner} -g ${group} -m ${mode} ${src} ${dst}"
    return 0
  fi
  if [[ -e "${dst}" || -L "${dst}" ]]; then
    local bdir="/var/backups/${OS_ID:-nova-os}-pa3/${BACKUP_STAMP}"
    install -d -m 0700 "${bdir}$(dirname "${dst}")"
    cp -a "${dst}" "${bdir}${dst}"
    echo "[BACKUP] ${dst} -> ${bdir}${dst}"
  fi
  install -D -o "${owner}" -g "${group}" -m "${mode}" "${src}" "${dst}"
  echo "[APPLY] ${dst}"
}
