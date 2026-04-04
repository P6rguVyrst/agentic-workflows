---
name: security-supply-chain
description: Mandatory dependency provenance checklist — verify before recommending any package or image
type: security
---

## Supply Chain Security — MANDATORY for all dependency recommendations

Never recommend, install, or pull ANY dependency without verifying its provenance first.

### Checklist — run through EVERY time before recommending a dependency:

1. **Start from the authoritative source.** If the user provides a URL, start there. Read the ENTIRE README including all sections. If no URL provided, ASK the user. Do NOT search registries and guess.

2. **Never fabricate or guess.** Do NOT construct package names, registry paths, or image references from patterns. The only valid source for a package name is the project's own pyproject.toml, package.json, or official docs.

3. **Verify the publisher.** For Docker Hub: check namespace owner via API. For npm/PyPI: confirm the maintainer matches the expected org. For ghcr.io: confirm the org owns the source repo.

4. **Read the docs thoroughly before claiming something doesn't exist.** Don't skim. If the user links to a page, read the full page including all subsections.

5. **Pin immutably.** Docker: pin by `@sha256:` digest. Python (pip/uv/uvx): pin by exact version AND `--hash=sha256:...` where supported. npm: pin by exact version (lock files record integrity hashes). Always use the strongest pinning the tooling supports — exact version is the floor, not the ceiling.

6. **When in doubt, stop and ask.** The cost of asking is near zero. The cost of a supply chain compromise is enormous.
