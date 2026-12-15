# 05 Web, HTTP, API, Realtime

## Security headers (production)
| Header | Recommended |
|---|---|
| Content-Security-Policy | `default-src 'self'; script-src 'self' 'nonce-…' 'strict-dynamic'; object-src 'none'; base-uri 'self'; frame-ancestors 'none'; form-action 'self'; upgrade-insecure-requests` (adjust for real needs; avoid `unsafe-inline`/`unsafe-eval` for scripts) |
| Strict-Transport-Security | `max-age=31536000; includeSubDomains` |
| X-Content-Type-Options | `nosniff` |
| Referrer-Policy | `strict-origin-when-cross-origin` |
| Permissions-Policy | disable unused: `camera=(), microphone=(), geolocation=()` |
| X-Frame-Options | `DENY` (legacy; CSP frame-ancestors is primary) |
| Cross-Origin-Opener-Policy | `same-origin` where compatible |
Remove `X-Powered-By`, detailed `Server` versions. Set in `next.config.js` `headers()`, `vercel.json`, `netlify.toml`/`_headers`, helmet (Express), or reverse proxy.

## CORS
- No `Access-Control-Allow-Origin: *` on authenticated APIs; never reflect `Origin` blindly; never `*` with `Allow-Credentials: true`; avoid `null` origin; regex allowlists anchored (`^https://app\.example\.com$`).
- Restrict methods/headers; short `Max-Age`.
- CORS is not authorization; server still checks auth.

## CSRF
- Cookie-authenticated state-changing requests need: SameSite=Lax/Strict cookies + CSRF token (double-submit or synchronizer) or strict Origin/Referer check. Next.js server actions check Origin by default; custom route handlers do not.
- No state changes on GET. Check JSON endpoints accepting `text/plain` / form content types.
- Login CSRF and logout CSRF considered.

## Clickjacking
- `frame-ancestors 'none'` (or allowlist) on all pages, especially auth/payment/settings.

## Rate limiting & resource limits (OWASP API4)
- Per-IP + per-user + per-key limits on: login, signup, OTP, reset, contact forms, search, AI endpoints, exports, file upload, any paid third-party call.
- Serverless: in-memory limiters don't work across instances → use shared store (Upstash Redis free tier, DB-backed, or host/WAF rate limiting like Cloudflare free rules).
- Trust `X-Forwarded-For` only from known proxy; take the right hop.
- Body size limits, JSON depth limits, upload limits, request timeouts, pagination max page size (e.g. 100), query complexity limits, slowloris-safe server/proxy.
- Cost abuse: cap spend on SMS/email/AI per user and globally (SMS pumping fraud).

## API specifics (OWASP API Top 10)
- Inventory: list all endpoints incl. old versions `/v1`, preview/test endpoints; retire unused (API9).
- Excessive data exposure: return only needed fields (API3).
- Unsafe consumption of third-party APIs: validate their responses, timeouts, TLS (API10).
- Sensitive business flows (bulk buying, referral farming, ticket scalping) protected with limits/bot defense (API6).
- API keys for customers: hashed in DB, scoped, revocable, shown once.

## GraphQL
- Disable introspection and playground in production (or protect), depth/complexity limits, query cost limits, batching/alias abuse limits, field-level authorization in resolvers, persisted queries for public clients, no verbose errors.

## WebSockets / realtime (Socket.io, Supabase Realtime, Pusher, Ably)
- Check `Origin` on handshake; authenticate on connect (token, not just cookie when cross-site); authorize every channel subscribe and every message type; re-check auth on long-lived connections (token expiry); message size and rate limits; validate message schemas; Supabase Realtime: RLS/authorization on channels (private channels).

## Caching
- No caching of authenticated/private responses at CDN: `Cache-Control: private, no-store` on user data; watch Next.js static rendering of user-specific pages, ISR caching auth data, and web cache deception (`/account/profile.css`).
- Vary on Authorization/Cookie when needed.

## Error handling
- Production: generic messages, no stack traces, SQL errors, file paths, framework versions; correlation ID for support. Debug flags off (`DEBUG=False`, `NODE_ENV=production`, `app.debug=False`, Laravel `APP_DEBUG=false`).
- 404 vs 403 used to avoid revealing existence of private resources.

## Host header & redirects
- Don't build absolute URLs (reset links, OAuth redirects) from `Host`/`X-Forwarded-Host`; use configured base URL.

## HTTP request smuggling / desync
- Keep proxies and servers updated; consistent handling of `Content-Length` vs `Transfer-Encoding`; HTTP/2 rapid reset (CVE-2023-44487) patched.

## Robots & exposure
- `robots.txt` is not security; don't list secret paths there. Admin/staging have `noindex` AND auth.
- No exposed `/.git/`, `/.env`, `/backup.zip`, `/phpinfo`, `/server-status`, `/actuator`, `/_next/` source maps, directory listing.
