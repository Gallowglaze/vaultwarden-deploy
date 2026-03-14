# Security

## Architecture Security

- **No open ports**: Vaultwarden is not exposed to the internet
- **Cloudflare Tunnel**: All traffic enters via Cloudflare edge; no direct server access
- **Internal network**: Only cloudflared can reach Vaultwarden container
- **TLS**: End-to-end encryption via Cloudflare

## Master Password Policy

Recommendations for users:

- Minimum 12 characters (prefer 16+)
- Mix of uppercase, lowercase, numbers, symbols
- Avoid dictionary words and personal information
- Use a passphrase for memorability: `Correct-Horse-Battery-Staple-42!`

## Argon2 Settings

Vaultwarden uses Argon2 for password hashing. Default parameters are secure. To tune:

```bash
# In vaultwarden.env (optional)
PASSWORD_ITERATIONS=600000   # Higher = slower, more secure
```

- Higher iterations increase resistance to brute force
- Balance security vs. login performance
- Consider 600000–1000000 for high-security deployments

## Cloudflare Access Protections

Optional: Add Cloudflare Access in front of the tunnel:

1. Zero Trust → Access → Applications
2. Add application: `vault.devilops.org`
3. Add policy: Require email, OTP, or identity provider
4. Protects admin panel and web vault with an extra layer

## Secrets Management

- **Never commit** `vaultwarden.env`, `credentials.json`, or `config.yml` with secrets
- Use `vaultwarden.env.example` and `cloudflared-config.yml.example` as templates
- Store secrets in GitHub Secrets for CI/CD
- Rotate `ADMIN_TOKEN` periodically

## Container Hardening

The stack applies:

- `read_only: true` on Vaultwarden root filesystem
- `no-new-privileges: true`
- `cap_drop: ALL` with minimal `cap_add`
- No privileged mode

## Fail2ban (Optional)

If you later expose SSH or other services:

```bash
apt install fail2ban
# Configure for SSH, etc.
```

Vaultwarden behind Cloudflare Tunnel does not need fail2ban for HTTP—Cloudflare provides DDoS and WAF protection.

## Monitoring

- Check Cloudflare Analytics for traffic patterns
- Monitor Docker: `docker stats`
- Set up alerts for container restarts
- Review Vaultwarden logs: `docker logs vaultwarden`
