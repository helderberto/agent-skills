#!/usr/bin/env bash
# Fails when a skill points at a file it doesn't ship: a relative markdown link in any
# skill file, or a backticked references/, scripts/ or assets/ path in a SKILL.md.
#
# Usage:
#   bash scripts/refs.sh
set -euo pipefail

cd "$(dirname "$0")/.."

fail=0

missing() {
  [ -e "$(dirname "$1")/${2%%#*}" ] && return
  echo "$1: points at $2, which doesn't exist" >&2
  fail=1
}

while IFS= read -r f; do
  while IFS= read -r target; do
    missing "$f" "$target"
  done < <(grep -oE '\]\([^)#: ]+(#[^)]*)?\)' "$f" | sed -E 's/^\]\((.*)\)$/\1/')
done < <(find skills -name '*.md')

for f in skills/*/SKILL.md; do
  while IFS= read -r path; do
    missing "$f" "$path"
  done < <(grep -oE '`(references|scripts|assets)/[A-Za-z0-9._/-]*[A-Za-z0-9._-]' "$f" | tr -d '`')
done

exit "$fail"
