#!/usr/bin/env bash
# Software Security Guard - quick first-pass scan (free tools only).
# Usage: quick_scan.sh <repo_dir> [report_dir]
# Findings are LEADS. Confirm each one in code before reporting.
# Secret values are redacted in output.

set -u
REPO="${1:?usage: quick_scan.sh <repo_dir> [report_dir]}"
OUT="${2:-./ssg-report}"
mkdir -p "$OUT"
REPORT="$OUT/quick_scan.txt"
: > "$REPORT"

EXCL=(--exclude-dir=node_modules --exclude-dir=.git --exclude-dir=.next --exclude-dir=dist
      --exclude-dir=build --exclude-dir=.venv --exclude-dir=venv --exclude-dir=__pycache__
      --exclude-dir=coverage --exclude-dir=.turbo --exclude-dir=vendor --exclude=*.lock
      --exclude=package-lock.json --exclude=*.min.js --exclude=*.map)

log() { printf '%s\n' "$*" | tee -a "$REPORT" >/dev/null; }

redact() { sed -E 's/((sk|rk|pk)_(live|test)_|whsec_|AKIA|AIza|ghp_|github_pat_|xox[baprs]-|sk-ant-|sk-|rzp_live_)[A-Za-z0-9_-]{4,}/\1****REDACTED/g; s#(://[^:/ ]+:)[^@ ]+@#\1****@#g'; }

section() { log ""; log "=== $1 ==="; }

scan() { # $1 title, $2 regex (ERE), rest: extra grep args
  local title="$1" re="$2"; shift 2
  local res
  res=$(grep -rnEI "${EXCL[@]}" "$@" -e "$re" "$REPO" 2>/dev/null | cut -c1-300 | redact | head -n 60)
  if [ -n "$res" ]; then section "$title"; log "$res"; fi
}

log "Software Security Guard quick scan"
log "Target: $REPO"
log "Date: $(date -u +%Y-%m-%dT%H:%M:%SZ)"

# --- Secrets & service roles ---
scan "Possible hardcoded secrets" 'sk_live_[A-Za-z0-9]|rk_live_|whsec_[A-Za-z0-9]|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35}|ghp_[0-9A-Za-z]{36}|github_pat_|xox[baprs]-[0-9A-Za-z]|-----BEGIN ([A-Z]+ )?PRIVATE KEY|sk-ant-[A-Za-z0-9]|sk-(proj-)?[A-Za-z0-9_-]{20,}|rzp_live_|"private_key":'
scan "DB URLs with inline password" '(postgres(ql)?|mysql|mongodb(\+srv)?|redis)://[^ :"]+:[^@ "]+@'
scan "Service-role / admin key references" 'service_role|SERVICE_ROLE|SUPABASE_SECRET|firebase-admin|serviceAccountKey|GOOGLE_APPLICATION_CREDENTIALS'
scan "Secrets in client-exposed env vars" '(NEXT_PUBLIC|VITE|REACT_APP|EXPO_PUBLIC|PUBLIC|NUXT_PUBLIC)_[A-Z0-9_]*(SECRET|SERVICE|PRIVATE|PASSWORD|TOKEN|ADMIN|OPENAI|ANTHROPIC|STRIPE_SK|RAZORPAY_KEY_SECRET)'

section "Committed env / key files"
find "$REPO" -path '*/node_modules' -prune -o -path '*/.git' -prune -o -type f \
  \( -name '.env' -o -name '.env.*' -o -name '*.pem' -o -name '*.key' -o -name '*.p12' -o -name 'id_rsa*' -o -name '*serviceAccount*.json' -o -name '*.tfstate' \) \
  -print 2>/dev/null | grep -vE '\.env\.(example|sample|template)$' | tee -a "$REPORT" >/dev/null
if [ -d "$REPO/.git" ]; then
  if [ -f "$REPO/.gitignore" ] && grep -qE '^\.env' "$REPO/.gitignore"; then log ".gitignore covers .env: yes"; else log ".gitignore covers .env: NO / not found"; fi
fi

