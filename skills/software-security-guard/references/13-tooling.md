# 13 Free Tools & Commands

All free / open source with licenses that allow commercial use. Install in the workspace, not the user's machine, unless asked. Scanner output = leads; confirm in code before reporting.

| Purpose | Tool | Command |
|---|---|---|
| Secrets (current + history) | gitleaks (MIT) | `gitleaks detect --source . -v --redact` ; working tree only: `gitleaks dir . --redact` |
| Secrets (verified) | trufflehog (AGPL; run as CLI only) | `trufflehog git file://. --only-verified` |
| SAST multi-language | semgrep CE (LGPL engine, community rules) | `semgrep scan --config p/default --config p/owasp-top-ten --config p/secrets --error` (add `p/nextjs`, `p/react`, `p/python`, `p/django`, `p/flask`, `p/nodejs`) |
| JS/TS lint security | eslint-plugin-security, eslint-plugin-no-unsanitized | add to eslint config |
| Python SAST | bandit | `bandit -r . -ll` |
| Deps (multi) | osv-scanner (Apache-2.0) | `osv-scanner scan source -r .` |
| Deps Node | npm/pnpm/yarn audit | `npm audit --omit=dev` |
| Deps Python | pip-audit | `pip-audit -r requirements.txt` |
| Unused deps | knip / depcheck | `npx knip` |
| Containers & IaC & fs | trivy (Apache-2.0) | `trivy fs --scanners vuln,secret,misconfig .` ; `trivy image <img>` ; `trivy config .` |
| Dockerfile lint | hadolint | `hadolint Dockerfile` |
| IaC | checkov (Apache-2.0) | `checkov -d .` |
| GitHub Actions | zizmor, actionlint | `zizmor .github/workflows` ; `actionlint` |
| Supabase | Security Advisor / splinter | `supabase db lint` or dashboard Advisors; SQL queries in 07 |
| Firebase rules tests | rules-unit-testing + emulator | `firebase emulators:exec "npm test"` |
| DAST (staging/local only) | OWASP ZAP baseline | `docker run -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py -t https://staging.example` |
| TLS | testssl.sh | `testssl.sh https://example.com` |
| Headers | curl | `curl -sI https://example.com` and compare with 05 |
| Exposed files | curl | check `/.git/HEAD`, `/.env`, `/*.map`, `/backup.zip`, `/api/health` verbose |
| Mobile static | MobSF | docker image, upload APK/IPA |
| Email auth | dig | `dig TXT example.com`, `dig TXT _dmarc.example.com`, `dig TXT <selector>._domainkey.example.com` |
| Dangling DNS | dig | list CNAMEs and check targets still exist |
| Regex safety | recheck / safe-regex | `npx safe-regex '<pattern>'` |
| Load (staging only, with permission) | k6 (AGPL CLI) | small rate-limit tests only |

## Bundled script
`scripts/quick_scan.sh <repo_dir> [report_dir]` – grep-based first pass (secrets patterns, client-exposed env vars, dangerous functions, weak crypto, CORS/cookie flags, RLS hints, debug flags) plus any of gitleaks / semgrep / osv-scanner / npm audit / pip-audit / trivy that are installed. Writes a text report. Use it in Phase 2, then confirm leads by reading code.

## Install hints (workspace)
- `pip install --break-system-packages semgrep pip-audit bandit checkov`
- gitleaks / osv-scanner / trivy / zizmor: download release binaries from GitHub releases (allowed host) or `go install`.
- Don't run DAST, fuzzing or load tests against production or any host the user isn't authorized for.
