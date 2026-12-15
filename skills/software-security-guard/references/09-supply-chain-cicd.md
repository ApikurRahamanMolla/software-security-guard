# 09 Supply Chain, Dependencies, CI/CD, Containers

## Dependencies
- Run: `npm audit --omit=dev` / `pnpm audit` / `yarn npm audit`, `pip-audit`, `osv-scanner -r .`, `govulncheck`, `cargo audit`, `bundle audit`, `composer audit`.
- Prioritize reachable Critical/High in runtime deps. Upgrade to patched versions; if none, mitigate or replace.
- Lockfile committed and used in CI (`npm ci`, `pnpm install --frozen-lockfile`, `pip install --require-hashes` where feasible).
- Remove unused deps (`npx depcheck`, `npx knip`). Fewer deps = smaller attack surface.
- Check new/obscure packages: typosquats (names close to popular ones), very new packages, single maintainer, install scripts. Be careful with AI-suggested package names that may not exist (slopsquatting): verify on the registry.
- Disable/inspect install scripts where possible (`npm config set ignore-scripts true` in CI with explicit rebuilds, or pnpm `onlyBuiltDependencies`).
- Framework versions: keep Next.js/React/Node/Django/etc. on supported, patched versions (check advisories, e.g. Next.js middleware auth bypass CVE-2025-29927 fixed in 12.3.5/13.5.9/14.2.25/15.2.3; React Server Components RCE advisories in late 2025: upgrade to patched React/Next.js versions).
- Runtime: Node LTS, Python supported version, OS base images updated.
- Generate SBOM for client deliverables when asked (`syft`, `cyclonedx-npm`).

## Source control
- Branch protection on main: PR required, reviews, status checks, no force-push.
- Secret scanning + push protection on; Dependabot/Renovate alerts and security updates on.
- 2FA required for all org members; remove ex-members; least repo permissions.
- `.gitignore` covers `.env*`, keys, `*.pem`, build output, local DBs, `.DS_Store`.
- CODEOWNERS for security-sensitive paths optional.

## GitHub Actions / CI
- Top-level `permissions: contents: read`; grant more per job only as needed.
- Pin third-party actions to full commit SHA (not `@v1`/`@main`).
- Avoid `pull_request_target` with checkout of PR code; never expose secrets to fork PRs.
- No untrusted input (`${{ github.event.issue.title }}`, PR titles, branch names) directly in `run:` scripts → pass via env vars.
- Use OIDC to cloud instead of long-lived keys.
- Secrets masked; no `set -x` echoing env; artifacts don't contain `.env` or secrets.
- Self-hosted runners not used for public repos.
- Run linters: `actionlint`, `zizmor` (free) for workflow security.
- Deploy only from protected branch; required approvals for production environment.

## Containers & IaC
- Minimal base image (distroless/alpine/slim), pinned digest, non-root `USER`, no secrets in `ENV`/`ARG`/layers, `.dockerignore` excludes `.env`, `.git`, `node_modules`.
- Scan: `trivy image <img>`, `trivy fs .`, `hadolint Dockerfile`, `grype`.
- IaC (Terraform, k8s, CloudFormation, docker-compose): `checkov -d .` or `trivy config .`; no public buckets, no 0.0.0.0/0 on admin/DB ports, encryption on, logging on.
- Kubernetes: no privileged pods, read-only root FS, resource limits, network policies, secrets not in plain ConfigMaps, RBAC least privilege.
- Terraform state stored encrypted and private (contains secrets).

## Build integrity
- Reproducible builds where possible; build in CI not on laptops; artifacts from CI only.
- Production source maps not public (or uploaded privately to error tracker).
- Integrity attributes (SRI) on third-party CDN scripts, or self-host them.
- Third-party scripts (analytics, chat widgets, tag managers) reviewed: they run with full page access. Minimize and restrict via CSP.
