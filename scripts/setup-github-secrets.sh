#!/usr/bin/env bash
# setup-github-secrets.sh - Add Vaultwarden secrets to GitHub repo via gh CLI
# Run from repo root after: gh auth login
# Usage: ./scripts/setup-github-secrets.sh
#
# Prompts for each secret. Values come from vaultwarden.env and credentials.json.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${REPO_ROOT}"

log() { echo "[$(date +%Y-%m-%dT%H:%M:%S)] $*"; }
die() { log "ERROR: $*"; exit 1; }

command -v gh >/dev/null 2>&1 || die "GitHub CLI (gh) required. Install: https://cli.github.com/"
gh auth status >/dev/null 2>&1 || die "Run 'gh auth login' first"

log "Adding Vaultwarden deployment secrets to GitHub repository..."
echo ""

# Deployment (SSH)
log "1/6 SERVER_HOST - Droplet IP or hostname"
gh secret set SERVER_HOST

log "2/6 SERVER_USER - SSH user (e.g. root)"
gh secret set SERVER_USER

log "3/6 SSH_PRIVATE_KEY - SSH private key for deployment"
gh secret set SSH_PRIVATE_KEY

# Vaultwarden (from vaultwarden.env)
log "4/6 VAULTWARDEN_ADMIN_TOKEN - Admin panel token (openssl rand -base64 48)"
gh secret set VAULTWARDEN_ADMIN_TOKEN

# Cloudflare tunnel (credentials.json as base64)
log "5/6 CLOUDFLARED_CREDENTIALS_B64 - Base64 of credentials.json"
log "  Generate: base64 -w0 credentials.json  (Linux) or base64 -i credentials.json  (macOS)"
log "  Paste the output when prompted:"
gh secret set CLOUDFLARED_CREDENTIALS_B64

# Cloudflare tunnel ID (from credentials.json or dashboard)
log "6/6 CLOUDFLARED_TUNNEL_ID - Tunnel UUID (e.g. 4ca1797d-1f38-4eb8-8ce6-9cf5ea61a9ba)"
gh secret set CLOUDFLARED_TUNNEL_ID

log "Done. All secrets configured."
