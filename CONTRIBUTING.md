# Contributing to Software Security Guard

Thank you for helping make software safer for everyone. All contributions are welcome: new checks, fixes to wrong advice, framework-specific guidance, scan patterns, test cases, translations and typo fixes.

## How to contribute
1. Fork the repo and create a branch: `git checkout -b add-django-csrf-checks`.
2. Make your change. Keep checks short and actionable: **what to look for → how to fix it**.
3. If you edit `scripts/quick_scan.sh`, run `shellcheck` and test it on a small sample project.
4. Open a pull request describing what changed and why, with a source (OWASP, vendor docs, CVE, RFC) for any security claim.

## Quality rules
- **Defensive only.** No working exploits, attack payloads against real systems, or instructions for targeting systems you don't own.
- **Accurate and sourced.** Security advice must be correct and current. Link the source in the PR.
- **Free tools only.** Any tool we recommend must be free and licensed for commercial use.
- **No secrets, ever.** Don't include real keys, tokens or personal data, even in examples. Use obvious fakes like `sk_test_EXAMPLE`.
- **Vendor-neutral.** Mention products only when the check is specific to them.
- **Plain English.** Short sentences. Readers include beginners and non-native speakers.

## Where things go
| Change | File |
|---|---|
| Workflow, severity, report, release gate | `skills/software-security-guard/SKILL.md` |
| Domain checks | `skills/software-security-guard/references/NN-*.md` |
| Scan patterns | `skills/software-security-guard/scripts/quick_scan.sh` |
| Prompt for non-skill AI tools | `prompts/master-audit-prompt.md` |

Please add a line to `CHANGELOG.md` under "Unreleased".

## Reporting a wrong or dangerous check
Open an issue with the "Incorrect check" template. If the issue is itself a security risk, see [SECURITY.md](SECURITY.md).

## Conduct
Be respectful and constructive. See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
