#!/usr/bin/env bash
# Fails when a skill description passes 400 characters, or when two skills share a quoted
# trigger phrase, which leaves the model two skills for the same words.
#
# Usage:
#   bash scripts/descriptions.sh
set -euo pipefail

cd "$(dirname "$0")/.."

fail=0

for f in skills/*/SKILL.md; do
  length=$(yq --front-matter=extract '.description // "" | length' "$f")
  if [ "$length" -gt 400 ]; then
    echo "$f: description is $length characters, over 400" >&2
    fail=1
  fi
done

shared=$(
  for f in skills/*/SKILL.md; do
    yq --front-matter=extract '.description // ""' "$f" |
      { grep -oE '"[^"]+"' || true; } |
      tr '[:upper:]' '[:lower:]' |
      sort -u |
      awk -v skill="$(basename "$(dirname "$f")")" '{ print $0 "\t" skill }'
  done | awk -F'\t' '{ n[$1]++; owners[$1] = owners[$1] " " $2 } END { for (p in n) if (n[p] > 1) print p " triggers" owners[p] }'
)

if [ -n "$shared" ]; then
  echo "$shared" >&2
  fail=1
fi

exit "$fail"
