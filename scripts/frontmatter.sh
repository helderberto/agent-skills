#!/usr/bin/env bash
# Fails when a skill's frontmatter isn't strict YAML. skills.sh skips such skills.
#
# Usage:
#   bash scripts/frontmatter.sh
set -euo pipefail

cd "$(dirname "$0")/.."

fail=0

for f in skills/*/SKILL.md; do
  ruby -ryaml -e 'YAML.safe_load(File.read(ARGV[0])[/\A---\n(.*?)^---$/m, 1] || raise("no frontmatter"))' "$f" 2> /dev/null || {
    echo "$f: frontmatter is not strict YAML (quote values that contain ': ')" >&2
    fail=1
  }
done

exit "$fail"
