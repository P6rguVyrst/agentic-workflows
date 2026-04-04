# Agentic Workflows

Shared coding standards for AI coding agents.

## Setup

```sh
make all              # configure all agents
make claude           # configure claude code
make codex            # configure codex cli
make gemini           # configure gemini cli
make status           # show what's configured
make clean            # remove all
make clean-claude     # remove claude only
```

Existing user config is preserved — instructions are injected as a managed block.

## Instruction files

```
instructions/software/
  discipline-coding.md           coding discipline, git, JSON, merge policy
  language-python.md             python idioms and conventions
  security-supply-chain.md       dependency provenance checklist
  security-owasp-top-10.md       OWASP Top 10:2025
  security-cwe-top-25.md         CWE Top 25 (2025)
  security-practical-rules.md    security coding habits, CISA KEV
```
