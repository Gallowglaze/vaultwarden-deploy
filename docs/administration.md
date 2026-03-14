# Vaultwarden Administration

## Creating Users

With `SIGNUPS_ALLOWED=false`:

1. **Invitations** (if `INVITATIONS_ALLOWED=true`):
   - Admin panel → Users → Invite user
   - Enter email; user receives invitation link

2. **Manual creation** (admin panel):
   - Admin panel → Users → Add user
   - Enter email; set initial password or require user to set on first login

3. **Temporary signup** (if `SIGNUPS_ALLOWED=true`):
   - Enable signups temporarily, create account, disable again

## Accessing Admin Panel

1. Navigate to `https://vault.devilops.org/admin`
2. Enter your `ADMIN_TOKEN` (from `vaultwarden.env`)
3. Admin panel allows:
   - User management
   - Organization management
   - System health
   - Configuration overrides (stored in DB)

## Managing Backups

```bash
# Manual backup
./scripts/backup.sh /opt/vaultwarden/backups

# With encryption
ENCRYPT=true GPG_RECIPIENT=your@email.com ./scripts/backup.sh /backups

# Cron: daily at 3am
0 3 * * * /opt/vaultwarden/scripts/backup.sh /opt/vaultwarden/backups
```

See [backup-restore.md](backup-restore.md) for restore procedures.

## Updating Containers

```bash
cd /opt/vaultwarden
./scripts/update.sh
```

Or manually:
```bash
docker compose pull
docker compose up -d
docker image prune -f
```

## Troubleshooting

### Cannot reach https://vault.devilops.org

- Check cloudflared logs: `docker logs cloudflared`
- Verify tunnel is registered in Cloudflare Zero Trust
- Ensure DNS CNAME points to `TUNNEL_ID.cfargotunnel.com`
- Confirm credentials.json and config.yml are correct

### WebSocket / live sync not working

- Cloudflare Tunnel supports WebSocket; ensure `ENABLE_WEBSOCKET=true`
- Check browser console for WebSocket errors
- Mobile apps use push notifications, not WebSocket

### Admin panel returns 404

- Verify `ADMIN_TOKEN` is set in vaultwarden.env
- Check Vaultwarden logs: `docker logs vaultwarden`

### Database locked / SQLite errors

- Ensure only one Vaultwarden instance accesses the data directory
- Check disk space: `df -h /opt/vaultwarden`

### Container won't start (read-only filesystem)

- Vaultwarden needs write access to `/data` only; ensure volume is mounted
- tmpfs for `/tmp` is required when using `read_only: true`
