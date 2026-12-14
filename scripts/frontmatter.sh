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
  ruby -ryaml -e '
    yaml = File.read(ARGV[0])[/\A---\n(.*?)^---$/m, 1] || raise("no frontmatter")
    YAML.safe_load(yaml)
    keys = Psych.parse(yaml).root.children.each_slice(2).map { |k, _| k.value }
    raise "repeated key" unless keys.uniq.size == keys.size
  ' "$f" 2> /dev/null || {
    echo "$f: frontmatter is not strict YAML or repeats a key (quote values that contain ': ')" >&2
    fail=1
  }
done

exit "$fail"
