#!/usr/bin/env bash
# Remove the managed block from a file, preserving everything else.
# If the file becomes empty (only whitespace) after removal, deletes it.
# Usage: remove-block.sh <file>
set -euo pipefail

BEGIN_MARKER="<!-- BEGIN regyrock/agentic-workflows managed block -->"
END_MARKER="<!-- END regyrock/agentic-workflows managed block -->"

file="${1:?Usage: remove-block.sh <file>}"

if [ ! -f "$file" ]; then
  echo "skipped $file (not found)"
  exit 0
fi

if ! grep -qF "$BEGIN_MARKER" "$file"; then
  echo "skipped $file (no managed block)"
  exit 0
fi

tmpfile=$(mktemp)
trap 'rm -f "$tmpfile"' EXIT

# Preserve original file permissions
if command -v stat >/dev/null 2>&1; then
  if [[ "$OSTYPE" == darwin* ]]; then
    orig_mode=$(stat -f '%Lp' "$file")
  else
    orig_mode=$(stat -c '%a' "$file")
  fi
fi

awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" '
  $0 == begin { skip=1; next }
  $0 == end   { skip=0; next }
  !skip       { print }
' "$file" > "$tmpfile"

# Strip trailing blank lines left behind after block removal
while [ -s "$tmpfile" ] && [ -z "$(tail -1 "$tmpfile")" ]; do
  # Remove last empty line
  sed -i '' -e '$ { /^$/d; }' "$tmpfile" 2>/dev/null || sed -i -e '$ { /^$/d; }' "$tmpfile"
done

# If only whitespace remains, remove the file entirely
if ! grep -q '[^[:space:]]' "$tmpfile"; then
  rm "$file"
  echo "removed $file (no user content remained)"
else
  mv "$tmpfile" "$file"
  trap - EXIT
  [ -n "${orig_mode:-}" ] && chmod "$orig_mode" "$file"
  echo "removed managed block from $file (user content preserved)"
fi
