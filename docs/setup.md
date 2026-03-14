# Vaultwarden Setup Guide

This guide walks through initial deployment of Vaultwarden at `https://vault.devilops.org` using Docker and Cloudflare Tunnel.

## Server Requirements

- **OS**: Ubuntu 22.04 LTS or Debian 12 (or compatible)
- **RAM**: 512 MB minimum, 1 GB recommended
- **Storage**: 2 GB minimum for data + backups
- **Network**: Outbound HTTPS only (no inbound ports required)
- **Location**: Can run behind NAT or double NAT

## 1. Domain Setup in Cloudflare

1. Add `devilops.org` to Cloudflare (or ensure it's already there)
2. Create a DNS record for `vault.devilops.org`:
   - Type: `CNAME`
   - Name: `vault`
   - Target: `YOUR_TUNNEL_ID.cfargotunnel.com` (obtained when creating the tunnel)
   - Proxy: Proxied (orange cloud)

## 2. Create Cloudflare Tunnel

1. Log in to [Cloudflare Zero Trust](https://one.dash.cloudflare.com/)
2. Go to **Access** → **Tunnels**
3. Click **Create a tunnel**
4. Name: `vaultwarden`
5. Choose **Cloudflared** connector
6. Copy the **Install connector** command or download credentials

### Option A: Credentials File (Recommended)

1. On the tunnel setup page, under **Install connector**, select **Docker**
2. Download the credentials file or run the install command locally to generate it
3. Alternatively, install cloudflared on your machine and run:
   ```bash
   cloudflared tunnel create vaultwarden
   ```
4. Credentials are stored in `~/.cloudflared/<TUNNEL_ID>.json`
5. Copy this file to your server as `/opt/vaultwarden/cloudflared/credentials.json`

### Option B: Tunnel Token

1. After creating the tunnel, go to **Configure** → **Install connector**
2. Copy the **Quick Tunnel** or **Docker** token
3. The token includes ingress configuration when created via dashboard

## 3. Configure Tunnel Ingress

In Cloudflare Zero Trust → Tunnels → vaultwarden → **Public Hostname**:

| Hostname | Service Type | URL |
|----------|--------------|-----|
| vault.devilops.org | HTTP | `http://vaultwarden:80` |

For WebSocket support (live sync), ensure the HTTP route passes through `Upgrade` and `Connection` headers—Cloudflare Tunnel does this by default for HTTP services.

## 4. Obtain Credentials

- **Tunnel ID**: Shown in the tunnel URL or in the credentials JSON (`tunnel` field)
- **Credentials file**: `credentials.json` from `~/.cloudflared/` after `cloudflared tunnel create`

## 5. Configure GitHub Secrets (no .env files)

Secrets are stored in GitHub; the deploy workflow generates `vaultwarden.env` and `credentials.json` on the server.

1. Install and authenticate GitHub CLI:
   ```bash
   gh auth login
   ```

2. Run the setup script (from repo root):
   ```bash
   ./scripts/setup-github-secrets.sh
   ```

3. When prompted, provide:
   - `SERVER_HOST`, `SERVER_USER`, `SSH_PRIVATE_KEY` — for deployment
   - `VAULTWARDEN_ADMIN_TOKEN` — generate with `openssl rand -base64 48`
   - `CLOUDFLARED_CREDENTIALS_B64` — `base64 -w0 credentials.json` (Linux) or `base64 -i credentials.json` (macOS)
   - `CLOUDFLARED_TUNNEL_ID` — UUID from Cloudflare dashboard or credentials file

## 6. Cloudflared Configuration

The deploy workflow generates `config.yml` and `credentials.json` from GitHub secrets. Ensure `CLOUDFLARED_TUNNEL_ID` and `CLOUDFLARED_CREDENTIALS_B64` are set (see step 5).

## 7. First Deployment

### Manual Deployment

```bash
# Run install script (installs Docker, creates dirs, copies files)
sudo ./scripts/install-server.sh

# Configure GitHub secrets first (see step 5), then:
cd /opt/vaultwarden
docker compose up -d
```

### GitHub Actions Deployment

1. Add all repository secrets via `./scripts/setup-github-secrets.sh` (see step 5)
2. Push to `main` branch to trigger deployment
3. The workflow generates `vaultwarden.env` and `credentials.json` on the server from secrets

## 8. Verify

1. Visit `https://vault.devilops.org`
2. Create an account (if signups were enabled) or use an invitation
3. Admin panel: `https://vault.devilops.org/admin` (use `VAULTWARDEN_ADMIN_TOKEN` from GitHub secrets)
