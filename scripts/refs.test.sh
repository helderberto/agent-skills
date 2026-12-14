#!/usr/bin/env bash
# Tests for refs.sh. Each case plants one skill in a scratch tree.
#
# Usage:
#   bash scripts/refs.test.sh
set -uo pipefail

script="$(cd "$(dirname "$0")" && pwd)/refs.sh"
failed=0

plant() {
  cd "$(mktemp -d)" || exit 2
  mkdir -p scripts skills/s/references skills/s/scripts
  cp "$script" scripts/
  touch skills/s/references/guide.md skills/s/scripts/run.sh
  printf -- '%s' "$1" > skills/s/SKILL.md
}

check() {
  local want=$1 name=$2 got
  bash scripts/refs.sh > /dev/null 2>&1
  got=$?
  if [ "$got" = "$want" ]; then
    echo "ok   $name"
  else
    echo "FAIL $name: exit $got, want $want"
    failed=1
  fi
}

plant $'See [guide](references/guide.md).\n' && check 0 "link to a file that exists"
plant $'See [guide](references/gone.md).\n' && check 1 "link to a missing file"
plant $'See [guide](references/guide.md#setup).\n' && check 0 "link with a fragment"
plant $'See [below](#workflow) and [docs](https://example.com/x.md).\n' && check 0 "anchor and web links"
plant $'Run `scripts/run.sh --base <base>`.\n' && check 0 "backticked script that exists"
plant $'Run `scripts/gone.sh <file>`.\n' && check 1 "backticked missing script"
plant $'Long docs go in `references/<topic>.md`.\n' && check 0 "backticked placeholder"
plant $'Body.\n' && printf -- 'Back to [skill](../SKILL.md).\n' > skills/s/references/guide.md && check 0 "reference links back to SKILL.md"
plant $'Body.\n' && printf -- 'See [other](other.md).\n' > skills/s/references/guide.md && check 1 "reference links to a missing sibling"

exit "$failed"
