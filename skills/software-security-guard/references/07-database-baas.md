# 07 Database & Backend-as-a-Service

## Supabase
- RLS ENABLED on every table in exposed schemas (`public` and any schema exposed via API). Query:
  ```sql
  select schemaname, tablename, rowsecurity from pg_tables where schemaname in ('public') order by 2;
  ```
  Any `false` on a table with user data = Critical.
- Policies per operation (SELECT/INSERT/UPDATE/DELETE); review with:
  ```sql
  select schemaname, tablename, policyname, cmd, roles, qual, with_check from pg_policies order by 2;
  ```
- Red flags: `using (true)` for authenticated/anon on private data; UPDATE without `with check` (lets users change owner_id); policies using `auth.jwt() -> 'user_metadata'` (user-editable!) for authorization (use `app_metadata` or a roles table); missing `to authenticated`; INSERT policies not checking `owner_id = auth.uid()`.
- Performance-safe pattern: `(select auth.uid()) = user_id`, index on `user_id`.
- Views: run as owner by default and bypass RLS → use `security_invoker = true` (PG15+) or revoke from anon/authenticated.
- Functions: `SECURITY DEFINER` functions bypass RLS → set `search_path = ''`, check `auth.uid()` inside, revoke `EXECUTE` from `anon`/`public` where not needed. RPCs callable by anon reviewed.
- Grants: revoke unnecessary privileges from `anon`; sensitive tables in a non-exposed schema.
- Storage: buckets private unless truly public; storage.objects policies scoped to owner path (`(storage.foldername(name))[1] = auth.uid()::text`); file size/MIME limits on bucket.
- Auth settings: email confirmation on, secure password policy, leaked password protection, OTP expiry short, redirect URL allowlist exact, rate limits, CAPTCHA on auth, disable unused providers, MFA for admins.
- Run Supabase Security Advisor / `supabase db lint` (splinter) and fix all ERROR/WARN security lints.
- `service_role` key: see 02. Edge functions verify JWT unless intentionally public (webhooks with signature).
- Realtime: authorization on private channels; postgres_changes respects RLS only with correct policies.
- Network restrictions + SSL enforcement on DB; DB password strong and rotated; Point-in-time recovery/backups enabled for production.

## Firebase
- Firestore/RTDB/Storage rules: no `allow read, write: if true;` and no `if request.auth != null` alone for private data (any user can read all). Use `request.auth.uid == resource.data.ownerId`, validate `request.resource.data` fields and types, block role field writes.
- Rules tested with emulator unit tests (`@firebase/rules-unit-testing`).
- App Check enabled for supported services. API key restricted. Admin SDK server-only.
- Cloud Functions: verify `context.auth` / ID tokens; callable functions validate input.
- Auth: email enumeration protection on, authorized domains minimal.

## PostgreSQL / MySQL (self-managed or managed)
- Not publicly reachable (private network/IP allowlist) unless required; TLS enforced.
- App user: least privilege (no SUPERUSER, no CREATEROLE, no DDL); separate read-only user for analytics.
- Strong unique passwords; default accounts removed/locked.
- Parameterized queries everywhere (see 04).
- Constraints as defense: NOT NULL, CHECK, UNIQUE, FK; money and quantity constraints.
- Audit sensitive tables; `pgaudit` where needed.
- Migrations reviewed for accidental `GRANT … TO public`, dropped RLS, disabled triggers.

## MongoDB
- Auth enabled, not bound to 0.0.0.0 without firewall, TLS on, Atlas IP access list not `0.0.0.0/0`, least-privilege DB users, schema validation, no `$where`.

## Redis / caches / queues
- Not public; AUTH/ACL set; TLS; no sensitive data without TTL; queue jobs validated (job payloads are untrusted input).

## Backups & data lifecycle
- Automated backups, encrypted, stored separately, retention defined, RESTORE TESTED.
- Prod data not copied to dev/staging without masking.
- Soft-deleted data purged per retention; user deletion cascades to backups policy documented.

## ORMs (Prisma, Drizzle, TypeORM, Sequelize, SQLAlchemy, Django ORM)
- No `$queryRawUnsafe`/`raw` with input; `select` explicit fields for responses (don't return full model with password hash); mass assignment prevented (no `data: req.body`).
