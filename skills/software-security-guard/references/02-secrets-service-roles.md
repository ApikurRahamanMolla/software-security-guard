# 02 Secrets, Service Roles, Admin Keys, IAM

## Secret inventory (Phase 1)
List every credential by NAME only: DB URLs, API keys, webhook secrets, JWT secrets, OAuth client secrets, SMTP creds, cloud keys, service accounts, encryption keys, signing keys. For each: where stored, who/what reads it, environment, scope, last rotation.

## Public vs secret (know the difference)
Public by design (OK in browser if protected by rules): Supabase `anon`/publishable key, Firebase web config `apiKey`, Stripe publishable `pk_`, Razorpay key_id, Google Maps browser key (must be HTTP-referrer + API restricted), Sentry DSN, analytics IDs.
Secret (NEVER client-side): Supabase `service_role`/secret key, Firebase Admin SDK JSON, Stripe `sk_`/`rk_`, Razorpay key_secret, webhook signing secrets, OpenAI/Anthropic/Gemini keys, DB connection strings with password, AWS access keys, GCP service account JSON, SMTP passwords, JWT secrets, Resend/SendGrid/Twilio auth tokens, GitHub tokens.

## Where secrets leak (check all)
- Client env prefixes: `NEXT_PUBLIC_*`, `VITE_*`, `REACT_APP_*`, `EXPO_PUBLIC_*`, `PUBLIC_*` (SvelteKit/Astro), `NUXT_PUBLIC_*`. Any secret with these prefixes = Critical.
- Built bundles: grep `.next/static`, `dist/`, `build/` for key patterns. Public source maps (`*.map`) exposing server code.
- Git history (deleted ≠ gone): run gitleaks/trufflehog over full history.
- `.env`, `.env.local`, `.env.production` committed; `.env.example` with real values.
- Logs, error trackers, analytics events, console.log of request headers/bodies.
- Docker images/layers, `docker-compose.yml`, CI logs, Terraform state files, notebooks, screenshots/README.
- Mobile/desktop binaries (APK/IPA/Electron asar) – keys can be extracted.
- Frontend calling third-party APIs directly with secret keys (e.g. OpenAI from browser) → must proxy through backend.

## Service-role / admin key rules
- Supabase `service_role` bypasses RLS: use only in server code (route handlers, server actions, edge functions, cron), never in components marked `"use client"`, never in mobile apps. Create the admin client in one module (e.g. `lib/supabase/admin.ts` with `import 'server-only'`).
- Every service-role query must apply its own authorization (it ignores RLS). Prefer a user-scoped client (anon key + user JWT) so RLS applies; use service role only where truly needed (webhooks, admin jobs).
- Firebase Admin SDK bypasses Security Rules: server-only, same rule.
- Cloud IAM (AWS/GCP/Azure): least-privilege roles, no `*:*`/Owner/Editor for apps, one service account per service, no long-lived user access keys in apps (use workload identity/OIDC from CI), MFA on root/owner accounts, root keys deleted.
- Stripe: use restricted keys (`rk_`) with only needed permissions where possible.
- DB users: app user has only needed privileges (no superuser, no DDL at runtime); separate migration user.
- Third-party API keys: restrict by IP/referrer/API, set spend limits/quotas (OpenAI/Anthropic/Google usage caps).
- GitHub/Vercel/Netlify tokens: fine-grained, minimal scope, expiry set.

## Storage & handling
- Server env vars or a secret manager (free tiers: Doppler free, Infisical OSS, Vercel/Netlify encrypted env, GitHub Actions secrets, cloud secret managers' free tiers). Encrypted at rest, access logged.
- Separate secrets per environment (dev/preview/prod); preview deployments must not receive prod secrets unless required.
- `import 'server-only'` (Next.js) on modules touching secrets.
- Never echo secrets in API responses, HTML, error pages, or AI prompts sent to logs.

## Rotation & incident
- Any exposed secret: rotate at the provider FIRST, then remove from code/history (git filter-repo / BFG), then force-push and invalidate caches/forks where possible. Deleting the commit alone is not a fix.
- Document rotation steps per secret. Rotate on staff/contractor exit.
- Enable provider leak alerts (GitHub push protection + secret scanning, free for public repos; on private repos depending on plan).

## Quick grep patterns
```
sk_live_|sk_test_|rk_live_|whsec_|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35}|ghp_[0-9A-Za-z]{36}|github_pat_|xox[baprs]-|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|service_role|SUPABASE_SERVICE|sk-[A-Za-z0-9_-]{20,}|sk-ant-|postgres(ql)?://[^ ]*:[^ ]*@|mongodb(\+srv)?://[^ ]*:[^ ]*@|rzp_live_|"private_key":
```
