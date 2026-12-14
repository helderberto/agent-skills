#!/usr/bin/env bash
# Every check CI runs. Run it locally before a PR.
#
# Usage:
#   bash scripts/check.sh
set -euo pipefail

cd "$(dirname "$0")/.."

claude plugin validate .
cmp .claude-plugin/plugin.json .plugin/plugin.json
jq -e --slurpfile c .claude-plugin/plugin.json '.name == $c[0].name and .description == $c[0].description' plugin.json > /dev/null
bash scripts/tiers.test.sh
bash scripts/frontmatter.test.sh
bash scripts/refs.test.sh
bash scripts/descriptions.test.sh
bash scripts/version-bump.test.sh
bash scripts/release-notes.test.sh
bash scripts/tiers.sh
bash scripts/frontmatter.sh
bash scripts/refs.sh
bash scripts/descriptions.sh
bash scripts/version-bump.sh "${BASE_REF:-origin/main}"
! grep -nE '\]\(\.\./' skills/*/SKILL.md
! grep -rnE '\]\(\.\./\.\./' skills
! grep -rnE '\$\{CLAUDE_SKILL_DIR\}|~/\.claude/|subagent_type=|`! [a-z]|claude --[a-z]' skills
bash skills/review/scripts/floor-guard.test.sh
bash skills/safe-repo/scripts/scan-secrets.test.sh
bash skills/to-doc/scripts/adf-outline.test.sh
