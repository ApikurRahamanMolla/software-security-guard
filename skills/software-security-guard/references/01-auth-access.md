# 01 Authentication, Authorization, Sessions

## Access control (OWASP A01, API1/API3/API5)
Check:
- Every server route, API handler, server action (Next.js `"use server"`), edge/serverless function, RPC, cron endpoint, and admin page checks identity AND permission on the server. Frontend route guards alone = finding.
- Deny by default: new routes are protected unless explicitly public. Look for middleware `matcher` gaps in Next.js `middleware.ts`.
- IDOR/BOLA: any handler that loads by `id`, `userId`, `orgId`, `orderId`, `fileKey`, slug must filter by the caller's ownership/tenant (`WHERE id = $1 AND owner_id = $session.user`). UUIDs are not authorization.
- Function-level: admin/manager actions (refunds, role change, export, delete) need role checks on server.
- Property-level (BOPLA): responses don't leak fields (password_hash, tokens, internal notes, other users' emails); updates can't set protected fields (role, is_admin, balance, verified, plan, owner_id, tenant_id).
- Multi-tenant: tenant ID comes from the session, never from the request body/query/header.
- Horizontal + vertical tests: user A vs user B; user vs admin; logged-out vs logged-in.
- Hidden/unlinked endpoints (`/api/admin/*`, `/debug`, `/internal`, GraphQL introspection) still protected.
- Static files and signed URLs: private files not guessable, signed URLs short-lived.
Fix: central authz helper/policy layer, ownership filters in queries, DTO/serializer allowlists, tests per role.

## Authentication
- Password storage: argon2id (preferred) or bcrypt cost ≥ 12 or scrypt. Never plain/MD5/SHA*/unsalted. Use pepper only via secret manager.
- Password policy: min 8 (12+ recommended), max ≥ 64, allow paste/managers, check against breached-password list (free k-anonymity HIBP API or local list), no forced periodic rotation.
- Brute force: per-account + per-IP limits on login, signup, OTP, reset, MFA; progressive delay or lockout with notification; CAPTCHA only after threshold.
- User enumeration: identical responses/timing for "wrong password" vs "no such user" on login, reset, signup.
- Reset flow: CSPRNG token ≥ 128 bits, stored hashed, single-use, expiry ≤ 30–60 min, invalidated on password change, reset link host not taken from `Host` header (host header poisoning), all sessions revoked after reset.
- Email verification required before sensitive actions; email change requires re-auth + confirm on old and new address.
- MFA/OTP: TOTP or passkeys preferred over SMS; OTP 6+ digits, ≤ 5–10 min expiry, single use, attempt cap (e.g. 5), bound to user + purpose, constant-time compare. Backup codes hashed. MFA can't be skipped by calling the post-MFA endpoint directly.
- Re-authentication for sensitive actions (change email/password, payout details, delete account, API key creation).
- Passkeys/WebAuthn: verify origin, RP ID, challenge single-use, signature counter.
- Default/test accounts removed; no hardcoded admin credentials; no "magic" bypass params.
- Account deletion and deactivation actually revoke sessions and tokens.

## Sessions & cookies
- Session ID: CSPRNG, ≥ 128 bits, rotated on login and privilege change (session fixation).
- Cookie flags: `Secure`, `HttpOnly`, `SameSite=Lax` (or `Strict`), `Path=/`, `__Host-` prefix where possible, no `Domain` unless needed.
- Idle timeout + absolute timeout; logout invalidates server-side; "log out all devices" exists for sensitive apps.
- Tokens not stored in `localStorage` when avoidable (XSS-stealable); never in URLs (leak via Referer/logs).

## JWT
- Verify signature with explicit algorithm allowlist; reject `alg: none`; no HS/RS confusion (don't verify RS tokens with public key as HMAC secret).
- Validate `exp`, `nbf`, `iss`, `aud`, and a `typ`/purpose claim (access vs refresh vs reset).
- `decode()` without verify used for auth = Critical.
- Secret length ≥ 256 bits random; rotate with `kid`; JWKS fetched only from trusted URL (no `jku`/`x5u` from token).
- Short access-token life (5–15 min); refresh tokens rotated, reuse detection, revocable, stored HttpOnly.
- No sensitive data in payload (it's only base64).
- Supabase: use `supabase.auth.getUser()` (server-verified) for auth decisions on the server, not `getSession()` data alone.

## OAuth 2.0 / OIDC / SAML / SSO
- Authorization code flow + PKCE (S256); no implicit flow.
- `state` random and verified (CSRF); `nonce` for OIDC verified.
- Redirect URIs exact-match registered list; no open redirect in post-login `next=` param.
- Verify ID token signature, `iss`, `aud`, `exp`, `azp`.
- Account linking only on `email_verified=true` from a trusted provider; never auto-link by email from providers that allow unverified emails.
- SAML: signature validated on assertion, XML signature wrapping protections, audience/recipient/NotOnOrAfter checks, library up to date.
- Client secrets server-side only; scopes minimal.

## Privilege escalation tests
- Sign up with `role=admin` / `is_admin=true` in body → must be ignored.
- PATCH profile with `role`, `org_id`, `plan` → ignored/403.
- Call admin endpoint with normal user token → 403.
- Change another user's ID in path/body → 403/404.