# --- Injection & dangerous sinks ---
scan "Dangerous code execution" '\beval\(|new Function\(|child_process|execSync\(|\bexec\(|shell=True|os\.system\(|subprocess\.(call|run|Popen)\(|pickle\.loads?\(|yaml\.load\(|vm\.runIn'
scan "Raw / string-built SQL" '\$queryRawUnsafe|\$executeRawUnsafe|\.raw\(`|knex\.raw\(|sequelize\.query\(`|execute\(f"|execute\(".*%s.*" *%|SELECT .*\$\{|INSERT .*\$\{|UPDATE .*\$\{|DELETE .*\$\{'
scan "XSS sinks" 'dangerouslySetInnerHTML|\.innerHTML *=|insertAdjacentHTML|document\.write\(|v-html|\{@html|bypassSecurityTrust|\|safe\b|mark_safe\(|render_template_string\('
scan "NoSQL risky operators" '\$where|\$regex.*req\.|mapReduce'
scan "Possible SSRF (fetch of request-derived URL)" '(fetch|axios(\.get|\.post)?|got|request|urlopen|requests\.(get|post))\((req\.|request\.|params|query|body|url\b)'
scan "Open redirect candidates" 'redirect\((req\.|request\.)(query|params|body|args)|res\.redirect\(req\.'

# --- Crypto & randomness ---
scan "Weak crypto / insecure randomness" 'createHash\(.(md5|sha1).\)|hashlib\.(md5|sha1)\(|createCipher\(|-ecb|Math\.random\(\)|random\.(random|randint|choice)\(|DES|RC4'
scan "TLS verification disabled" 'rejectUnauthorized: *false|verify *= *False|InsecureSkipVerify|NODE_TLS_REJECT_UNAUTHORIZED'
scan "JWT decode without verify / alg none" 'jwt\.decode\(|algorithms=\[?.none|verify_signature.: *False|ignoreExpiration: *true'

# --- Web config ---
scan "Permissive CORS" "Access-Control-Allow-Origin['\"]?[:,] *['\"]\*|origin: *(true|['\"]\*['\"])|allow_origins=\[.\*.\]|CORS_ALLOW_ALL_ORIGINS *= *True"
scan "Insecure cookie flags" 'httpOnly: *false|secure: *false|SESSION_COOKIE_SECURE *= *False|sameSite: *.none'
scan "Debug / dev settings" 'DEBUG *= *True|debug: *true|APP_DEBUG=true|productionBrowserSourceMaps: *true|sourcemap: *true'
scan "Client-side guards (verify server also checks)" 'isAdmin|role *=== *.admin|localStorage\.(get|set)Item\(.(token|jwt|access)'

# --- Database / BaaS ---
scan "Supabase / Postgres RLS hints" 'disable row level security|using *\( *true *\)|security definer|user_metadata'
scan "Firebase open rules" 'allow read, write: if true|allow (read|write): if true|".read": *true|".write": *true'
scan "Mass assignment candidates" 'data: *req\.body|\.update\(req\.body|\.create\(req\.body|Object\.assign\([a-zA-Z_]+, *req\.body|\*\*request\.(json|data|form)'

# --- Payments ---
scan "Payment / webhook handling (check signature + server amount)" 'constructEvent|validateWebhookSignature|webhook|razorpay_signature|payment_intent|amount *: *req\.body|price *: *req\.body'

# --- Optional tools ---
section "Optional tools"
have() { command -v "$1" >/dev/null 2>&1; }
if have gitleaks; then log "gitleaks: running"; gitleaks detect --source "$REPO" --redact --no-banner -r "$OUT/gitleaks.json" >/dev/null 2>&1; log "  -> $OUT/gitleaks.json (exit $?)"; else log "gitleaks: not installed"; fi
if have semgrep; then log "semgrep: running"; semgrep scan --config p/default --config p/secrets --quiet --json -o "$OUT/semgrep.json" "$REPO" >/dev/null 2>&1; log "  -> $OUT/semgrep.json"; else log "semgrep: not installed"; fi
if have osv-scanner; then log "osv-scanner: running"; osv-scanner scan source -r "$REPO" > "$OUT/osv.txt" 2>&1; log "  -> $OUT/osv.txt"; else log "osv-scanner: not installed"; fi
if [ -f "$REPO/package.json" ] && have npm && [ -f "$REPO/package-lock.json" ]; then log "npm audit: running"; (cd "$REPO" && npm audit --omit=dev --json > "$OUT/npm-audit.json" 2>/dev/null); log "  -> $OUT/npm-audit.json"; fi
if have pip-audit && [ -f "$REPO/requirements.txt" ]; then log "pip-audit: running"; pip-audit -r "$REPO/requirements.txt" > "$OUT/pip-audit.txt" 2>&1; log "  -> $OUT/pip-audit.txt"; fi
if have trivy; then log "trivy: running"; trivy fs --scanners vuln,secret,misconfig -q "$REPO" > "$OUT/trivy.txt" 2>&1; log "  -> $OUT/trivy.txt"; else log "trivy: not installed"; fi

log ""
log "Done. Treat every hit as a lead; confirm in code, then rate with the SKILL.md rubric."
echo "Report: $REPORT"
