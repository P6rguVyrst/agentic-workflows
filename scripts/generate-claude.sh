#!/usr/bin/env bash
# Generate @-references for Claude Code and inject as a managed block.
# Usage: generate-claude.sh <source-dir> <output-file>
set -euo pipefail
shopt -s nullglob

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
src_dir="${1:?Usage: generate-claude.sh <source-dir> <output-file>}"
output="${2:?Usage: generate-claude.sh <source-dir> <output-file>}"

abs_src="$(cd "$src_dir" && pwd)"

lines=()
for f in "$abs_src"/*.md; do
  lines+=("@${f}")
done

if [ ${#lines[@]} -eq 0 ]; then
  echo "no .md files found in $src_dir" >&2
  exit 1
fi

block="$(printf '%s\n' "${lines[@]}")"

"$SCRIPT_DIR/managed-block.sh" "$output" "$block"
