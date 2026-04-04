---
name: language-python
description: Python idioms, conventions, and style — Zen of Python, stdlib-first, logging, formatting
type: language
---

## The Zen of Python (PEP 20) — Design Principles

All Python code should follow the Zen of Python. These principles guide every design decision.

When writing or reviewing Python code, apply these principles:

1. **Beautiful is better than ugly.** Write clean, aesthetically pleasing code. If it looks like a mess, it is a mess.
2. **Explicit is better than implicit.** No magic. No hidden side effects. Name things clearly. Make intent obvious.
3. **Simple is better than complex.** If a simpler approach works, use it. Do not add layers of abstraction "just in case."
4. **Complex is better than complicated.** When complexity is genuinely needed, keep it structured and comprehensible — never tangled.
5. **Flat is better than nested.** Avoid deep nesting. Use early returns, guard clauses, and flat data structures.
6. **Sparse is better than dense.** Don't cram logic into single expressions. Spread it out for readability.
7. **Readability counts.** Code is read far more than it is written. Optimise for the reader.
8. **Special cases aren't special enough to break the rules.** Follow consistent patterns. Don't invent one-off hacks.
9. **Although practicality beats purity.** Rules exist to serve the code, not the other way around. Use judgement.
10. **Errors should never pass silently.** No bare `except:`. No swallowing exceptions. If something fails, surface it.
11. **Unless explicitly silenced.** Suppressing an error is acceptable only when the decision is deliberate, documented, and narrow (e.g. `contextlib.suppress(FileNotFoundError)`).
12. **In the face of ambiguity, refuse the temptation to guess.** If the requirement is unclear, stop and ask. Do not assume.
13. **There should be one— and preferably only one —obvious way to do it.** Pick the idiomatic approach. Don't offer three alternatives.
14. **Now is better than never.** Ship working code. Don't gold-plate.
15. **Although never is often better than right now.** Don't rush a half-baked solution. If it can't be done properly right now, say so.
16. **If the implementation is hard to explain, it's a bad idea.** If you can't describe what the code does in a sentence, simplify it.
17. **If the implementation is easy to explain, it may be a good idea.** Simplicity is a strong signal of correctness.
18. **Namespaces are one honking great idea — let's do more of those.** Use modules, classes, and packages to organise scope. Avoid polluting namespaces.

## Standard library first

Prefer the standard library over third-party packages. `pathlib`, `itertools`, `collections`, `dataclasses`, `contextlib`, `functools`, `typing`, `json`, `csv`, `subprocess`, `logging` — these solve most problems without adding dependencies. Only reach for a third-party library when the stdlib solution is genuinely inadequate.

## Functions over classes

Default to plain functions and modules as namespaces. Use `dataclasses` or `NamedTuple` when you need structured data. Only use classes when you need mutable state with behaviour. Do not write Java-style single-method classes — a function is fine.

## String formatting

Use f-strings. Do not use `.format()` or `%` formatting unless there is a specific reason (e.g. logging format strings with lazy evaluation).

## Docstrings

Docstrings (`"""..."""`) are runtime-accessible via `__doc__` and should only contain documentation about what the code does. Development metadata like upstream issue references, ticket numbers, changelog notes, or attribution do not belong in docstrings — use `#` comments instead.

## Logging

Use the `logging` module, not `print()`.

### Why not `print()`

`print()` goes to stdout with no level, no timestamp, and no structured context. It is unroutable, unfilterable, and invisible to log aggregation. `logging` gives you all of that for free.

### No logging configuration in library code

Libraries should only create loggers (`logging.getLogger(__name__)`) and never call `logging.basicConfig()` or add handlers. The application entry point decides handlers, formatters, and levels. A library that configures logging will fight with the application's logging setup. This follows the Python logging HOWTO.

### Lazy formatting in log calls

Use `logger.info("Processing %s", item)`, not `logger.info(f"Processing {item}")`. With lazy formatting, string interpolation is skipped entirely if the log level is disabled. With f-strings, the interpolation happens unconditionally before `logger.info` is even called — wasted work in hot paths, and a principle violation (doing work before knowing if it's needed).

## Security

Python-specific security rules (`shell=True`, `pickle`, `eval`/`exec`) are covered in `security-owasp-top-10.md` (A05 Injection, A08 Integrity) and `security-practical-rules.md`. Apply them to all Python code.
