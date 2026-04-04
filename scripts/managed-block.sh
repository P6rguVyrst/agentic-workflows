#!/usr/bin/env bash
# Insert or update a managed block in a file, preserving user content.
#
# Usage: managed-block.sh <output-file> <block-content>
#
# - If the file doesn't exist, creates it with just the block.
# - If the file exists without markers, appends the block.
# - If the file exists with markers, replaces the block in place.
# - Idempotent — safe to run repeatedly.
set -euo pipefail

BEGIN_MARKER="<!-- BEGIN regyrock/agentic-workflows managed block -->"
END_MARKER="<!-- END regyrock/agentic-workflows managed block -->"

output="${1:?Usage: managed-block.sh <output-file> <block-content>}"
block_content="${2:?Usage: managed-block.sh <output-file> <block-content>}"

# Strip trailing blank lines from block content
block_content="$(printf '%s' "$block_content")"

managed_block="$(printf '%s\n%s\n%s' "$BEGIN_MARKER" "$block_content" "$END_MARKER")"

if [ ! -f "$output" ]; then
  echo "$managed_block" > "$output"
  echo "created $output"
  exit 0
fi

if grep -qF "$BEGIN_MARKER" "$output"; then
  tmpfile=$(mktemp)
  trap 'rm -f "$tmpfile"' EXIT

  # Preserve original file permissions
  if command -v stat >/dev/null 2>&1; then
    if [[ "$OSTYPE" == darwin* ]]; then
      orig_mode=$(stat -f '%Lp' "$output")
    else
      orig_mode=$(stat -c '%a' "$output")
    fi
  fi

  # Write content before block, new block, then content after block.
  # Avoids passing multiline content via awk -v (breaks on BSD awk).
  block_file=$(mktemp)
  printf '%s\n' "$managed_block" > "$block_file"

  awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" -v bfile="$block_file" '
    $0 == begin { while ((getline line < bfile) > 0) print line; skip=1; next }
    $0 == end   { skip=0; next }
    !skip       { print }
  ' "$output" > "$tmpfile"

  rm -f "$block_file"

  mv "$tmpfile" "$output"
  trap - EXIT

  # Restore permissions if we captured them
  [ -n "${orig_mode:-}" ] && chmod "$orig_mode" "$output"

  echo "updated managed block in $output"
else
  printf '\n%s\n' "$managed_block" >> "$output"
  echo "appended managed block to $output (existing content preserved)"
fi
