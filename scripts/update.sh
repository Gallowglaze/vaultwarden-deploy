#!/usr/bin/env bash
# update.sh - Update Vaultwarden and cloudflared containers
# Usage: ./update.sh
# Pulls latest images, redeploys, prunes old images

set -euo pipefail

DEPLOY_DIR="${DEPLOY_DIR:-/opt/vaultwarden}"

log() { echo "[$(date +%Y-%m-%dT%H:%M:%S)] $*"; }

cd "${DEPLOY_DIR}"

log "Pulling latest images..."
docker compose pull

log "Recreating containers..."
docker compose up -d

log "Pruning unused images..."
docker image prune -f

log "Update complete."
