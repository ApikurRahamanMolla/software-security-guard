# 04 Injection, Input & Output Handling

## Input validation (all of it server-side)
- Schema-validate every request body, query, param, header used, and webhook payload (zod/valibot/yup, pydantic, Joi, class-validator). Reject unknown fields (`.strict()`), enforce types, lengths, ranges, enums, formats.
- Normalize before validating (Unicode NFKC, trimming, case) to avoid bypasses.
- Client validation is UX only.

## SQL injection (CWE-89)
- Flag string concatenation/template literals into queries: `` `SELECT ... ${x}` ``, `"... " + x`, `f"... {x}"`, `.raw(`, `$queryRawUnsafe`, `sequelize.query` with interpolation, `knex.raw` with interpolation, `cursor.execute(f"...")`, Supabase `.rpc` functions building dynamic SQL with `EXECUTE` and `||`.
- Dynamic ORDER BY / column / table names → allowlist mapping.
- Fix: parameterized queries / ORM bindings, `format('%I', ...)` + `%L` in plpgsql, least-privilege DB user.

## NoSQL injection
- MongoDB: user objects in filters (`{ email: req.body.email }` where body is `{"$ne":null}`), `$where`, `$regex` from input, `mapReduce` with JS. Fix: cast to string/validate types, `mongo-sanitize`/strict schemas, disable server-side JS.
- Firestore/Supabase filters built from user-provided operator strings → allowlist.

## OS command injection (CWE-78)
- `exec(`, `execSync(`, `spawn(... shell:true)`, `child_process` with interpolation, Python `os.system`, `subprocess(..., shell=True)`, `eval`, backticks in Ruby/PHP. Fix: argument arrays, no shell, allowlist values, or avoid shelling out.

## Code injection
- `eval`, `new Function`, `vm.runInContext` on input, `setTimeout(string)`, Python `eval/exec`, `pickle.loads`, `yaml.load` (use `safe_load`), Node `serialize-javascript` misuse, Java/PHP unserialize. Insecure deserialization = Critical when input reachable.

## Path traversal / file inclusion (CWE-22)
- User input in file paths (`fs.readFile(base + req.query.f)`, `send_file`, `path.join` without check). Fix: resolve then verify prefix, use IDs mapped to stored paths, reject `..`, absolute paths, null bytes. Also check zip extraction (Zip Slip).

## XSS (CWE-79)
- React: `dangerouslySetInnerHTML`, `href={userUrl}` (javascript: URLs), `ref.innerHTML`, markdown renderers with raw HTML enabled, `srcDoc`, SVG uploads rendered inline.
- Vue `v-html`, Angular `bypassSecurityTrust*`, Svelte `{@html}`, jQuery `.html()`, `document.write`, `insertAdjacentHTML`, template `|safe`/`{!! !!}`/`<%-`.
- DOM XSS sources: `location.hash`, `location.search`, `postMessage` without origin check, `window.name`.
- Fix: default framework escaping, DOMPurify for needed HTML, URL scheme allowlist (http/https/mailto), strict CSP with nonces, `Content-Type` correct on JSON (`application/json`) and `X-Content-Type-Options: nosniff`.

## SSTI (CWE-1336)
- User input used AS a template (Jinja `render_template_string(user)`, Handlebars/EJS/Pug compile of user text, email template builders, Liquid/Nunjucks). Fix: input only as variables, sandboxed env, autoescape on.

## SSRF (CWE-918)
- Features that fetch URLs: link previews, image proxy/resize, import from URL, webhooks configured by users, PDF generation (headless browser rendering user HTML), OAuth/JWKS URLs, RSS, AI "browse" tools.
- Fix: scheme allowlist (https), resolve DNS and block private/loopback/link-local/metadata ranges (127.0.0.0/8, 10/8, 172.16/12, 192.168/16, 169.254.169.254, ::1, fc00::/7, fd00:ec2::254), re-check after redirects (or disable redirects), block DNS rebinding (pin resolved IP), timeouts and size caps, egress firewall where possible. Cloud: IMDSv2 required on AWS.

## XXE / XML
- XML parsers with external entities/DTD enabled (SAML, SVG, DOCX/XLSX parsing, SOAP). Fix: disable DTDs/external entities (defusedxml in Python).

## Open redirect (CWE-601)
- `?next=`, `?redirect=`, `returnUrl` used directly. Fix: allow only relative paths starting with single `/` (not `//`) or allowlisted hosts.

## Header / log / CSV injection
- CRLF in headers (`res.setHeader` with input), email header injection in contact forms (newline in subject/from), log forging (newlines in logged input), CSV/formula injection in exports (cells starting with `= + - @ \t \r` → prefix `'`).

## Prototype pollution (JS)
- Deep merge/assign/set of user JSON (`lodash.merge` old versions, custom recursive merge, `qs` deep parsing, `Object.assign(target, JSON.parse(input))`). Fix: schemas, `Object.create(null)`, block `__proto__`/`constructor`/`prototype` keys, updated libs, `--disable-proto=delete` on Node where possible.

## ReDoS
- Regex with nested quantifiers `(a+)+`, `(.*)*`, overlapping alternations, applied to user input. Fix: rewrite, input length caps, RE2 (`re2` package) for user-supplied patterns, never compile user-supplied regex without RE2.

## File upload
- Validate magic bytes (file-type lib), extension allowlist, size cap, image re-encode (strips payloads/EXIF GPS), random server-side filenames, store outside web root or private bucket, serve with `Content-Disposition: attachment` for non-images and correct `Content-Type`, `nosniff`. Block SVG/HTML uploads rendered inline on main domain (serve user content from separate domain). Scan with ClamAV (free) where risk warrants. Limit count/total storage per user. Check archive bombs and zip slip.

## Email & forms
- Contact forms: rate limit + honeypot/Turnstile (free), header injection prevention, no open relay, no reflection of user content into outbound HTML without escaping.
