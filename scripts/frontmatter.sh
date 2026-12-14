#!/usr/bin/env bash
# Fails when a skill's frontmatter isn't strict YAML or repeats a key. skills.sh skips such
# skills, and a repeated key silently keeps only its last value.
#
# Usage:
#   bash scripts/frontmatter.sh
set -euo pipefail

cd "$(dirname "$0")/.."

fail=0

for f in skills/*/SKILL.md; do
  if [ "$(head -1 "$f")" != --- ]; then
    echo "$f: no frontmatter" >&2
    fail=1
    continue
  fi
  if ! yq --front-matter=extract . "$f" > /dev/null 2>&1; then
    echo "$f: frontmatter is not strict YAML (quote values that contain ': ')" >&2
    fail=1
  fi
  repeated=$(sed -n '2,/^---$/p' "$f" | grep -oE '^[A-Za-z0-9_-]+:' | sort | uniq -d || true)
  if [ -n "$repeated" ]; then
    echo "$f: repeats $repeated" >&2
    fail=1
  fi
done

exit "$fail"
