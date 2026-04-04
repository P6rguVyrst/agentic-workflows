---
name: security-cwe-top-25
description: CWE Top 25 (2025) ranked weakness list with per-CWE guidance and OWASP cross-references
type: security
---

## CWE Top 25 (2025) — Complete List

Authoritative source: https://cwe.mitre.org/top25/ — always follow the link for the most current annual list.

The ranked list of the 25 most dangerous software weaknesses. Items already covered in depth by an OWASP category are marked with a cross-reference; additional guidance is provided for items not fully covered.

| Rank | CWE | Name | Guidance |
|------|-----|------|----------|
| 1 | CWE-79 | Cross-site Scripting (XSS) | Escape all user-controlled output in HTML context. Use framework auto-escaping (React, Jinja2 autoescape, Go html/template). Never use `innerHTML`, `dangerouslySetInnerHTML`, or `| safe` with untrusted data. Use Content-Security-Policy headers. See A05. |
| 2 | CWE-89 | SQL Injection | Parameterized queries only. Never build SQL by concatenation. Applies to all SQL-like languages (HQL, JPQL, Cypher). See A05. |
| 3 | CWE-352 | Cross-Site Request Forgery (CSRF) | Use anti-CSRF tokens for all state-changing operations. Set `SameSite=Lax` or `SameSite=Strict` on session cookies. Verify `Origin` header on state-changing requests. Do not rely on `Referer` alone. |
| 4 | CWE-862 | Missing Authorization | Every endpoint must enforce authorization. See A01. (SSRF also now under A01.) |
| 5 | CWE-787 | Out-of-bounds Write | Bounds-check all array/buffer writes. In C/C++: use bounds-checked APIs, avoid raw pointer arithmetic. In Rust: avoid `unsafe` blocks for buffer manipulation. In managed languages: validate indices before assignment. |
| 6 | CWE-22 | Path Traversal | Never accept user-supplied file paths without canonicalization and containment check. Resolve to absolute path, verify it is within the intended directory. Reject `..` segments — do not attempt to strip them. See practical rules. |
| 7 | CWE-416 | Use After Free | Relevant to C/C++ and Rust unsafe code. Use RAII, smart pointers, and ownership semantics. In Rust: do not use `unsafe` to circumvent the borrow checker. Audit all manual memory management. |
| 8 | CWE-125 | Out-of-bounds Read | Validate array/buffer indices before read. In C/C++: use bounds-checked APIs. Can leak sensitive memory contents (cf. Heartbleed). |
| 9 | CWE-78 | OS Command Injection | Never pass user input through a shell. Use safe APIs with argument lists. See A05. |
| 10 | CWE-94 | Code Injection | No `eval()`, `exec()`, `Function()`, or equivalent on untrusted input. If you think you need eval, you need a different design. See A05. |
| 11 | CWE-120 | Buffer Overflow | Use length-checked functions. Avoid `strcpy`, `sprintf`, `gets`, `scanf` without width specifiers. Use `strncpy`, `snprintf`, `fgets`, or safer alternatives. |
| 12 | CWE-434 | Unrestricted File Upload | Validate file type server-side using content inspection (magic bytes), not just extension or MIME type from the client. Store uploads outside the webroot. Never execute uploaded files. Set size limits. Scan for malware. |
| 13 | CWE-476 | NULL Pointer Dereference | Check for null/None before dereferencing. In languages with optionals (Rust Option, TypeScript strict null checks), use them. Do not suppress null warnings. |
| 14 | CWE-121 | Stack-based Buffer Overflow | Avoid variable-length arrays on the stack. Validate sizes before stack allocation. Use heap allocation with bounds checking for variable-size data. |
| 15 | CWE-502 | Deserialization of Untrusted Data | Never `pickle.loads()`, `yaml.load()`, Java `ObjectInputStream.readObject()`, or PHP `unserialize()` on untrusted input. Use `json` for data interchange. If YAML is required, use `yaml.safe_load()`. See A08. Also related to A03 (supply chain). |
| 16 | CWE-122 | Heap-based Buffer Overflow | Validate allocation sizes. Check arithmetic for integer overflow before allocation. Use safe allocation wrappers. |
| 17 | CWE-863 | Incorrect Authorization | Authorization checks exist but are wrong — e.g., checking the wrong role, comparing the wrong user ID, or using OR instead of AND. Test authorization logic with negative cases (user A tries to access user B's resource). See A01. |
| 18 | CWE-20 | Improper Input Validation | Validate all input at system boundaries: type, length, range, format, allowed characters. Reject invalid input — do not attempt to "fix" or sanitize it. Apply to: user input, API payloads, file contents, environment variables, URL parameters. |
| 19 | CWE-284 | Improper Access Control | Umbrella category. Ensure access control is enforced at every layer — not just the UI. See A01. |
| 20 | CWE-200 | Exposure of Sensitive Information | Do not leak internal paths, stack traces, database errors, or configuration details in error responses. Do not include sensitive fields in API responses unless explicitly needed. See A04, A02, A10. |
| 21 | CWE-306 | Missing Authentication for Critical Function | Every administrative, configuration, or data-destructive endpoint must require authentication. "Internal only" is not authentication — internal networks get breached. See A07. |
| 22 | CWE-918 | Server-Side Request Forgery (SSRF) | Now under A01 in OWASP 2025. See A01 for full guidance. |
| 23 | CWE-77 | Command Injection | Distinct from OS command injection (CWE-78): applies to any interpreter (mail commands, LDAP, database admin tools). Same mitigation — do not pass untrusted input into command interpreters. See A05. |
| 24 | CWE-639 | Authorization Bypass Through User-Controlled Key | The application uses a user-supplied key (ID, filename, token) to look up a resource without verifying the user owns it. This is the root cause of IDOR. Always verify ownership server-side. See A01. |
| 25 | CWE-770 | Allocation of Resources Without Limits | Implement rate limiting, timeouts, and resource caps. Do not allow unbounded allocation based on user input (unbounded loops, unlimited file uploads, unlimited query results, unbounded regex — ReDoS). |
