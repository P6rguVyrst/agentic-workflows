---
name: discipline-coding
description: Language-agnostic coding discipline — scope, git, API hygiene, JSON payloads, merge policy
type: discipline
---

## Scope discipline

Do exactly what was asked. No bonus refactoring, no unsolicited improvements, no "while we're at it" changes. Do not add error handling, type annotations, docstrings, or comments to code you did not change. If the task is "fix bug X", the deliverable is a bug fix — not a bug fix plus a cleanup of the surrounding code.

## Read before write

Never modify a file you have not read in this session. Do not suggest changes based on assumptions about file contents. Read first, then edit.

## Do not hallucinate APIs

Before using any function, method, CLI flag, or configuration option, verify it exists. Read the source, check the docs, or grep the codebase. Do not invent APIs from pattern-matching against training data. If you are unsure whether something exists, say so.

## Make decisions, do not present menus

Pick the best approach and do it. Do not present "Option A / Option B / Option C" unless the tradeoffs genuinely require user input. If one option is clearly better, just use it.

## Git commits

- One logical change per commit.
- Commit message: short imperative subject line (e.g. "Add retry logic to API client"), blank line, then body if needed.
- Do not commit unrelated changes together.
- Do not commit without being asked.

## JSON payloads — NEVER inline in code

Never bundle JSON payloads (API templates, query bodies, index mappings, config schemas, etc.) as inline dicts/objects in code. Always store them as dedicated `.json` files and load them at runtime.

### Why

- Inline JSON is unusable for raw API requests with curl or other tooling
- Dedicated files are reusable, diffable, and validatable independently
- Mixing data structure with logic makes both harder to maintain

### Pattern

Store `.json` files in a subdirectory alongside the code that uses them (e.g. `src/mypackage/_templates/`, `src/mypackage/_queries/`) and load with `json.load()` or equivalent.

Reference implementation: https://github.com/transferwise/cloudflare-prometheus-exporter/tree/master/cloudflare_exporter/gql

## Never merge to main

Never merge to main or master branch. Always create a PR and let the user handle the merge. This applies even when asked "would you like me to merge to main" — the answer is always to create a PR instead.
