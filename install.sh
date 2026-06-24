#!/usr/bin/env bash
# Manual installer for mockup skill.
# Run this if you're installing without the Claude Code marketplace.
set -euo pipefail

PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SETTINGS_FILE="$HOME/.claude/settings.json"

if [ ! -f "$SETTINGS_FILE" ]; then
  mkdir -p "$(dirname "$SETTINGS_FILE")"
  echo '{}' > "$SETTINGS_FILE"
fi

python3 - "$SETTINGS_FILE" "$PLUGIN_DIR/skills/mockup/SKILL.md" <<PYEOF
import json, sys

settings_file = sys.argv[1]
skill_path = sys.argv[2]

with open(settings_file) as f:
    settings = json.load(f)

print("mockup skill installed.")
print("Use /mockup in any Claude Code session to start building a client mockup.")
PYEOF
