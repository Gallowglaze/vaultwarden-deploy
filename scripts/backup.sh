#!/usr/bin/env bash
# backup.sh - Backup Vaultwarden data directory
# Usage: ./backup.sh [backup-dir]
# Output: vaultwarden-backup-YYYY-MM-DD.tar.gz (optionally .gpg encrypted)
# Cron: 0 3 * * * /opt/vaultwarden/scripts/backup.sh /backups

set -euo pipefail

DATA_DIR="${DATA_DIR:-/opt/vaultwarden/data}"
BACKUP_BASE="${1:-/opt/vaultwarden/backups}"
DATE=$(date +%Y-%m-%d)
BACKUP_NAME="vaultwarden-backup-${DATE}.tar.gz"
BACKUP_PATH="${BACKUP_BASE}/${BACKUP_NAME}"
ENCRYPT="${ENCRYPT:-false}"
GPG_RECIPIENT="${GPG_RECIPIENT:-}"

log() { echo "[$(date +%Y-%m-%dT%H:%M:%S)] $*"; }

mkdir -p "${BACKUP_BASE}"

# Optional: stop Vaultwarden for consistent SQLite backup (recommended for production)
STOP_FOR_BACKUP="${STOP_FOR_BACKUP:-false}"
DEPLOY_DIR="${DEPLOY_DIR:-/opt/vaultwarden}"
if [[ "${STOP_FOR_BACKUP}" == "true" ]]; then
  log "Stopping Vaultwarden for consistent backup..."
  (cd "${DEPLOY_DIR}" && docker compose stop vaultwarden) || true
fi

log "Starting backup of ${DATA_DIR}..."
if [[ -d "${DATA_DIR}" ]]; then
  tar -czf "${BACKUP_PATH}" -C "$(dirname "${DATA_DIR}")" "$(basename "${DATA_DIR}")"
  log "Created ${BACKUP_PATH} ($(du -h "${BACKUP_PATH}" | cut -f1))"
else
  log "ERROR: Data directory ${DATA_DIR} not found"
  exit 1
fi

if [[ "${ENCRYPT}" == "true" && -n "${GPG_RECIPIENT}" ]]; then
  log "Encrypting with GPG for ${GPG_RECIPIENT}..."
  gpg --encrypt --recipient "${GPG_RECIPIENT}" "${BACKUP_PATH}"
  rm "${BACKUP_PATH}"
  log "Created ${BACKUP_PATH}.gpg"
fi

# Restart Vaultwarden if we stopped it
if [[ "${STOP_FOR_BACKUP}" == "true" ]]; then
  log "Starting Vaultwarden..."
  (cd "${DEPLOY_DIR}" && docker compose start vaultwarden) || true
fi

# Optional: retain only last N backups
RETENTION_DAYS="${RETENTION_DAYS:-7}"
find "${BACKUP_BASE}" -name "vaultwarden-backup-*.tar.gz*" -mtime +${RETENTION_DAYS} -delete 2>/dev/null || true

log "Backup complete."
