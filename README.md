# Software Security Guard: Free Pre-Launch Security Audit Checklist & AI Skill for Web Apps

**Software Security Guard is a free, open-source security audit checklist and AI agent skill that checks a web app, API, SaaS or mobile app for vulnerabilities before you publish it.** It works with Claude Code, Claude.ai, Cursor, OpenAI Codex, GitHub Copilot, Windsurf, Lovable, Bolt, Replit, Google Antigravity and ChatGPT, and it is built for vibe-coded and AI-generated apps as much as hand-written ones.

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)
![OWASP aligned](https://img.shields.io/badge/OWASP-Top%2010%20%7C%20ASVS%205.0%20%7C%20API%20%7C%20LLM-blue)
![Free tools only](https://img.shields.io/badge/tools-100%25%20free-orange)

> Public service project. Free for everyone, personal and commercial use, forever. Improve it and send a pull request.

---

## Table of contents
- [What it checks](#what-it-checks)
- [Why vibe-coded apps need a security audit](#why-vibe-coded-apps-need-a-security-audit)
- [Quick start](#quick-start)
- [How the audit works](#how-the-audit-works)
- [Pre-launch security checklist](#pre-launch-security-checklist)
- [Free quick-scan script](#free-quick-scan-script)
- [Repository structure](#repository-structure)
- [FAQ](#faq)
- [Contributing](#contributing)
- [License](#license)

## What it checks

Over 300 concrete checks across 13 security domains, mapped to **OWASP Top 10, OWASP ASVS 5.0, OWASP API Security Top 10, OWASP Top 10 for LLM Applications and CWE Top 25**.

| Domain | Examples of what gets checked |
|---|---|
| Authentication & access control | Broken access control, IDOR/BOLA, privilege escalation, sessions, JWT, OAuth/OIDC/SAML, MFA/OTP bypass, password reset |
| Secrets & service-role keys | Exposed API keys, Supabase `service_role` misuse, Firebase Admin SDK, `NEXT_PUBLIC_`/`VITE_` leaks, git history, cloud IAM, key rotation |
| Cryptography & encryption | TLS/HSTS, encryption at rest, password hashing (argon2id/bcrypt), insecure randomness, weak algorithms, key management |
| Injection & input | SQL/NoSQL injection, XSS, SSTI, SSRF, command injection, path traversal, XXE, prototype pollution, ReDoS, file upload |
| Web & API security | CORS, CSRF, security headers, CSP, cookies, rate limiting, GraphQL, WebSocket hijacking, caching, error handling |
| Business logic & payments | Price manipulation, negative quantity, fake payment, webhook signature verification, coupon abuse, race conditions |
| Database & BaaS | Supabase Row Level Security (RLS) with ready SQL checks, Firebase security rules, Postgres/MongoDB hardening, storage buckets |
| AI / LLM security | Prompt injection, excessive agency, RAG data leaks, insecure output handling, denial-of-wallet |
| Supply chain & CI/CD | Dependency vulnerabilities, typosquatting, lockfiles, GitHub Actions hardening, Docker and IaC |
| Infrastructure & operations | Vercel/Netlify/VPS/cloud config, DNS takeover, SPF/DKIM/DMARC, logging, backups, incident response |
| Privacy & compliance | India DPDP Act 2023, GDPR, PCI DSS scope, cookie consent, privacy policy and terms |
| Mobile & desktop | React Native/Expo/Flutter (OWASP MASVS), Electron, browser extensions |
| Tooling | Free scanners: gitleaks, semgrep, osv-scanner, trivy, pip-audit, ZAP, testssl.sh and more |

## Why vibe-coded apps need a security audit

AI coding tools make it fast to ship an app that looks finished. They do not guarantee that the app is safe. Common issues in AI-generated code include admin checks that run only in the browser, secret keys bundled into frontend code, Supabase tables without Row Level Security, prices taken from the client, and payments marked "paid" from a redirect instead of a verified webhook. Software Security Guard turns these known failure patterns into a repeatable audit with evidence, fixes and regression tests.

## Quick start

### Claude Code
```bash
git clone https://github.com/ApikurRahamanMolla/software-security-guard.git
mkdir -p ~/.claude/skills
cp -r software-security-guard/skills/software-security-guard ~/.claude/skills/
```
Then, in your project: `run software security guard on this project`.

### Claude.ai (web, desktop, mobile)
Download `software-security-guard.skill` from the [latest release](https://github.com/ApikurRahamanMolla/software-security-guard/releases), or zip the `skills/software-security-guard` folder, and upload it under Settings > Capabilities > Skills (where your plan allows custom skills).

### Cursor, Codex, Copilot, Windsurf, Antigravity, Lovable, Bolt, Replit, ChatGPT
Copy [`prompts/master-audit-prompt.md`](prompts/master-audit-prompt.md) into your AI assistant. For agents that read `AGENTS.md`, copy [`AGENTS.md`](AGENTS.md) and the `skills/` folder into your repo.

## How the audit works

1. **Scope** – confirm the target and environment (local or staging, never someone else's production).
2. **Architecture map** – stack, routes, auth, data stores, trust boundaries, secret names.
3. **Automated scan** – the free quick-scan script plus any installed scanners.
4. **Manual review** – walk the domain references that apply to your stack.
5. **Remediation plan** – findings ranked Critical / High / Medium / Low, approved before code changes.
6. **Fix & verify** – minimal fixes plus a regression test for each.
7. **Report & release gate** – GO / NO-GO. Any open Critical or High finding means NO-GO.

Every finding must include a file and line, evidence, impact, fix, test result and status. The skill is told never to invent vulnerabilities and never to print secret values.

## Pre-launch security checklist

The full release gate lives in [`SKILL.md`](skills/software-security-guard/SKILL.md#release-gate-must-all-be--or-justified-na-before-publishing). Short version:

- [ ] Server-side authorization on every route, with ownership checks on every ID
- [ ] No secret or service-role key in frontend code, public env vars, git history or logs
- [ ] Passwords hashed with argon2id or bcrypt; login, OTP and reset rate-limited
- [ ] HTTPS + HSTS everywhere; sensitive data encrypted at rest
- [ ] All input validated on the server; parameterized queries only
- [ ] CORS allowlist, CSRF protection, security headers and CSP
- [ ] Prices computed and payments verified on the server
- [ ] Supabase RLS / Firebase rules verified; storage private by default
- [ ] AI tools least-privilege, with confirmation for sensitive actions
- [ ] Dependencies scanned; CI hardened
- [ ] Debug off, source maps private, admin panels protected
- [ ] Privacy policy, terms, consent and deletion path in place
- [ ] Security regression tests passing

## Free quick-scan script

```bash
bash skills/software-security-guard/scripts/quick_scan.sh /path/to/your/app ./ssg-report
```
Pattern-based first pass for hardcoded secrets, client-exposed env vars, dangerous sinks, raw SQL, weak crypto, permissive CORS, insecure cookies, debug flags, open Firebase rules and RLS red flags. It automatically runs gitleaks, semgrep, osv-scanner, npm audit, pip-audit and trivy if installed. Secret values are redacted in the output. Results are leads to confirm, not final findings.

## Repository structure

```
skills/software-security-guard/
  SKILL.md                      workflow, severity rubric, report format, release gate
  references/01-auth-access.md  … 13-tooling.md   deep checklists per domain
  scripts/quick_scan.sh         free first-pass scanner
prompts/master-audit-prompt.md  copy-paste prompt for any AI coding tool
AGENTS.md                       instructions for agent tools that read AGENTS.md
llms.txt                        summary for AI search engines
```

## FAQ

**What is Software Security Guard?**
A free, MIT-licensed security audit skill and checklist that guides an AI coding assistant (or a human) through a full pre-launch security review of an app, from access control and secrets to encryption, payments, database rules, AI features, CI/CD and privacy law.

**Is it free for commercial use?**
Yes. The MIT license allows personal and commercial use, modification and redistribution.

**Does it replace a professional penetration test?**
No. It catches the most common and most damaging mistakes before launch. Apps handling payments, health or financial data at scale should also get an independent professional review.

**Which stacks does it support?**
Next.js, React, Vite, Node.js/Express, Python (Django, Flask, FastAPI), Supabase, Firebase, PostgreSQL, MongoDB, Vercel, Netlify, Docker, React Native, Expo, Flutter and Electron. The checks are general enough for most web stacks.

**How do I check Supabase Row Level Security?**
See [`07-database-baas.md`](skills/software-security-guard/references/07-database-baas.md). It includes SQL to list tables without RLS, review policies, and catch `using (true)`, `user_metadata` authorization, `SECURITY DEFINER` functions and views that bypass RLS.

**How do I know if my API keys are exposed?**
Run the quick-scan script and see [`02-secrets-service-roles.md`](skills/software-security-guard/references/02-secrets-service-roles.md) for which keys are public by design (Supabase anon, Firebase web config, Stripe publishable) and which must never reach the browser (Supabase `service_role`, Stripe secret, AI provider keys, database URLs).

**Is it safe to run?**
The skill only audits code you own or are authorized to test. Dynamic tests run on local or staging only. It does not exploit third-party systems.

## Contributing

Anyone can improve this project. Fix a check, add a framework, add a test case or translate it. See [CONTRIBUTING.md](CONTRIBUTING.md). Found a mistake in a check? [Open an issue](https://github.com/ApikurRahamanMolla/software-security-guard/issues).

## License

[MIT](LICENSE). Free to use, copy, modify and share. Passing this checklist lowers risk; it does not guarantee that software is secure. Always review AI-generated fixes and test them independently.

**Keywords:** security audit checklist, pre-launch security checklist, vibe coding security, AI-generated code security, Claude skill, Claude Code security, Cursor security prompt, OWASP checklist, web app security checklist, Supabase RLS audit, Firebase rules audit, API security checklist, secret scanning, DevSecOps, application security, appsec for startups.
