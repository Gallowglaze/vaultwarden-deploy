# Backup and Restore

## Backup Procedure

### What Is Backed Up

- `/opt/vaultwarden/data` — SQLite database, attachments, config overrides, icons cache

### Manual Backup

```bash
./scripts/backup.sh [backup-destination-dir]
# Default: /opt/vaultwarden/backups
# Output: vaultwarden-backup-YYYY-MM-DD.tar.gz
```

### Encrypted Backup

```bash
ENCRYPT=true GPG_RECIPIENT=your@email.com ./scripts/backup.sh /secure/backups
# Creates vaultwarden-backup-YYYY-MM-DD.tar.gz.gpg
```

### Automated Backups (Cron)

```cron
# Daily at 3:00 AM
0 3 * * * /opt/vaultwarden/scripts/backup.sh /opt/vaultwarden/backups

# For consistent SQLite backup (stops container briefly):
0 3 * * * STOP_FOR_BACKUP=true /opt/vaultwarden/scripts/backup.sh /opt/vaultwarden/backups

# With 7-day retention (set via RETENTION_DAYS env)
```

### Off-Site Backup

- Copy backup files to S3, another server, or backup service
- Consider `rclone` or `rsync` for automated off-site sync

## Restore Procedure

### From Unencrypted Backup

```bash
./scripts/restore.sh /path/to/vaultwarden-backup-2025-03-14.tar.gz
```

### From Encrypted Backup

```bash
./scripts/restore.sh /path/to/vaultwarden-backup-2025-03-14.tar.gz.gpg
# GPG will prompt for passphrase if needed
```

### What the Restore Script Does

1. Stops Vaultwarden and cloudflared containers
2. Renames current data dir to `data.pre-restore-TIMESTAMP`
3. Extracts backup to data directory
4. Starts containers

## Disaster Recovery

### Full Server Loss

1. Provision new droplet (Ubuntu/Debian)
2. Clone this repository or copy deployment files
3. Run `./scripts/install-server.sh` (or manual Docker install)
4. Copy `credentials.json`, `config.yml`, `vaultwarden.env` to `/opt/vaultwarden/`
5. Run `./scripts/restore.sh /path/to/latest-backup.tar.gz`
6. Verify at https://vault.devilops.org

### Data Corruption

1. Stop containers: `docker compose down`
2. Restore from last known good backup
3. Start containers: `docker compose up -d`

### Cloudflare Tunnel Lost

1. Create new tunnel in Cloudflare Zero Trust
2. Download new credentials.json
3. Update config.yml with new tunnel ID
4. Update DNS CNAME to new tunnel
5. Replace credentials and restart cloudflared
