#!/usr/bin/env bash
# Reminder entry point: inbox parsing is done by the AI agent using 99_System/Prompts/parse-clippings-v2.md
set -euo pipefail
QUEUE="${OBSIDIAN_VAULT:-$(cd "$(dirname "$0")/../.." && pwd)}/00_Inbox/Clippings Queue"
echo "Inbox queue: $QUEUE"
count=$(find "$QUEUE" -maxdepth 1 -name "*.md" 2>/dev/null | wc -l | tr -d ' ')
echo "Markdown files (top level): $count"
