#!/usr/bin/env bash
# Fails when a skill description passes 400 characters, or when two skills share a quoted
# trigger phrase, which leaves the model two skills for the same words.
#
# Usage:
#   bash scripts/descriptions.sh
set -euo pipefail

cd "$(dirname "$0")/.."

ruby -ryaml -e '
  owners = Hash.new { |h, k| h[k] = [] }
  bad = false
  ARGV.each do |f|
    skill = File.basename(File.dirname(f))
    text = YAML.safe_load(File.read(f)[/\A---\n(.*?)^---$/m, 1])["description"].to_s
    if text.length > 400
      warn "#{f}: description is #{text.length} characters, over 400"
      bad = true
    end
    text.scan(/"([^"]+)"/).flatten.uniq.each { |phrase| owners[phrase.downcase] << skill }
  end
  owners.each do |phrase, skills|
    next if skills.size < 2
    warn "\"#{phrase}\" triggers #{skills.join(" and ")}"
    bad = true
  end
  exit(bad ? 1 : 0)
' skills/*/SKILL.md
