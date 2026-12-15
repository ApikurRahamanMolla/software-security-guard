---
name: software-security-guard
description: Use when auditing, hardening or reviewing the security of any app, site, API or codebase before launch (vibe-coded or not), or when the user says security audit, security check, pre-launch check or software security guard.
---

# Software Security Guard

Full pre-release security gate for software the user owns or is authorized to work on: websites, web apps, APIs, SaaS, Supabase/Firebase apps, AI apps, mobile/desktop apps, automations. Covers access control, service-role and secret handling, encryption, injection, business logic, payments, database rules, AI, supply chain, CI/CD, infrastructure, privacy/compliance, monitoring and incident readiness.

Baseline standards: OWASP Top 10 (latest), OWASP ASVS 5.0 (Level 1 minimum, Level 2 for apps handling payments, health, finance or many users' personal data), OWASP API Top 10, OWASP LLM Top 10, CWE Top 25.

## Ground rules (never break)
1. Authorized targets only. No attacks on third-party, client-not-approved or production systems. Dynamic tests run on local or staging.
2. Never fabricate findings. Every finding has file:line (or config location) plus evidence. Not checked = **Unverified**. Not present in app = **N/A**. Never say "secure" for something not tested.
3. Never print secret values. Show only location, type and first 4 chars max, then require rotation.
4. Plan first, change code only after approval. Never deploy without approval.
5. Never weaken auth, disable checks to make tests pass, or hardcode secrets.
6. Free, legally free tools only (see `references/13-tooling.md`).
7. Keep chat replies short. Batch all fixes into one round. Run tools yourself; don't ask the user to run commands.

## Workflow
**Phase 0 – Scope.** Confirm the target repo/folder and environment. Note app type, users (public, B2B, internal), data sensitivity, payment use, deploy host.

**Phase 1 – Recon & architecture map.** Read manifests, env examples, config, routes, middleware, DB schema/migrations, rules files, CI files, Dockerfiles. Produce a short map: stack, entry points, auth method, roles, data stores, buckets, third-party APIs, webhooks, AI tools, background jobs, deploy target, secrets inventory (names only). Mark trust boundaries: browser | server | DB | third party | AI model.

**Phase 2 – Automated scan.** Run `scripts/quick_scan.sh <repo>` and any free scanners that apply (secrets, deps, SAST, IaC, containers). Treat scanner output as leads, not findings, until confirmed in code.

**Phase 3 – Manual review.** Walk the domain references that apply. Load only what the app uses:

| Area | Reference |
|---|---|
| Login, roles, sessions, JWT, OAuth, MFA, recovery | `references/01-auth-access.md` |
| Secrets, service-role / admin keys, IAM, rotation | `references/02-secrets-service-roles.md` |
| Encryption in transit/at rest, hashing, randomness, keys | `references/03-cryptography.md` |
| Injection, XSS, uploads, SSRF, deserialization, input | `references/04-injection-input.md` |
| HTTP, CORS, CSRF, headers, cookies, API, GraphQL, WebSocket, rate limits | `references/05-web-api.md` |
| Pricing, payments, webhooks, coupons, race conditions | `references/06-business-logic-payments.md` |
| Supabase RLS, Firebase rules, Postgres/Mongo, storage | `references/07-database-baas.md` |
| LLM / AI agents / RAG | `references/08-ai-llm.md` |
| Dependencies, lockfiles, CI/CD, GitHub Actions, containers | `references/09-supply-chain-cicd.md` |
| Hosting, cloud, DNS, email auth, logging, backups, IR | `references/10-infra-deploy-ops.md` |
| Personal data, DPDP/GDPR, PCI, cookies, legal pages | `references/11-privacy-compliance.md` |
| Mobile apps, Electron/desktop, browser extensions | `references/12-mobile-desktop.md` |
| Free tools and commands | `references/13-tooling.md` |

**Phase 4 – Severity & plan.** Rate each confirmed issue with the rubric below. Present a remediation plan ordered Critical > High > Medium > Low, with effort (S/M/L) and whether it changes UX. Ask for approval.

**Phase 5 – Fix.** Minimal, maintainable changes that keep UI/UX and business logic. Prefer framework-native controls (middleware, ORM, schema validators like zod/pydantic, provider SDK verification). Rotate exposed secrets (tell the user exactly which, where).

**Phase 6 – Verify.** Add a regression test per fix (unauthorized request returns 401/403, cross-account read fails, tampered price rejected, bad webhook signature rejected, etc.). Run the full existing test suite and the scanners again. Dynamic scans (e.g. ZAP baseline) only against local/staging.

**Phase 7 – Report & release gate.** Use the report format, fill the release gate, give a GO / NO-GO verdict. Any open Critical or High = NO-GO.

## Severity rubric
- **Critical**: unauthenticated takeover, data of all users exposed, service-role/admin secret exposed, payment bypass, RCE, SQLi with data access, RLS disabled on user data.
- **High**: authenticated user can reach other users' data or admin functions, stored XSS, SSRF to internal network, auth bypass with conditions, missing webhook verification, weak password storage.
- **Medium**: CSRF on non-critical actions, missing rate limits on login/OTP, verbose errors, missing security headers with some impact, outdated deps with reachable but limited CVEs.
- **Low**: hardening gaps, best-practice deviations, informational leaks with little impact.
Raise one level if the app holds payments, health, financial, children's or government ID data.

## Report format (one block per finding)
| Field | Content |
|---|---|
| ID | SSG-001 … |
| Vulnerability | Name + CWE / OWASP ref |
| Severity | Critical / High / Medium / Low |
| Location | path:line or config/console location |
| Description | What's wrong, in plain words |
| Evidence | Snippet or config (secrets masked) |
| Impact | What an attacker could do |
| Fix | Proposed or applied change |
| Test | Regression test name + result |
| Status | Fixed / Pending / Accepted risk / N/A / Unverified |

Report header: app, commit/branch, date, scope, standards used, tools run (with versions), what was NOT tested. Footer: counts by severity, files changed, secrets to rotate, remaining risks, verdict.

## Release gate (must all be ✅ or justified N/A before publishing)
**Access & identity**
- [ ] Every API route/server action/function enforces authn + authz server-side, deny by default
- [ ] Object ownership checked on every ID-based access (no IDOR)
- [ ] Roles/flags can't be set by clients (no mass assignment / privilege escalation)
- [ ] Passwords hashed with argon2id/bcrypt/scrypt; login, OTP, reset rate-limited; reset tokens single-use + expiring
- [ ] Sessions: Secure, HttpOnly, SameSite cookies; rotated on login; real logout; JWT alg/iss/aud/exp verified
- [ ] OAuth: state, PKCE, exact redirect URIs, verified email before account linking
- [ ] Admin panel protected (MFA, not guessable-only, not indexed)

**Secrets & service roles**
- [ ] No secrets in frontend bundle, `NEXT_PUBLIC_`/`VITE_`/`EXPO_PUBLIC_` vars, repo, git history, logs, source maps, images
- [ ] Service-role / admin SDK keys used only server-side, in the fewest places, with least privilege
- [ ] Separate keys per environment; any exposed key rotated (not just deleted)
- [ ] `.env*` git-ignored; secret scanning on in repo and CI

**Encryption**
- [ ] HTTPS everywhere, HSTS, TLS 1.2+ only, no mixed content
- [ ] Sensitive data at rest encrypted (DB/disk/backups); field-level encryption for high-risk fields
- [ ] No homemade crypto, no MD5/SHA1 for security, no ECB, no static IVs; CSPRNG for all tokens
- [ ] Keys in a secret manager/KMS, not next to the data

**Input, output, injection**
- [ ] All input schema-validated server-side (type, length, range, format)
- [ ] Parameterized queries only; no raw string queries with user data
- [ ] Output encoded / HTML sanitized; strict CSP
- [ ] File uploads validated (magic bytes, size, type), stored outside web root, served with safe headers
- [ ] Server-side URL fetches restricted (SSRF), redirects allowlisted

**Web & API**
- [ ] CORS allowlist (no `*` with credentials, no reflected origin)
- [ ] CSRF protection for cookie-auth state changes
- [ ] Security headers set (CSP, HSTS, X-Content-Type-Options, Referrer-Policy, Permissions-Policy, frame-ancestors)
- [ ] Rate limits + body size limits + timeouts + pagination caps
- [ ] Errors generic in prod; no stack traces, debug mode or source maps public

**Business logic & payments**
- [ ] Prices/totals/discounts computed server-side
- [ ] Payment confirmed via provider API/verified webhook (signature, amount, currency, order), idempotent
- [ ] Coupons/credits/limits atomic and race-safe

**Data layer**
- [ ] RLS on for every exposed table with correct policies (Supabase); Firebase rules not open; buckets private by default
- [ ] DB user least-privilege; DB not publicly reachable unless required; backups encrypted + restore tested

**AI**
- [ ] LLM tools least-privilege, actions authorized independently of model output, sensitive actions confirmed, outputs validated, spend capped

**Supply chain & pipeline**
- [ ] Deps scanned, no known Critical/High reachable vulns; lockfile committed; no abandoned/typosquat packages
- [ ] CI: minimal token permissions, actions pinned, no secrets to fork PRs, branch protection on main

**Infra & ops**
- [ ] Preview/staging deployments not public with prod data; unused services off
- [ ] DNS: no dangling records; SPF, DKIM, DMARC set for sending domains
- [ ] Security logging (auth events, admin actions) without secrets/PII; alerts on anomalies
- [ ] Incident plan: who to contact, how to rotate keys, how to restore backups

**Privacy & legal**
- [ ] Personal data inventory, minimization, retention + deletion path
- [ ] Privacy policy + terms live; cookie consent where required; DPDP (India) / GDPR (EU users) duties covered
- [ ] Card data never touches our servers (use hosted checkout) to stay out of heavy PCI scope

**Tests**
- [ ] Security regression tests pass; scanners re-run clean or findings accepted in writing

## Closing note (always include)
AI-made fixes still need human review and independent testing. Passing this gate lowers risk; it does not prove the software is secure. Re-run after major changes, and at least every release.
