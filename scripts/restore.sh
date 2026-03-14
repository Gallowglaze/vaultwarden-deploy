#!/usr/bin/env bash
# restore.sh - Restore Vaultwarden from backup
# Usage: ./restore.sh /path/to/vaultwarden-backup-YYYY-MM-DD.tar.gz
# For encrypted: ./restore.sh /path/to/vaultwarden-backup-YYYY-MM-DD.tar.gz.gpg
# WARNING: Stops containers and overwrites data. Ensure backup is valid.

set -euo pipefail

BACKUP_FILE="${1:?Usage: $0 /path/to/backup.tar.gz}"
DATA_DIR="${DATA_DIR:-/opt/vaultwarden/data}"
DEPLOY_DIR="${DEPLOY_DIR:-/opt/vaultwarden}"

log() { echo "[$(date +%Y-%m-%dT%H:%M:%S)] $*"; }
die() { log "ERROR: $*"; exit 1; }

[[ -f "${BACKUP_FILE}" ]] || die "Backup file not found: ${BACKUP_FILE}"

log "Stopping containers..."
cd "${DEPLOY_DIR}"
docker compose down

log "Backing up current data (safety)..."
if [[ -d "${DATA_DIR}" ]]; then
  mv "${DATA_DIR}" "${DATA_DIR}.pre-restore-$(date +%Y%m%d%H%M%S)"
fi

log "Restoring from ${BACKUP_FILE}..."
mkdir -p "$(dirname "${DATA_DIR}")"
if [[ "${BACKUP_FILE}" == *.gpg ]]; then
  gpg --decrypt "${BACKUP_FILE}" | tar -xzf - -C "$(dirname "${DATA_DIR}")"
else
  tar -xzf "${BACKUP_FILE}" -C "$(dirname "${DATA_DIR}")"
fi

log "Setting permissions..."
chown -R 1000:1000 "${DATA_DIR}" 2>/dev/null || true

log "Starting containers..."
docker compose up -d

log "Restore complete. Verify at https://vault.devilops.org"
