# 03 Cryptography & Encryption

## In transit
- HTTPS on every page, API, webhook, asset; HTTP redirects to HTTPS (301).
- HSTS: `Strict-Transport-Security: max-age=31536000; includeSubDomains` (add `preload` only when all subdomains are HTTPS).
- TLS 1.2+ only, TLS 1.3 preferred; no SSLv3/TLS1.0/1.1, no RC4/3DES/export ciphers. Check with testssl.sh or SSL Labs.
- Valid cert, auto-renewal (Let's Encrypt/host managed), CAA DNS record optional.
- No mixed content. Internal service-to-service traffic encrypted too (DB connections `sslmode=require`/`verify-full`, Redis TLS).
- Never disable cert verification (`rejectUnauthorized: false`, `verify=False`, `InsecureSkipVerify`).

## At rest
- DB, disks, object storage, backups encrypted (most managed hosts do by default; confirm).
- Field-level encryption for high-risk data (government IDs, bank details, health data, API tokens of customers, OAuth refresh tokens) using AES-256-GCM or libsodium secretbox/XChaCha20-Poly1305 with keys from KMS/secret manager (envelope encryption: data key encrypted by master key).
- Keys never stored in the same DB/repo as the data. Key rotation plan with key IDs stored next to ciphertext.
- Backups and exports (CSV dumps, logs) encrypted and access-controlled.
- Delete = really delete (or crypto-shred by destroying the key).

## Password & secret hashing
- Passwords: argon2id (m≥19 MiB, t≥2, p=1) or bcrypt (cost ≥12; note 72-byte limit) or scrypt. Never MD5, SHA-1, SHA-256 alone, or unsalted hashes.
- Store API keys, reset tokens, OTPs, refresh tokens as hashes (SHA-256 is fine for high-entropy random tokens) and compare in constant time.
- HMAC for integrity (webhooks, signed URLs): HMAC-SHA256, constant-time compare (`crypto.timingSafeEqual`, `hmac.compare_digest`).

## Randomness
- Security values from CSPRNG only: Node `crypto.randomBytes`/`crypto.randomUUID`/`crypto.getRandomValues`, Python `secrets`, Go `crypto/rand`.
- `Math.random()`, Python `random`, timestamps, incremental IDs, short UUID slices for tokens = finding.
- Token length ≥ 128 bits (e.g. 32 hex chars from 16 bytes; prefer 32 bytes).

## Algorithm hygiene (flag any of these)
- MD5/SHA-1 for security, DES/3DES, RC4, AES-ECB, CBC without MAC, static or reused IVs/nonces (fatal for GCM), hardcoded keys, keys derived from passwords without KDF (use PBKDF2 ≥ 600k iterations SHA-256, scrypt or argon2), RSA < 2048 bits, RSA PKCS#1 v1.5 encryption, homemade crypto, base64 or XOR called "encryption".
- Use high-level vetted libraries (libsodium/tweetnacl, Web Crypto, Python `cryptography` Fernet/AESGCM, Node `crypto` with GCM correctly). Don't hand-roll.

## Signing & tokens
- JWT: see 01. Signed URLs short-lived and scoped to one object/action.
- Email/magic links: single-use, short expiry, bound to purpose.
- Webhooks: verify provider signature on raw body + timestamp tolerance (replay protection).

## Client-side storage
- No secrets or sensitive PII in `localStorage`/`sessionStorage`/IndexedDB/cookies without HttpOnly. Browser "encryption" with a key shipped in JS gives no protection.
- Mobile: Keychain/Keystore only (see 12).

## Tests
- Hash format check in DB (`$argon2id$` / `$2b$12$`).
- grep for `createCipher(` (deprecated), `aes-.*-ecb`, `md5(`, `sha1(`, `Math.random`, `random.random`, `verify=False`, `rejectUnauthorized`.
- testssl.sh / SSL Labs grade A or better.
