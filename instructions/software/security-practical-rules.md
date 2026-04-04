---
name: security-practical-rules
description: Concrete security coding habits enforcing OWASP Top 10 and CWE Top 25, plus CISA KEV guidance
type: security
---

## Practical Security Rules

Concrete coding habits that enforce the OWASP Top 10 and CWE Top 25. These are the rules to apply on every code change.

### Authoritative references

- **OWASP Top 10:** see `security-owasp-top-10.md`
- **CWE Top 25:** see `security-cwe-top-25.md`
- **CISA Known Exploited Vulnerabilities (KEV):** https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json

**When to check the CISA KEV catalog:** Before recommending or approving any dependency, library, or component that handles network input, authentication, or deserialization. If a dependency has a CVE, check whether it appears in the KEV — a KEV listing means active exploitation in the wild and is a hard block on using that version.

When querying the CISA KEV catalog (or any large JSON API) via curl/wget, always pipe through `jq --compact-output` to avoid burning tokens on whitespace:

```sh
curl -s https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json | jq --compact-output
```

---

### No secrets in code

Never hardcode passwords, API keys, tokens, or connection strings. Load them from environment variables, secret managers, or configuration files excluded from version control. If you see a secret in code, flag it immediately.

### Validate at system boundaries

All input from users, external APIs, files, and environment variables must be validated before use. Do not trust upstream systems to send well-formed data. Validate type, range, length, and format. Reject invalid input — do not attempt to "fix" it. (Enforces CWE-20.)

### Parameterized queries only

Never construct SQL, LDAP, or other query strings by concatenation or string formatting. Use parameterized queries or prepared statements. This applies regardless of whether the input "looks safe." (Enforces CWE-89.)

### No sensitive data in logs

Never log passwords, tokens, API keys, session IDs, PII, or any data that could be used to impersonate a user or escalate access. If you need to log a reference to such data, log an opaque identifier (e.g. a hash or last-four characters). When in doubt, don't log it. (Enforces CWE-200, A09.)

### Audit trails

Security-relevant actions (authentication, authorization decisions, data access, configuration changes, privilege escalation) must be logged with: who, what, when, and from where. Audit logs must not be suppressible by the actor being audited. (Enforces A09.)

### Don't roll your own cryptography

Use established libraries for encryption, hashing, signing, and random number generation. Do not implement cryptographic algorithms, invent token formats, or build your own authentication protocols. Use the platform-standard CSPRNG for generating secrets — never use non-cryptographic random sources like `Math.random()` or `random.random()` for security-sensitive values. (Enforces A04.)

### Path traversal prevention

Never accept user-supplied file paths without validation. Resolve paths to their canonical form and verify they remain within the expected directory. Reject paths containing `..` or other traversal patterns rather than attempting to sanitize them. (Enforces CWE-22.)

### Principle of least privilege

Request only the permissions, scopes, and access levels that are actually needed. Do not run services as root, request admin scopes "just in case", or grant broad file permissions for convenience.

### Fail closed

On error, deny access rather than granting it. A crashed authorization check means "no access", not "skip the check." Partial failures must not leave the system in a permissive state.

### Defence in depth for SSRF

When the application makes server-side HTTP requests, apply all of: (1) allowlist permitted target hosts, (2) block private/internal IP ranges including cloud metadata endpoints, (3) do not follow redirects to internal addresses, (4) set timeouts to prevent hanging connections. (Enforces CWE-918, A01.)

### Anti-CSRF on state-changing operations

All state-changing endpoints (POST, PUT, DELETE, PATCH) must be protected against CSRF. Use framework-provided anti-CSRF tokens. Set `SameSite` attribute on session cookies. Do not rely solely on checking the `Referer` header. (Enforces CWE-352.)
