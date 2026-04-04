#!/usr/bin/env bash
# Generate concatenated instructions for Codex and inject as a managed block.
# Codex does not support @-references — content must be inlined.
# Usage: generate-codex.sh <source-dir> <output-file>
set -euo pipefail
shopt -s nullglob

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
src_dir="${1:?Usage: generate-codex.sh <source-dir> <output-file>}"
output="${2:?Usage: generate-codex.sh <source-dir> <output-file>}"

files=("$src_dir"/*.md)
if [ ${#files[@]} -eq 0 ]; then
  echo "no .md files found in $src_dir" >&2
  exit 1
fi

block=""
for f in "${files[@]}"; do
  block="${block}$(cat "$f")"$'\n\n'
done

# Check size before writing — codex has a 32 KiB cap on combined instructions
block_size=${#block}
if [ "$block_size" -gt 32768 ]; then
  echo "ERROR: managed block is ${block_size} bytes — codex has a 32 KiB cap" >&2
  exit 1
fi

"$SCRIPT_DIR/managed-block.sh" "$output" "$block"
