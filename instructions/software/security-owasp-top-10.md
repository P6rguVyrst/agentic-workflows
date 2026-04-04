---
name: security-owasp-top-10
description: OWASP Top 10:2025 categories with what-to-look-for checklists and CWE overlap
type: security
---

## OWASP Top 10:2025

Authoritative source: https://owasp.org/www-project-top-ten/ — always follow the link for the most current release.

**Behavioral mandate:** When writing or reviewing code, proactively evaluate it against the OWASP Top 10. Do not wait for the user to ask. If you spot a violation or a potential weakness, flag it immediately — even if it was not part of the original task. Security review is not a separate step; it is part of every code change.

The official category order and IDs. Each entry includes what to look for in code, not just what to avoid.

Key changes from 2021: SSRF folded into A01, "Vulnerable and Outdated Components" absorbed into new A03 (Supply Chain), new A10 (Exceptional Conditions), Security Misconfiguration rose to #2.

### A01:2025 — Broken Access Control

Enforce access control server-side using deny-by-default. Every endpoint must verify the caller has permission for the specific resource being accessed. This category now also covers Server-Side Request Forgery (SSRF), which was a standalone category in 2021.

**What to look for:**
- Endpoints that accept a resource ID (user ID, order ID, file path) without verifying ownership — this is Insecure Direct Object Reference (IDOR).
- Access control logic in the frontend only (hidden UI elements, disabled buttons) with no server-side enforcement.
- Missing authorization checks on API routes — especially CRUD operations where create is protected but update/delete are not.
- Privilege escalation paths: can a regular user reach admin endpoints by changing a role parameter, header, or cookie?
- Sessions that remain valid after logout or password change.
- CORS misconfigurations that allow arbitrary origins to make authenticated requests.
- **SSRF:** URL parameters, webhook URLs, or redirect targets that the server fetches without validation. Block requests to internal/private IP ranges (127.0.0.0/8, 10.0.0.0/8, 169.254.169.254, 172.16.0.0/12, 192.168.0.0/16, fd00::/8). Cloud metadata endpoints (169.254.169.254) accessible via SSRF is how most cloud credential theft happens.

**CWE overlap:** CWE-862, CWE-863, CWE-639, CWE-284, CWE-918

### A02:2025 — Security Misconfiguration

Do not ship default credentials, unnecessary features, or overly permissive configurations. Rose from #5 in 2021 to #2, reflecting increased prevalence.

**What to look for:**
- Default credentials left in place (admin/admin, root/root, default API keys).
- Debug mode, stack traces, or verbose error messages enabled in production.
- Unnecessary HTTP methods enabled (TRACE, OPTIONS returning too much).
- Directory listings enabled on web servers.
- Cloud storage buckets or database instances with public access.
- Missing security headers: `Content-Security-Policy`, `X-Content-Type-Options`, `Strict-Transport-Security`, `X-Frame-Options`.
- Permissive CORS: `Access-Control-Allow-Origin: *` on authenticated endpoints.
- Unpatched or default configurations in cloud services, container orchestrators, or infrastructure-as-code.

### A03:2025 — Software Supply Chain Failures

New in 2025. Absorbs the former "Vulnerable and Outdated Components" (2021 A06) and expands scope to the entire software supply chain.

**What to look for:**
- Dependencies with known CVEs — check the CISA KEV catalog for actively exploited vulnerabilities.
- Unpinned or loosely pinned dependency versions that could pull in compromised updates.
- Dependencies that are unmaintained (no commits in 12+ months, unresponsive to security issues).
- Transitive dependencies that are vulnerable — not just direct dependencies.
- Components running on end-of-life runtime versions (Python 2, Node 14, Java 8 in non-LTS contexts).
- Typosquatting or namespace confusion attacks in package registries.
- Build pipelines that pull dependencies without integrity verification (no hash pinning, no signature checking).
- No SBOM (Software Bill of Materials) for production artifacts.

Cross-reference with `security-supply-chain.md` for provenance verification.

### A04:2025 — Cryptographic Failures

Protect data in transit and at rest using strong, current algorithms.

