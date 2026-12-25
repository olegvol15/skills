#!/bin/bash
# Builds dist/<name>.zip for each skill that works outside a terminal agent
# (not metadata.surface: agent), with the skill folder at the zip's root, as
# claude.ai, Claude Desktop and ChatGPT expect.
set -euo pipefail
cd "$(dirname "$0")/.."
rm -rf dist
mkdir dist
for skill in skills/*/; do
  name="$(basename "$skill")"
  if awk '/^---$/ { n++; next } n == 1 && /^ +surface: *"?agent"?$/ { found = 1 } END { exit !found }' "$skill/SKILL.md"; then
    echo "skip $name (agents only)"
    continue
  fi
  (cd skills && zip -qrX "../dist/$name.zip" "$name" -x '*.DS_Store')
  echo "dist/$name.zip"
done
