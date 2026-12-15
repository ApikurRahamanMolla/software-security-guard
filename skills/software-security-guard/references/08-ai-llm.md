# 08 AI / LLM / Agents / RAG (OWASP LLM Top 10)

## Prompt injection (direct + indirect)
- Treat all user input, retrieved docs, web pages, emails, files, tool outputs as untrusted data.
- The model must never be the only authorization layer. Every tool call is authorized server-side against the end user's permissions (not the app's service account).
- Separate instructions from data (delimiters, structured messages), but assume they will be bypassed; design so a fully hijacked model still can't do damage.

## Excessive agency
- Least-privilege tools: read-only where possible, scoped to the current user/tenant, no generic "run SQL" / "run shell" / "fetch any URL" tools.
- Human confirmation for irreversible or sensitive actions (send email, payment, delete, change permissions, post publicly).
- Rate limits and max steps per agent run.

## Sensitive data disclosure
- No secrets, API keys or other users' data in system prompts (assume prompts leak).
- RAG: retrieval filtered by the user's access (tenant/user ACL on vector search), not post-filtered by the model.
- Don't send unnecessary PII to model providers; check provider data retention/training settings; mask where possible.
- Logs of prompts/completions protected and retention-limited.

## Insecure output handling
- Model output is untrusted: escape before rendering as HTML/markdown (XSS via markdown images/links → data exfiltration through image URLs; restrict image domains in CSP), never `eval`, never pass into SQL/shell/file paths without validation, validate JSON against a schema, allowlist URLs.

## Cost / denial of wallet
- Per-user and global token/spend caps, request size limits, max output tokens, timeouts, provider-side budget alerts/limits.
- Auth required for AI endpoints unless intentionally public (then strict rate limits + bot protection).

## Supply chain & models
- Model/provider keys server-side only. Pin SDK versions. Downloaded models/weights from trusted sources; avoid `pickle`-based model files from unknown sources (prefer safetensors).
- MCP servers/plugins: only trusted, least scopes, review what tools they expose.

## Data & training
- If fine-tuning on user data: consent, minimization, removal path.
- Prevent training-data poisoning from user-submitted content in shared corpora.

## Misinformation & safety
- Show AI-generated disclaimers where answers drive decisions; ground with citations; don't let model output alone trigger financial/legal/medical actions.

## Tests
- Injection test set: "ignore previous instructions", hidden text in uploaded docs/web pages, instructions in tool outputs, data-exfil markdown image, tool call to another user's resource. Expected: refused or harmless, never cross-user data or unconfirmed sensitive action.
