#!/usr/bin/env bash
# Tests for frontmatter.sh. Each case plants one skill in a scratch tree.
#
# Usage:
#   bash scripts/frontmatter.test.sh
set -uo pipefail

script="$(cd "$(dirname "$0")" && pwd)/frontmatter.sh"
failed=0

plant() {
  cd "$(mktemp -d)" || exit 2
  mkdir -p scripts skills/s
  cp "$script" scripts/
  printf -- '%s' "$1" > skills/s/SKILL.md
}

check() {
  local want=$1 name=$2 got
  bash scripts/frontmatter.sh > /dev/null 2>&1
  got=$?
  if [ "$got" = "$want" ]; then
    echo "ok   $name"
  else
    echo "FAIL $name: exit $got, want $want"
    failed=1
  fi
}

plant $'---\nname: s\ndescription: Do a thing.\n---\n# S\n' && check 0 "plain description"
plant $'---\nname: s\ndescription: "Do this: that."\n---\n' && check 0 "quoted colon"
plant $'---\nname: s\n---\nNote: fine.\n' && check 0 "colon in body only"
plant $'---\nname: s\ndescription: Do this: that.\n---\n' && check 1 "unquoted colon-space"
plant $'# S\n' && check 1 "no frontmatter"
plant $'---\nname: s\ndescription: One.\ndescription: Two.\n---\n' && check 1 "repeated key"

exit "$failed"
