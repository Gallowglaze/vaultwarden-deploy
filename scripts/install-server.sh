#!/usr/bin/env bash
# install-server.sh - Prepare Ubuntu/Debian server for Vaultwarden + Cloudflare Tunnel
# Run as root or with sudo
# Usage: sudo ./install-server.sh

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEPLOY_DIR="/opt/vaultwarden"
DATA_DIR="${DEPLOY_DIR}/data"
CLOUDFLARED_DIR="${DEPLOY_DIR}/cloudflared"

log() { echo "[$(date +%Y-%m-%dT%H:%M:%S)] $*"; }
die() { log "ERROR: $*"; exit 1; }

[[ $(id -u) -eq 0 ]] || die "Run as root (sudo)"

log "Installing Docker..."
apt-get update -qq
apt-get install -y ca-certificates curl gnupg
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg
DISTRO="debian"
grep -qi ubuntu /etc/os-release 2>/dev/null && DISTRO="ubuntu"
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/${DISTRO} $(. /etc/os-release && echo "${VERSION_CODENAME:-$VERSION}") stable" \
  | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt-get update -qq
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

log "Enabling Docker..."
systemctl enable docker
systemctl start docker

log "Creating directories..."
mkdir -p "${DATA_DIR}" "${CLOUDFLARED_DIR}"
chmod 700 "${CLOUDFLARED_DIR}"

log "Copying deployment files..."
cp -r "${REPO_ROOT}/deploy/"* "${DEPLOY_DIR}/"
mkdir -p "${DEPLOY_DIR}/scripts"
cp -r "${REPO_ROOT}/scripts/"*.sh "${DEPLOY_DIR}/scripts/"
chmod +x "${DEPLOY_DIR}/scripts/"*.sh
chmod 600 "${DEPLOY_DIR}/vaultwarden.env" 2>/dev/null || true

log "Setting up configuration templates (if not already configured)..."
[[ -f "${DEPLOY_DIR}/vaultwarden.env" ]] || cp "${DEPLOY_DIR}/vaultwarden.env.example" "${DEPLOY_DIR}/vaultwarden.env"
[[ -f "${CLOUDFLARED_DIR}/config.yml" ]] || cp "${DEPLOY_DIR}/cloudflared-config.yml.example" "${CLOUDFLARED_DIR}/config.yml"

log "Checking for Cloudflare credentials..."
if [[ ! -f "${CLOUDFLARED_DIR}/credentials.json" ]]; then
  log "WARNING: credentials.json not found. Create a tunnel and copy credentials:"
  log "  1. Cloudflare Zero Trust > Access > Tunnels > Create tunnel"
  log "  2. Name: vaultwarden"
  log "  3. Install connector > Docker > copy credentials to ${CLOUDFLARED_DIR}/credentials.json"
  log "  4. Add ingress: vault.devilops.org -> http://vaultwarden:80"
  log "  5. Update ${CLOUDFLARED_DIR}/config.yml with tunnel ID"
fi

log "Pulling images..."
cd "${DEPLOY_DIR}"
docker compose pull

log "Installation complete. Before starting:"
log "  1. Edit ${DEPLOY_DIR}/vaultwarden.env (DOMAIN, ADMIN_TOKEN)"
log "  2. Add ${CLOUDFLARED_DIR}/credentials.json from Cloudflare"
log "  3. Edit ${CLOUDFLARED_DIR}/config.yml (tunnel ID)"
log "  4. Run: cd ${DEPLOY_DIR} && docker compose up -d"