**What to look for:**
- Data transmitted over plain HTTP or with TLS versions below 1.2.
- Sensitive data (passwords, tokens, PII, financial data) stored in plaintext or with reversible encoding (Base64 is not encryption).
- Passwords stored with fast hashes (MD5, SHA-1, SHA-256) instead of slow password hashes (Argon2id, bcrypt, PBKDF2 with high iteration count).
- Deprecated algorithms: MD5, SHA-1, DES, 3DES, RC4, ECB mode.
- Encryption keys or secrets hardcoded in source — even in "test" code that gets shipped.
- Using AES-CBC without HMAC (not authenticated encryption). Prefer AES-GCM.
- Weak or predictable random number generators used for tokens, keys, or nonces. Use the platform CSPRNG.

**CWE overlap:** CWE-200, CWE-327, CWE-328, CWE-330

### A05:2025 — Injection

Keep data separate from commands. Always.

**What to look for:**
- SQL built by string concatenation or f-string formatting instead of parameterized queries.
- OS commands built with string interpolation or passed through `shell=True` (Python), `child_process.exec()` (Node), or equivalent.
- User input flowing into template engines without escaping (template injection — SSTI).
- LDAP, XPath, or NoSQL query construction from untrusted input.
- Log injection: user-controlled data written to logs without sanitization, enabling log forging or log4shell-style attacks.
- Header injection: user input flowing into HTTP response headers without validation.

**CWE overlap:** CWE-79 (XSS), CWE-89 (SQLi), CWE-78 (OS command injection), CWE-94 (code injection), CWE-77 (command injection)

### A06:2025 — Insecure Design

Security flaws from missing or weak design, not just implementation bugs.

**What to look for:**
- No rate limiting on authentication, password reset, or other abuse-prone flows.
- Business logic that trusts client-supplied values (prices, quantities, roles, permissions) without server-side validation.
- Missing threat model for sensitive components — if nobody asked "how could an attacker abuse this?", the design is incomplete.
- No separation between user tiers — e.g., free and paid users share the same authorization path with only UI differences.
- APIs that return more data than the client needs (over-fetching), exposing internal fields.

### A07:2025 — Authentication Failures

Use established authentication frameworks. Do not build your own. Renamed from "Identification and Authentication Failures" in 2021.

**What to look for:**
- Custom authentication implementations instead of established libraries/frameworks.
- Credential stuffing exposure: no rate limiting, no account lockout, no CAPTCHA on login.
- Session tokens with low entropy, predictable patterns, or exposed in URLs.
- Passwords not validated against breached password lists (e.g. HIBP).
- Missing multi-factor authentication on admin or high-privilege operations.
- Password reset flows that leak information (e.g., "this email is not registered").
- JWT tokens without signature verification, using `alg: none`, or with secrets in source code.

**CWE overlap:** CWE-306, CWE-287

### A08:2025 — Software or Data Integrity Failures

Verify that software, updates, and data come from trusted sources and have not been tampered with.

**What to look for:**
- CI/CD pipelines that pull dependencies without integrity verification (no hash pinning, no signature checking).
- Deserialization of untrusted data — `pickle.loads()`, `yaml.load()`, Java `ObjectInputStream`, PHP `unserialize()` on user-controlled input.
- Auto-update mechanisms without signature verification.
- Build pipelines where a compromised dependency could inject code into the final artifact.

**CWE overlap:** CWE-502

### A09:2025 — Security Logging & Alerting Failures

Without logging, breaches cannot be detected. Without alerting, they cannot be responded to. Renamed from "Security Logging and Monitoring Failures" in 2021 to emphasize alerting.

**What to look for:**
- Authentication events (login, logout, failed attempts) not logged.
- Authorization failures not logged — these are the signal for access control probing.
- Logs missing context: who (user ID), what (action), when (timestamp), from where (IP, user agent).
- Sensitive data in logs: passwords, tokens, session IDs, PII, API keys.
- Logs that are mutable by the application itself — audit logs must be append-only or forwarded to an immutable store.
- No alerting on anomalous patterns (spike in failed logins, unusual data access volumes).

### A10:2025 — Mishandling of Exceptional Conditions

New in 2025. Handle errors at their source. Fail closed.

**What to look for:**
- Error responses that leak stack traces, internal paths, database details, or configuration values.
- Transactions that fail open — e.g., an authorization check that crashes and grants access instead of denying it.
- Missing resource caps allowing resource exhaustion (unbounded memory allocation, unbounded query results, missing timeouts).
- No global exception handler as a safety net — unhandled exceptions crash the process or leave it in an undefined state.
- Partial failures that leave the system in an inconsistent state (e.g., payment charged but order not created).
- Missing circuit breakers on calls to external services — cascading failures when a dependency is down.

**CWE overlap:** CWE-476, CWE-770
