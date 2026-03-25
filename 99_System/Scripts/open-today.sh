#!/usr/bin/env bash
# Open today's daily note in Obsidian (requires official Obsidian CLI).
set -euo pipefail
exec obsidian daily
