# AGENTS.md: Software Security Guard

When asked to run a security audit, security check, pre-launch review or "software security guard" on this codebase:

1. Read `skills/software-security-guard/SKILL.md` and follow its workflow, ground rules, severity rubric, report format and release gate.
2. Load only the reference files in `skills/software-security-guard/references/` that apply to this stack.
3. Run `bash skills/software-security-guard/scripts/quick_scan.sh . ./ssg-report` as the first automated pass.
4. Present a remediation plan and wait for approval before changing code.
5. Never print secret values, never invent findings, never run dynamic tests against production.
