# 10 Infrastructure, Deployment, Operations

## Hosting (Vercel, Netlify, Cloudflare, Render, Railway, Fly, VPS)
- Environment variables scoped per environment; prod secrets not in Preview unless needed.
- Preview deployments: protected (Vercel Deployment Protection / password) if they hit real data or expose unfinished admin features.
- Custom domain + HTTPS enforced; old `*.vercel.app` / `*.netlify.app` URLs either redirect or are acceptable to be public.
- Build logs don't print secrets. Production source maps not public.
- Edge/middleware auth not the only control (also check in handlers).
- Remove "made with" badges/tags only if user wants; disable directory listing; custom 404/500 without stack traces.
- Cron/scheduled endpoints protected by secret header (`CRON_SECRET`) and verified.

## VPS / servers
- SSH key-only, root login disabled, non-default user, fail2ban, unattended security updates, firewall (ufw) allowing only 80/443/SSH (SSH from limited IPs if possible).
- Reverse proxy (nginx/Caddy) with TLS, headers, body limits, timeouts.
- Services (DB, Redis, admin dashboards like pgAdmin, Grafana, Portainer) not exposed publicly.
- App runs as non-root; least file permissions; separate user per service.

## Cloud
- No public S3/GCS/Azure blobs unless intended (and then only those objects); Block Public Access on by default.
- Security groups: no 0.0.0.0/0 on 22, 3306, 5432, 6379, 27017, 9200, admin ports.
- IMDSv2 required (AWS). CloudTrail/audit logs on. Billing alerts on (abuse detection).
- MFA on all console users; root account locked away.

## DNS & email
- No dangling DNS records pointing to deleted services (subdomain takeover: CNAMEs to Heroku, GitHub Pages, S3, Vercel, Netlify, Azure that no longer exist).
- Domain registrar: 2FA, registrar lock, auto-renew on.
- Email sending domain: SPF (`-all` or `~all`), DKIM signed, DMARC at least `p=quarantine` once aligned, with reporting. BIMI optional.
- MX and transactional email provider verified; no open SMTP relay.
- DNSSEC optional; CAA record optional.

## Admin & internal tools
- Admin panels behind auth + MFA + role checks (and IP allowlist/VPN/Cloudflare Access free tier where possible); not linked publicly; `noindex`.
- No default creds; audit log of admin actions.

## Logging & monitoring
- Log: auth success/failure, password/MFA changes, role changes, admin actions, payment events, access denied, rate-limit hits, input validation failures at scale.
- Never log: passwords, tokens, full card numbers, OTPs, secrets, full government IDs; mask PII.
- Logs tamper-resistant and retained per policy; time-synced (UTC).
- Alerts on spikes (failed logins, 5xx, 403s, spend), new admin, webhook signature failures.
- Free options: host logs, Sentry free tier (scrub PII), Grafana Cloud free, UptimeRobot free.

## Availability & resilience
- Backups automated + restore tested; RPO/RTO written for paying clients.
- DDoS basics: CDN/WAF in front (Cloudflare free), rate limits, caching static content.
- Dependency outages handled (timeouts, retries with backoff, circuit breakers).

## Incident response (have before launch)
- Contacts: who decides, who fixes, client contact, host/provider support.
- Runbook: rotate each secret, revoke sessions, disable compromised accounts, restore from backup, take site to maintenance mode.
- Breach notification duties (DPDP: notify Data Protection Board and affected users; GDPR: 72h to authority) – see 11.
- `/.well-known/security.txt` with contact email (RFC 9116) for public apps.

## Pre-launch production config
- `NODE_ENV=production`, debug off, test routes removed, seed/demo accounts removed, feature flags reviewed, maintenance/admin backdoors removed, CORS/CSP set for prod domain, analytics consent correct, favicon/domain/legal pages done.
