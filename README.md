# Vaultwarden Deployment

Production-ready, security-focused self-hosted [Vaultwarden](https://github.com/dani-garcia/vaultwarden) deployment at **https://vault.devilops.org**.

- **Docker Compose** stack (Vaultwarden + Cloudflare Tunnel)
- **No open inbound ports** — Cloudflare Tunnel only
- **GitHub Actions** deployment on push to `main`
- **NAT-friendly** — works behind NAT or double NAT

## Architecture

```
Internet
    │
    ▼
Cloudflare Edge (TLS)
    │
    ▼
Cloudflare Tunnel (cloudflared)
    │
    ▼
Docker network (vaultwarden-net)
    │
    ▼
Vaultwarden container
    │
    ▼
/opt/vaultwarden/data (persistent)
```

**Security**: Vaultwarden has no exposed ports. Only cloudflared reaches it over the internal Docker network. All public access is via Cloudflare TLS.

## Quick Start

### 1. Server Setup

```bash
# Clone this repo on your droplet
git clone https://github.com/YOUR_ORG/vaultwarden-deploy.git
cd vaultwarden-deploy

# Run install script (Docker, directories, copy files)
sudo ./scripts/install-server.sh
```

### 2. Configure

1. **Cloudflare Tunnel**: Create tunnel, add `vault.devilops.org` → `http://vaultwarden:80`
2. **Credentials**: Place `credentials.json` in `/opt/vaultwarden/cloudflared/`
3. **Config**: Edit `/opt/vaultwarden/cloudflared/config.yml` with tunnel ID
4. **Vaultwarden**: Edit `/opt/vaultwarden/vaultwarden.env`:
   - `DOMAIN=https://vault.devilops.org`
   - `ADMIN_TOKEN=$(openssl rand -base64 48)`
   - `SIGNUPS_ALLOWED=false`

### 3. Deploy

```bash
cd /opt/vaultwarden
docker compose up -d
```

Or push to `main` after configuring GitHub secrets (`SERVER_HOST`, `SERVER_USER`, `SSH_PRIVATE_KEY`).

## Repository Structure

```
vaultwarden-deploy/
├── deploy/
│   ├── docker-compose.yml
│   ├── vaultwarden.env.example
│   ├── cloudflared-config.yml.example
│   └── cloudflared.env.example
├── scripts/
│   ├── install-server.sh
│   ├── backup.sh
│   ├── restore.sh
│   └── update.sh
├── docs/
│   ├── setup.md
│   ├── administration.md
│   ├── backup-restore.md
│   └── security.md
├── .github/workflows/
│   └── deploy.yml
└── README.md
```

## Maintenance Commands

| Task | Command |
|------|---------|
| Update containers | `./scripts/update.sh` |
| Backup | `./scripts/backup.sh /opt/vaultwarden/backups` |
| Restore | `./scripts/restore.sh /path/to/backup.tar.gz` |
| Admin panel | https://vault.devilops.org/admin |

## Documentation

- [Setup Guide](docs/setup.md) — Server requirements, Cloudflare, first deployment
- [Administration](docs/administration.md) — Users, admin panel, troubleshooting
- [Backup & Restore](docs/backup-restore.md) — Backup procedure, disaster recovery
- [Security](docs/security.md) — Hardening, Argon2, Cloudflare Access

## GitHub Secrets (for CI/CD)

All secrets are stored in GitHub; no `.env` files in the repo. Use `./scripts/setup-github-secrets.sh` (requires `gh auth login`).

| Secret | Description |
|--------|-------------|
| `SERVER_HOST` | Droplet IP or hostname |
| `SERVER_USER` | SSH user (e.g. `root`) |
| `SSH_PRIVATE_KEY` | Private key for SSH |
| `VAULTWARDEN_ADMIN_TOKEN` | Admin panel token (`openssl rand -base64 48`) |
| `CLOUDFLARED_CREDENTIALS_B64` | Base64 of `credentials.json` |
| `CLOUDFLARED_TUNNEL_ID` | Tunnel UUID from Cloudflare |

## License

MIT
