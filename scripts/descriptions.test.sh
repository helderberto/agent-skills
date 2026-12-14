#!/usr/bin/env bash
# Tests for descriptions.sh. Each case plants skills in a scratch tree.
#
# Usage:
#   bash scripts/descriptions.test.sh
set -uo pipefail

script="$(cd "$(dirname "$0")" && pwd)/descriptions.sh"
failed=0

tree() {
  cd "$(mktemp -d)" || exit 2
  mkdir -p scripts
  cp "$script" scripts/ || true
}

skill() {
  mkdir -p "skills/$1"
  printf -- '---\nname: %s\ndescription: %s\n---\n' "$1" "$2" > "skills/$1/SKILL.md"
}

check() {
  local want=$1 name=$2 got
  bash scripts/descriptions.sh > /dev/null 2>&1
  got=$?
  if [ "$got" = "$want" ]; then
    echo "ok   $name"
  else
    echo "FAIL $name: exit $got, want $want"
    failed=1
  fi
}

long=$(printf 'word %.0s' {1..81})

tree && skill a 'Do a thing. Use when asked to "do it".' && check 0 "short description"
tree && skill a "$long" && check 1 "description over 400 characters"
tree && skill a 'Commit. Use when asked to "commit".' && skill b 'Push. Use when asked to "Commit" or "push".' && check 1 "trigger phrase shared by two skills"
tree && skill a 'Commit. Use when asked to "commit".' && skill b 'Push. Use when asked to "push".' && check 0 "distinct trigger phrases"
tree && skill a '"Explain code. Use when the user says \"show me\"."' && skill b '"Draw. Use when the user says \"show me\"."' && check 1 "shared trigger inside a quoted description"

exit "$failed"
